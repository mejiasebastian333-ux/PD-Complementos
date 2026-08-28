import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../state/pedidos_provider.dart';
import '../widgets/app_dialog_shell.dart';
import '../widgets/app_select.dart';

Future<void> showCrearPedidoDialog(BuildContext context) {
  return showAppDialog(
    context: context,
    builder: (_) => const CrearPedidoDialog(),
  );
}

class CrearPedidoDialog extends StatefulWidget {
  const CrearPedidoDialog({super.key});

  @override
  State<CrearPedidoDialog> createState() => _CrearPedidoDialogState();
}

class _CrearPedidoDialogState extends State<CrearPedidoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _clienteController = TextEditingController();
  final _montoController = TextEditingController();

  String? _zona;
  String? _metodoPago;
  bool _guardando = false;

  @override
  void dispose() {
    _clienteController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      title: 'Crear pedido',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _clienteController,
              decoration: const InputDecoration(labelText: 'Cliente'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            AppSelectFormField<String>(
              label: 'Zona',
              items: zonas
                  .map((z) => AppSelectItem(value: z, label: z))
                  .toList(),
              onChanged: (v) => _zona = v,
              validator: (v) => v == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            AppSelectFormField<String>(
              label: 'Metodo de pago',
              items: metodosPago
                  .map((m) => AppSelectItem(value: m, label: m))
                  .toList(),
              onChanged: (v) => _metodoPago = v,
              validator: (v) => v == null ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montoController,
              decoration: const InputDecoration(labelText: 'Monto'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final monto = double.tryParse(v ?? '');
                if (monto == null || monto <= 0)
                  return 'Ingresa un monto valido';
                return null;
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _guardando
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _guardando ? null : _guardar,
                  child: _guardando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Crear pedido'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);
    final provider = context.read<PedidosProvider>();
    final error = await provider.crearPedido(
      cliente: _clienteController.text.trim(),
      zona: _zona!,
      metodoPago: _metodoPago!,
      monto: double.parse(_montoController.text),
    );
    if (!mounted) return;

    if (error != null) {
      setState(() => _guardando = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    } else {
      Navigator.of(context).pop();
    }
  }
}
