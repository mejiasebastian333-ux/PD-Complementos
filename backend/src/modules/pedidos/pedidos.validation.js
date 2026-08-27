// Constantes, normalizacion (ajustes seguros: trim, mayusculas/minusculas) y
// validacion (rechazo de datos invalidos) de un pedido. Van juntas en un solo
// archivo porque son reglas pequeñas y muy relacionadas entre si.

const ZONAS = ['Norte', 'Sur', 'Centro', 'Occidente', 'Chapinero'];
const ESTADOS = ['pendiente', 'en_camino', 'entregado', 'cancelado'];
const METODOS_PAGO = ['efectivo', 'tarjeta', 'app'];

function normalizarTexto(valor) {
  return typeof valor === 'string' ? valor.trim() : valor;
}

function normalizarContraLista(valor, listaValida) {
  const texto = normalizarTexto(valor);
  if (typeof texto !== 'string') return texto;

  const coincidencia = listaValida.find((v) => v.toLowerCase() === texto.toLowerCase());
  return coincidencia || texto;
}

function normalizarCrearPedido(body) {
  return {
    ...body,
    cliente: normalizarTexto(body.cliente),
    zona: normalizarContraLista(body.zona, ZONAS),
    metodo_pago: normalizarContraLista(body.metodo_pago, METODOS_PAGO),
  };
}

function normalizarActualizarEstado(body) {
  return {
    ...body,
    estado: normalizarContraLista(body.estado, ESTADOS),
    repartidor: normalizarTexto(body.repartidor),
  };
}

function normalizarFiltrosListado(query) {
  return {
    ...query,
    estado: query.estado ? normalizarContraLista(query.estado, ESTADOS) : query.estado,
    zona: query.zona ? normalizarContraLista(query.zona, ZONAS) : query.zona,
  };
}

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
  normalizarCrearPedido,
  normalizarActualizarEstado,
  normalizarFiltrosListado,
  validarCrearPedido,
  validarActualizarEstado,
};
