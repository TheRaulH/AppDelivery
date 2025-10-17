import 'package:cloud_firestore/cloud_firestore.dart';

class ProductoModel {
  final String id; // ID del producto en Firestore
  final String negocioId; // ID del negocio dueño del producto
  final String nombre;
  final String descripcion;
  final double precio;
  final String tipo;
  final String? imagenUrl;
  final bool disponible;
  final DateTime creado;
  final int? stock; // Opcional, si manejas inventario
  final List<String>? etiquetas; // Tags para búsqueda rápida
  final double? precioPromocional;

  ProductoModel({
    required this.id,
    required this.negocioId,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.tipo,
    this.imagenUrl,
    this.disponible = true,
    required this.creado,
    this.stock,
    this.etiquetas,
    this.precioPromocional,
  });

  factory ProductoModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductoModel(
      id: id,
      negocioId: map['negocioId'],
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
      precio: (map['precio'] as num).toDouble(),
      tipo: map['tipo'] ?? '',
      imagenUrl: map['imagenUrl'],
      disponible: map['disponible'] ?? true,
      creado: (map['creado'] as Timestamp).toDate(),
      stock: map['stock'] as int?,
      etiquetas:
          map['etiquetas'] != null ? List<String>.from(map['etiquetas']) : null,
      precioPromocional: (map['precioPromocional'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'negocioId': negocioId,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'tipo': tipo,
      'imagenUrl': imagenUrl,
      'disponible': disponible,
      'creado': creado,
      'stock': stock,
      'etiquetas': etiquetas,
      'precioPromocional': precioPromocional,
    };
  }

  //funcion copyWith
  ProductoModel copyWith({
    String? id,
    String? negocioId,
    String? nombre,
    String? descripcion,
    double? precio,
    String? tipo,
    String? imagenUrl,
    bool? disponible,
    DateTime? creado,
    int? stock,
    List<String>? etiquetas,
    double? precioPromocional,
  }) {
    return ProductoModel(
      id: id ?? this.id,
      negocioId: negocioId ?? this.negocioId,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      tipo: tipo ?? this.tipo,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      disponible: disponible ?? this.disponible,
      creado: creado ?? this.creado,
      stock: stock ?? this.stock,
      etiquetas: etiquetas ?? this.etiquetas,
      precioPromocional: precioPromocional ?? this.precioPromocional,
    );
  }
}

