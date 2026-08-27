"""Genera dataset_pedidos_semilla.csv con datos ficticios pero realistas de EcoDelivery.

Uso: python scripts/generate_seed.py
Se ejecuta una sola vez; el CSV resultante se versiona en el repo y se usa para:
  - sembrar Postgres al primer arranque de docker compose (backend/src/db/seed.sql)
  - servir de fuente alterna del pipeline de Airflow y del dashboard de Power BI
    si no se completó el módulo de backend.

La semilla aleatoria (random.seed) es fija para que el archivo sea reproducible.
"""

import csv
import os
import random
from datetime import datetime, timedelta

random.seed(42)

ZONAS = ["Norte", "Sur", "Centro", "Occidente", "Chapinero"]
ESTADOS = ["entregado", "pendiente", "en_camino", "cancelado"]
ESTADO_PESOS = [0.55, 0.15, 0.15, 0.15]
METODOS_PAGO = ["efectivo", "tarjeta", "app"]

NOMBRES = [
    "Camila", "Santiago", "Valentina", "Mateo", "Isabella", "Samuel", "Sofia", "Andres",
    "Mariana", "Juan", "Laura", "David", "Daniela", "Nicolas", "Valeria", "Sebastian",
    "Gabriela", "Alejandro", "Luisa", "Felipe",
]
APELLIDOS = [
    "Gomez", "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Perez", "Sanchez",
    "Ramirez", "Torres", "Diaz", "Vargas", "Castro", "Ruiz", "Alvarez", "Romero",
    "Suarez", "Rojas", "Moreno", "Munoz",
]
REPARTIDORES = [
    "Carlos Pena", "Laura Nino", "Jorge Salazar", "Paula Rincon", "Andres Beltran",
    "Diana Cortes", "Miguel Reyes", "Natalia Duque",
]

CANTIDAD_PEDIDOS = 180
DIAS_HACIA_ATRAS = 25

FIELDNAMES = [
    "id_pedido", "cliente", "zona", "fecha_creacion", "fecha_entrega",
    "estado", "repartidor", "metodo_pago", "monto",
]


def cliente_aleatorio():
    return f"{random.choice(NOMBRES)} {random.choice(APELLIDOS)}"


def fecha_creacion_aleatoria():
    dias = random.randint(0, DIAS_HACIA_ATRAS)
    hora = random.randint(8, 21)
    minuto = random.randint(0, 59)
    base = datetime.now() - timedelta(days=dias)
    return base.replace(hour=hora, minute=minuto, second=0, microsecond=0)


def generar_filas():
    filas = []
    for i in range(1, CANTIDAD_PEDIDOS + 1):
        zona = random.choice(ZONAS)
        estado = random.choices(ESTADOS, weights=ESTADO_PESOS, k=1)[0]
        fecha_creacion = fecha_creacion_aleatoria()

        if estado == "pendiente":
            repartidor = ""
            fecha_entrega = ""
        elif estado == "cancelado":
            repartidor = random.choice(REPARTIDORES) if random.random() < 0.5 else ""
            fecha_entrega = ""
        elif estado == "en_camino":
            repartidor = random.choice(REPARTIDORES)
            fecha_entrega = ""
        else:  # entregado
            repartidor = random.choice(REPARTIDORES)
            minutos_entrega = random.randint(15, 90)
            fecha_entrega = fecha_creacion + timedelta(minutes=minutos_entrega)

        monto = round(random.randint(8000, 60000) / 100) * 100

        filas.append({
            "id_pedido": i,
            "cliente": cliente_aleatorio(),
            "zona": zona,
            "fecha_creacion": fecha_creacion.strftime("%Y-%m-%d %H:%M:%S"),
            "fecha_entrega": fecha_entrega.strftime("%Y-%m-%d %H:%M:%S") if fecha_entrega else "",
            "estado": estado,
            "repartidor": repartidor,
            "metodo_pago": random.choice(METODOS_PAGO),
            "monto": monto,
        })
    return filas


def main():
    repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    output_path = os.path.join(repo_root, "dataset_pedidos_semilla.csv")

    filas = generar_filas()
    with open(output_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=FIELDNAMES)
        writer.writeheader()
        writer.writerows(filas)

    print(f"Generados {len(filas)} pedidos en {output_path}")


if __name__ == "__main__":
    main()
