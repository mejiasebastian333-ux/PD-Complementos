const service = require('./pedidos.service');
const { validarCrearPedido, validarActualizarEstado } = require('./pedidos.validators');

function idInvalido(id) {
  return !/^\d+$/.test(id);
}

async function crear(req, res, next) {
  try {
    const errores = validarCrearPedido(req.body);
    if (errores.length) {
      return res.status(400).json({ errores });
    }
    const pedido = await service.crearPedido(req.body);
    res.status(201).json(pedido);
  } catch (err) {
    next(err);
  }
}

async function listar(req, res, next) {
  try {
    const { estado, zona } = req.query;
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
    const errores = validarActualizarEstado(req.body);
    if (errores.length) {
      return res.status(400).json({ errores });
    }
    const pedido = await service.actualizarEstadoPedido(req.params.id, req.body);
    res.json(pedido);
  } catch (err) {
    next(err);
  }
}

module.exports = { crear, listar, obtener, actualizarEstado };
