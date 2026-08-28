import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/pedido.dart';
import '../state/pedidos_provider.dart';
import '../widgets/app_dialog_shell.dart';
import '../widgets/estado_badge.dart';

// Misma maquina de estados que backend/src/modules/pedidos/pedidos.service.js,
// solo para decidir que botones mostrar. El backend sigue siendo quien de
// verdad valida la transicion.
const Map<String, List<String>> _transicionesValidas = {
  'pendiente': ['en_camino', 'cancelado'],
  'en_camino': ['entregado', 'cancelado'],
  'entregado': [],
  'cancelado': [],
};

Future<void> showPedidoDetailDialog(BuildContext context, Pedido pedido) {
  return showAppDialog(
    context: context,
    builder: (_) => PedidoDetailDialog(pedido: pedido),
  );
}

class PedidoDetailDialog extends StatefulWidget {
  const PedidoDetailDialog({super.key, required this.pedido});

  final Pedido pedido;

  @override
  State<PedidoDetailDialog> createState() => _PedidoDetailDialogState();
}

class _PedidoDetailDialogState extends State<PedidoDetailDialog> {
  bool _actualizando = false;

  @override
  Widget build(BuildContext context) {
    final pedido = widget.pedido;
    final siguientesEstados = _transicionesValidas[pedido.estado] ?? const [];

    return AppDialogShell(
      title: pedido.cliente,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          EstadoBadge(estado: pedido.estado),
          const SizedBox(height: 16),
          _fila('Zona', pedido.zona),
          _fila('Metodo de pago', pedido.metodoPago),
          _fila('Monto', '\$${pedido.monto.toStringAsFixed(0)}'),
          _fila('Repartidor', pedido.repartidor ?? 'Sin asignar'),
          _fila('Creado', _formatearFecha(pedido.fechaCreacion)),
          _fila(
            'Entregado',
            pedido.fechaEntrega != null
                ? _formatearFecha(pedido.fechaEntrega!)
                : '—',
          ),
          const SizedBox(height: 20),
          if (siguientesEstados.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: siguientesEstados.map((estado) {
                return ElevatedButton(
                  onPressed: _actualizando ? null : () => _avanzar(estado),
                  child: Text('Marcar como ${estado.replaceAll('_', ' ')}'),
                );
              }).toList(),
            )
          else
            const Text(
              'Este pedido ya no puede cambiar de estado.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              etiqueta,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final local = fecha.toLocal();
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(local.day)}/${dos(local.month)}/${local.year} ${dos(local.hour)}:${dos(local.minute)}';
  }

  Future<void> _avanzar(String nuevoEstado) async {
    setState(() => _actualizando = true);
    final provider = context.read<PedidosProvider>();
    final error = await provider.avanzarEstado(widget.pedido, nuevoEstado);
    if (!mounted) return;

    if (error != null) {
      setState(() => _actualizando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    } else {
      Navigator.of(context).pop();
    }
  }
}
