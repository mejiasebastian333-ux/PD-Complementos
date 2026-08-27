"""
DAG etl_pedidos_diario

Resume la operacion diaria de EcoDelivery para el equipo de negocio.

Flujo (ETL clasico):
  extract   -> GET /pedidos al backend, usando la conexion HTTP "ecodelivery_api"
               (se crea a mano en la UI de Airflow: Admin > Connections).
  transform -> agrega la columna tiempo_entrega_min a cada pedido y calcula los
               3 agregados que pide el enunciado (quedan en los logs de la
               tarea, como evidencia del calculo).
  load      -> escribe reporte_pedidos.csv en /opt/airflow/data/output/, el
               unico archivo que Power BI usa como fuente (asi lo pide el
               enunciado). Power BI arma sus propias barras/linea/KPI/medida
               DAX agregando ese detalle, no hace falta pre-agregarlo aqui.

Supuesto de negocio: "ingresos totales por zona" se calcula sobre TODOS los
pedidos de la zona (no solo los entregados), porque el enunciado solo pide
filtrar por estado='entregado' para el tiempo promedio de entrega.
"""

from __future__ import annotations

import os
from datetime import datetime

import pandas as pd
from airflow.providers.http.hooks.http import HttpHook
from airflow.sdk import dag, task

OUTPUT_DIR = "/opt/airflow/data/output"
HTTP_CONN_ID = "ecodelivery_api"


@dag(
    dag_id="etl_pedidos_diario",
    description="Resumen diario de pedidos de EcoDelivery para Power BI",
    schedule=None,  # se dispara a mano (UI o `airflow dags test`), no hace falta scheduler real
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=["ecodelivery"],
)
def etl_pedidos_diario():

    @task
    def extract_pedidos() -> list[dict]:
        """Trae todos los pedidos actuales desde la API del backend."""
        hook = HttpHook(method="GET", http_conn_id=HTTP_CONN_ID)
        response = hook.run(endpoint="/pedidos")
        return response.json()

    @task
    def transform_pedidos(pedidos: list[dict]) -> str:
        """Enriquece los pedidos, calcula los agregados que pide el negocio
        (quedan en el log de esta tarea) y devuelve el detalle enriquecido,
        que es lo unico que se persiste despues."""
        import logging

        logger = logging.getLogger("airflow.task")

        df = pd.DataFrame(pedidos)

        # Capa defensiva: la API ya valida, pero el pipeline no deberia
        # asumir ciegamente que la fuente siempre estara perfecta.
        df = df.drop_duplicates(subset="id_pedido")
        df = df.dropna(subset=["id_pedido", "zona", "estado", "monto"])

        df["fecha_creacion"] = pd.to_datetime(df["fecha_creacion"])
        df["fecha_entrega"] = pd.to_datetime(df["fecha_entrega"])
        df["monto"] = pd.to_numeric(df["monto"])

        # Solo tiene sentido medir tiempo de entrega si el pedido ya llego.
        df["tiempo_entrega_min"] = (
            (df["fecha_entrega"] - df["fecha_creacion"]).dt.total_seconds() / 60
        ).round(1)

        entregados = df[df["estado"] == "entregado"]

        tiempo_promedio_por_zona = entregados.groupby("zona")["tiempo_entrega_min"].mean().round(1)
        cantidad_por_estado = df.groupby("estado").size()
        ingresos_por_zona = df.groupby("zona")["monto"].sum().round(2)

        logger.info("Tiempo promedio de entrega por zona (min):\n%s", tiempo_promedio_por_zona.to_string())
        logger.info("Cantidad de pedidos por estado:\n%s", cantidad_por_estado.to_string())
        logger.info("Ingresos totales por zona:\n%s", ingresos_por_zona.to_string())

        # XCom solo guarda datos serializables a JSON, por eso se pasa como
        # texto y no como DataFrame directamente entre tareas.
        return df.to_json(orient="records", date_format="iso")

    @task
    def load_reporte(detalle_json: str) -> None:
        """Escribe reporte_pedidos.csv, la unica fuente del dashboard de Power BI."""
        os.makedirs(OUTPUT_DIR, exist_ok=True)
        pd.read_json(detalle_json, orient="records").to_csv(
            f"{OUTPUT_DIR}/reporte_pedidos.csv", index=False
        )

    load_reporte(transform_pedidos(extract_pedidos()))


etl_pedidos_diario()
