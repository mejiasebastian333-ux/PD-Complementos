const express = require('express');
const cors = require('cors');
const pedidosRouter = require('./modules/pedidos/pedidos.routes');
const errorHandler = require('./middlewares/errorHandler');

const app = express();

app.use(cors());
app.use(express.json());

app.get('/health', (req, res) => res.json({ status: 'ok' }));
app.use('/pedidos', pedidosRouter);

app.use(errorHandler);

module.exports = app;
