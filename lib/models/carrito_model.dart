 

class CarritoItem {
  final String productoId;
  final String nombre;
  final double precio;
  final int cantidad;
  final String? imagenUrl;
  final String negocioId; // ID del negocio al que pertenece el producto

  CarritoItem({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.cantidad,
    this.imagenUrl,
    required this.negocioId,
  });

  double get subtotal => precio * cantidad;

  factory CarritoItem.fromMap(Map<String, dynamic> map) {
    return CarritoItem(
      productoId: map['productoId'] ?? '',
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] as num).toDouble(),
      cantidad: map['cantidad'] ?? 1,
      imagenUrl: map['imagenUrl'],
      negocioId: map['negocioId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'imagenUrl': imagenUrl,
      'negocioId': negocioId,
    };
  }

  CarritoItem copyWith({
    String? productoId,
    String? nombre,
    double? precio,
    int? cantidad,
    String? imagenUrl,
    String? negocioId,
  }) {
    return CarritoItem(
      productoId: productoId ?? this.productoId,
      nombre: nombre ?? this.nombre,
      precio: precio ?? this.precio,
      cantidad: cantidad ?? this.cantidad,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      negocioId: negocioId ?? this.negocioId,
    );
  }
}

class CarritoModel {
  final List<CarritoItem> items;
  final String?
  negocioId; // ID del negocio actual (si todos los productos son del mismo negocio)

  CarritoModel({List<CarritoItem>? items, this.negocioId})
    : items = items ?? [];

  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.cantidad);
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  // Verifica si el carrito contiene productos de múltiples negocios
  bool get tieneMultiplesNegocios {
    if (items.isEmpty) return false;
    final firstNegocioId = items.first.negocioId;
    return items.any((item) => item.negocioId != firstNegocioId);
  }

  // Obtiene la lista de IDs de negocios en el carrito
  List<String> get negociosIds {
    return items.map((item) => item.negocioId).toSet().toList();
  }

  factory CarritoModel.fromMap(Map<String, dynamic> map) {
    return CarritoModel(
      items:
          (map['items'] as List?)
              ?.map((e) => CarritoItem.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
      negocioId: map['negocioId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'items': items.map((e) => e.toMap()).toList(),
      'negocioId': negocioId,
    };
  }

  CarritoModel copyWith({List<CarritoItem>? items, String? negocioId}) {
    return CarritoModel(
      items: items ?? this.items,
      negocioId: negocioId ?? this.negocioId,
    );
  }

  int cantidadDeProducto(String id) {
    final item = items.firstWhere(
      (item) => item.productoId == id,
      orElse: () => CarritoItem(
        productoId: '',
        nombre: '',
        precio: 0,
        cantidad: 0,
        negocioId: '',
      ),
    );
    return item.cantidad;
  }
}
