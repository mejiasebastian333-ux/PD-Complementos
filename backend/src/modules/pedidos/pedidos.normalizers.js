const { ZONAS, ESTADOS, METODOS_PAGO } = require('./pedidos.constants');

// Normalización "segura": ajustes sin ambigüedad (espacios, mayúsculas/minúsculas)
// antes de validar. Nunca inventa ni corrige valores de negocio inválidos
// (eso lo sigue rechazando pedidos.validators.js).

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

module.exports = {
  normalizarCrearPedido,
  normalizarActualizarEstado,
  normalizarFiltrosListado,
};
