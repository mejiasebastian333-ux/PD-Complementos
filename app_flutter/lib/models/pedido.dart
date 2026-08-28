class Pedido {
  const Pedido({
    required this.idPedido,
    required this.cliente,
    required this.zona,
    required this.fechaCreacion,
    required this.estado,
    required this.metodoPago,
    required this.monto,
    this.fechaEntrega,
    this.repartidor,
  });

  final int idPedido;
  final String cliente;
  final String zona;
  final DateTime fechaCreacion;
  final DateTime? fechaEntrega;
  final String estado;
  final String? repartidor;
  final String metodoPago;
  final double monto;

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      idPedido: json['id_pedido'] as int,
      cliente: json['cliente'] as String,
      zona: json['zona'] as String,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaEntrega: json['fecha_entrega'] != null
          ? DateTime.parse(json['fecha_entrega'] as String)
          : null,
      estado: json['estado'] as String,
      repartidor: json['repartidor'] as String?,
      metodoPago: json['metodo_pago'] as String,
      // El backend devuelve "monto" como string (NUMERIC de Postgres
      // serializado por node-postgres), no como numero.
      monto: double.parse(json['monto'].toString()),
    );
  }
}
