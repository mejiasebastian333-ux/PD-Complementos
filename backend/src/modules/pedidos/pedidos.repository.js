const pool = require('../../db/pool');

async function crear({ cliente, zona, metodo_pago, monto }) {
  const { rows } = await pool.query(
    `INSERT INTO pedidos (cliente, zona, metodo_pago, monto, estado)
     VALUES ($1, $2, $3, $4, 'pendiente')
     RETURNING *`,
    [cliente, zona, metodo_pago, monto]
  );
  return rows[0];
}

async function listar({ estado, zona }) {
  const condiciones = [];
  const valores = [];

  if (estado) {
    valores.push(estado);
    condiciones.push(`estado = $${valores.length}`);
  }
  if (zona) {
    valores.push(zona);
    condiciones.push(`zona = $${valores.length}`);
  }

  const where = condiciones.length ? `WHERE ${condiciones.join(' AND ')}` : '';
  const { rows } = await pool.query(
    `SELECT * FROM pedidos ${where} ORDER BY fecha_creacion DESC`,
    valores
  );
  return rows;
}

async function obtenerPorId(id) {
  const { rows } = await pool.query('SELECT * FROM pedidos WHERE id_pedido = $1', [id]);
  return rows[0] || null;
}

async function actualizarEstado(id, { estado, repartidor, fecha_entrega }) {
  const { rows } = await pool.query(
    `UPDATE pedidos
     SET estado = $1,
         repartidor = COALESCE($2, repartidor),
         fecha_entrega = COALESCE($3, fecha_entrega)
     WHERE id_pedido = $4
     RETURNING *`,
    [estado, repartidor ?? null, fecha_entrega ?? null, id]
  );
  return rows[0] || null;
}

module.exports = { crear, listar, obtenerPorId, actualizarEstado };
