const { ErrorNegocio } = require('../modules/pedidos/pedidos.service');

function errorHandler(err, req, res, next) { // eslint-disable-line no-unused-vars
  if (err instanceof ErrorNegocio) {
    return res.status(err.status).json({ error: err.message });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ error: 'JSON inválido en el cuerpo de la petición.' });
  }

  console.error(err);
  res.status(500).json({ error: 'Error interno del servidor.' });
}

module.exports = errorHandler;
