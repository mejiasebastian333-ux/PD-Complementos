const { Router } = require('express');
const controller = require('./pedidos.controller');

const router = Router();

router.post('/', controller.crear);
router.get('/', controller.listar);
router.get('/:id', controller.obtener);
router.patch('/:id/estado', controller.actualizarEstado);

module.exports = router;
