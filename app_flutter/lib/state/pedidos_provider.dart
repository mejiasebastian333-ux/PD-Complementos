import 'package:flutter/foundation.dart';

import '../models/pedido.dart';
import '../services/pedidos_service.dart';

class PedidosProvider extends ChangeNotifier {
  PedidosProvider(this._service);

  final PedidosService _service;

  List<Pedido> _pedidos = [];
  bool _cargando = false;
  String? _error;
  String? filtroEstado;
  String? filtroZona;

  List<Pedido> get pedidos => _pedidos;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _pedidos = await _service.listar(estado: filtroEstado, zona: filtroZona);
    } catch (_) {
      _error =
          'No se pudo conectar con el servidor. Verifica que el backend este corriendo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void actualizarFiltros({String? estado, String? zona}) {
    filtroEstado = estado;
    filtroZona = zona;
    cargar();
  }

  /// Devuelve null si todo salio bien, o un mensaje de error para mostrar.
  Future<String?> crearPedido({
    required String cliente,
    required String zona,
    required String metodoPago,
    required double monto,
  }) async {
    try {
      await _service.crear(
        cliente: cliente,
        zona: zona,
        metodoPago: metodoPago,
        monto: monto,
      );
      await cargar();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> avanzarEstado(Pedido pedido, String nuevoEstado) async {
    try {
      await _service.actualizarEstado(pedido.idPedido, nuevoEstado);
      await cargar();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}
