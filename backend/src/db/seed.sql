-- Carga el dataset semilla (montado en /seed) en Postgres al primer arranque del contenedor.
COPY pedidos (id_pedido, cliente, zona, fecha_creacion, fecha_entrega, estado, repartidor, metodo_pago, monto)
FROM '/seed/dataset_pedidos_semilla.csv'
WITH (FORMAT csv, HEADER true, NULL '');

-- Reajusta el contador del SERIAL para que los próximos POST /pedidos no choquen con los ids sembrados.
SELECT setval(
    pg_get_serial_sequence('pedidos', 'id_pedido'),
    COALESCE((SELECT MAX(id_pedido) FROM pedidos), 1)
);
