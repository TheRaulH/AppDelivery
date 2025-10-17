 

class PedidoItem {
  final String productoId;
  final String nombre;
  final double precio;
  final int cantidad;
  final double subtotal;

  PedidoItem({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  }) : subtotal = precio * cantidad;

  factory PedidoItem.fromMap(Map<String, dynamic> map) {
    return PedidoItem(
      productoId: map['productoId'] ?? '',
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] as num).toDouble(),
      cantidad: map['cantidad'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'subtotal': subtotal,
    };
  }
}
