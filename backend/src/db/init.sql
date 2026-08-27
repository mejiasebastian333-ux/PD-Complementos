CREATE TABLE IF NOT EXISTS pedidos (
    id_pedido SERIAL PRIMARY KEY,
    cliente VARCHAR(120) NOT NULL,
    zona VARCHAR(20) NOT NULL CHECK (zona IN ('Norte', 'Sur', 'Centro', 'Occidente', 'Chapinero')),
    fecha_creacion TIMESTAMPTZ NOT NULL DEFAULT now(),
    fecha_entrega TIMESTAMPTZ,
    estado VARCHAR(20) NOT NULL DEFAULT 'pendiente'
        CHECK (estado IN ('pendiente', 'en_camino', 'entregado', 'cancelado')),
    repartidor VARCHAR(120),
    metodo_pago VARCHAR(20) NOT NULL CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'app')),
    monto NUMERIC(12, 2) NOT NULL CHECK (monto > 0)
);

CREATE INDEX IF NOT EXISTS idx_pedidos_estado ON pedidos (estado);
CREATE INDEX IF NOT EXISTS idx_pedidos_zona ON pedidos (zona);
