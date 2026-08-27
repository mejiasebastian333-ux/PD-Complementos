const service = require('./pedidos.service');
const { validarCrearPedido, validarActualizarEstado } = require('./pedidos.validators');
const {
  normalizarCrearPedido,
  normalizarActualizarEstado,
  normalizarFiltrosListado,
} = require('./pedidos.normalizers');

function idInvalido(id) {
  return !/^\d+$/.test(id);
}

async function crear(req, res, next) {
  try {
    const datos = normalizarCrearPedido(req.body);
    const errores = validarCrearPedido(datos);
    if (errores.length) {
      return res.status(400).json({ errores });
    }
    const pedido = await service.crearPedido(datos);
    res.status(201).json(pedido);
  } catch (err) {
    next(err);
  }
}

async function listar(req, res, next) {
  try {
    const { estado, zona } = normalizarFiltrosListado(req.query);
    const pedidos = await service.listarPedidos({ estado, zona });
    res.json(pedidos);
  } catch (err) {
    next(err);
  }
}

async function obtener(req, res, next) {
  try {
    if (idInvalido(req.params.id)) {
      return res.status(400).json({ error: 'id_pedido debe ser numérico.' });
    }
    const pedido = await service.obtenerPedido(req.params.id);
    res.json(pedido);
  } catch (err) {
    next(err);
  }
}

async function actualizarEstado(req, res, next) {
  try {
    if (idInvalido(req.params.id)) {
      return res.status(400).json({ error: 'id_pedido debe ser numérico.' });
    }
    const datos = normalizarActualizarEstado(req.body);
    const errores = validarActualizarEstado(datos);
    if (errores.length) {
      return res.status(400).json({ errores });
    }
    const pedido = await service.actualizarEstadoPedido(req.params.id, datos);
    res.json(pedido);
  } catch (err) {
    next(err);
  }
}

module.exports = { crear, listar, obtener, actualizarEstado };
