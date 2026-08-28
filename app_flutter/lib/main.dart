import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'screens/pedidos_list_screen.dart';
import 'services/pedidos_service.dart';
import 'state/pedidos_provider.dart';

void main() {
  runApp(const EcoDeliveryApp());
}

class EcoDeliveryApp extends StatelessWidget {
  const EcoDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PedidosProvider(PedidosService())..cargar(),
      child: MaterialApp(
        title: 'EcoDelivery',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const PedidosListScreen(),
      ),
    );
  }
}
