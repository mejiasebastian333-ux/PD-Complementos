import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../models/pedido.dart';

/// Llamadas HTTP directas a la API del backend. Sin capa extra de "cliente"
/// porque con 4 endpoints no hace falta esa indireccion.
class PedidosService {
  Future<List<Pedido>> listar({String? estado, String? zona}) async {
    final query = <String, String>{
      if (estado != null) 'estado': estado,
      if (zona != null) 'zona': zona,
    };
    final uri = Uri.parse(
      '$apiBaseUrl/pedidos',
    ).replace(queryParameters: query.isEmpty ? null : query);

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('No se pudo cargar la lista de pedidos.');
    }

    final data = jsonDecode(response.body) as List;
    return data.map((e) => Pedido.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Pedido> crear({
    required String cliente,
    required String zona,
    required String metodoPago,
    required double monto,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/pedidos'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'cliente': cliente,
        'zona': zona,
        'metodo_pago': metodoPago,
        'monto': monto,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(
        _extraerError(response.body) ?? 'No se pudo crear el pedido.',
      );
    }
    return Pedido.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Pedido> actualizarEstado(int id, String nuevoEstado) async {
    final response = await http.patch(
      Uri.parse('$apiBaseUrl/pedidos/$id/estado'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'estado': nuevoEstado}),
    );
    if (response.statusCode != 200) {
      throw Exception(
        _extraerError(response.body) ?? 'No se pudo actualizar el estado.',
      );
    }
    return Pedido.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  String? _extraerError(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data['errores'] is List) {
        return (data['errores'] as List).join('\n');
      }
      if (data is Map && data['error'] is String) {
        return data['error'] as String;
      }
    } catch (_) {
      // Cuerpo no era JSON valido; se usa el mensaje generico del caller.
    }
    return null;
  }
}
