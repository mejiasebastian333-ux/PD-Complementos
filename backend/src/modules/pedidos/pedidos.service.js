const repo = require('./pedidos.repository');

// Máquina de estados: qué transiciones son válidas desde cada estado actual.
// entregado y cancelado son terminales (no se puede salir de ahí).
const TRANSICIONES_VALIDAS = {
  pendiente: ['en_camino', 'cancelado'],
  en_camino: ['entregado', 'cancelado'],
  entregado: [],
  cancelado: [],
};

class ErrorNegocio extends Error {
  constructor(mensaje, status) {
    super(mensaje);
    this.status = status;
  }
}

async function crearPedido(datos) {
  return repo.crear(datos);
}

async function listarPedidos(filtros) {
  return repo.listar(filtros);
}

async function obtenerPedido(id) {
  const pedido = await repo.obtenerPorId(id);
  if (!pedido) {
    throw new ErrorNegocio('Pedido no encontrado.', 404);
  }
  return pedido;
}

async function actualizarEstadoPedido(id, { estado: nuevoEstado, repartidor }) {
  const pedido = await obtenerPedido(id);

  const permitidos = TRANSICIONES_VALIDAS[pedido.estado] || [];
  if (!permitidos.includes(nuevoEstado)) {
    throw new ErrorNegocio(
      `No se puede pasar de '${pedido.estado}' a '${nuevoEstado}'.`,
      400
    );
  }

  const fechaEntrega = nuevoEstado === 'entregado' ? new Date() : undefined;

  return repo.actualizarEstado(id, {
    estado: nuevoEstado,
    repartidor,
    fecha_entrega: fechaEntrega,
  });
}

module.exports = {
  ErrorNegocio,
  crearPedido,
  listarPedidos,
  obtenerPedido,
  actualizarEstadoPedido,
};
