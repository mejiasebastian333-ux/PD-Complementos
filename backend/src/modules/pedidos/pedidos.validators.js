const ZONAS = ['Norte', 'Sur', 'Centro', 'Occidente', 'Chapinero'];
const ESTADOS = ['pendiente', 'en_camino', 'entregado', 'cancelado'];
const METODOS_PAGO = ['efectivo', 'tarjeta', 'app'];

function validarCrearPedido(body) {
  const errores = [];

  if (!body.cliente || typeof body.cliente !== 'string' || !body.cliente.trim()) {
    errores.push('cliente es requerido y debe ser texto.');
  }
  if (!ZONAS.includes(body.zona)) {
    errores.push(`zona debe ser una de: ${ZONAS.join(', ')}.`);
  }
  if (!METODOS_PAGO.includes(body.metodo_pago)) {
    errores.push(`metodo_pago debe ser uno de: ${METODOS_PAGO.join(', ')}.`);
  }
  if (typeof body.monto !== 'number' || Number.isNaN(body.monto) || body.monto <= 0) {
    errores.push('monto es requerido y debe ser un número mayor a 0.');
  }

  return errores;
}

function validarActualizarEstado(body) {
  const errores = [];

  if (!ESTADOS.includes(body.estado)) {
    errores.push(`estado debe ser uno de: ${ESTADOS.join(', ')}.`);
  }
  if (body.repartidor !== undefined && typeof body.repartidor !== 'string') {
    errores.push('repartidor debe ser texto si se envía.');
  }

  return errores;
}

module.exports = {
  ZONAS,
  ESTADOS,
  METODOS_PAGO,
  validarCrearPedido,
  validarActualizarEstado,
};
