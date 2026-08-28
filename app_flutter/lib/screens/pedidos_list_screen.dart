import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../dialogs/crear_pedido_dialog.dart';
import '../dialogs/pedido_detail_dialog.dart';
import '../state/pedidos_provider.dart';
import '../widgets/app_background.dart';
import '../widgets/app_select.dart';
import '../widgets/glass_card.dart';
import '../widgets/loading_error_view.dart';
import '../widgets/pedido_card.dart';

class PedidosListScreen extends StatelessWidget {
  const PedidosListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PedidosProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCrearPedidoDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo pedido'),
      ),
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.white, Color(0xFFAFAFC0)],
                    ).createShader(bounds),
                    child: Text(
                      'EcoDelivery',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _Filtros(provider: provider),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildBody(context, provider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PedidosProvider provider) {
    if (provider.cargando && provider.pedidos.isEmpty) {
      return const LoadingView();
    }
    if (provider.error != null && provider.pedidos.isEmpty) {
      return ErrorView(message: provider.error!, onRetry: provider.cargar);
    }
    if (provider.pedidos.isEmpty) {
      return const Center(
        child: Text(
          'No hay pedidos con estos filtros.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.cargar,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 130,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: provider.pedidos.length,
        itemBuilder: (context, index) {
          final pedido = provider.pedidos[index];
          return PedidoCard(
            pedido: pedido,
            onTap: () => showPedidoDetailDialog(context, pedido),
          );
        },
      ),
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({required this.provider});

  final PedidosProvider provider;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          AppSelect<String>(
            hint: 'Estado',
            value: provider.filtroEstado,
            items: [
              const AppSelectItem(value: '', label: 'Todos los estados'),
              ...estados.map((e) => AppSelectItem(value: e, label: e)),
            ],
            onChanged: (value) => provider.actualizarFiltros(
              estado: (value == null || value.isEmpty) ? null : value,
              zona: provider.filtroZona,
            ),
          ),
          AppSelect<String>(
            hint: 'Zona',
            value: provider.filtroZona,
            items: [
              const AppSelectItem(value: '', label: 'Todas las zonas'),
              ...zonas.map((z) => AppSelectItem(value: z, label: z)),
            ],
            onChanged: (value) => provider.actualizarFiltros(
              estado: provider.filtroEstado,
              zona: (value == null || value.isEmpty) ? null : value,
            ),
          ),
        ],
      ),
    );
  }
}
