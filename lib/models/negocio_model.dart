import 'package:cloud_firestore/cloud_firestore.dart';

class NegocioModel {
  final String id;
  final String ownerUid;
  final String nombreNegocio;
  final String descripcion;
  final String categoria;
  final GeoPoint ubicacion;
  final String direccion;
  final String? telefono; // Añadido teléfono
  final String? fotoUrl;
  final Map<String, String>? horarios;

  NegocioModel({
    required this.id,
    required this.ownerUid,
    required this.nombreNegocio,
    required this.descripcion,
    required this.categoria,
    required this.ubicacion,
    required this.direccion,
    this.telefono, // Añadido
    this.fotoUrl,
    this.horarios,
  });

  factory NegocioModel.fromMap(Map<String, dynamic> map, String id) {
    return NegocioModel(
      id: id,
      ownerUid: map['ownerUid'] ?? '',
      nombreNegocio: map['nombreNegocio'] ?? '',
      descripcion: map['descripcion'] ?? '',
      categoria: map['categoria'] ?? '',
      ubicacion: map['ubicacion'] ?? GeoPoint(0, 0), // Valor por defecto
      direccion: map['direccion'] ?? '',
      telefono: map['telefono'], // Añadido
      fotoUrl: map['fotoUrl'],
      horarios:
          map['horarios'] != null
              ? Map<String, String>.from(map['horarios'])
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'nombreNegocio': nombreNegocio,
      'descripcion': descripcion,
      'categoria': categoria,
      'ubicacion': ubicacion,
      'direccion': direccion,
      'telefono': telefono, // Añadido
      'fotoUrl': fotoUrl,
      'horarios': horarios,
    };
  }

  // Método copyWith para facilitar las actualizaciones
  NegocioModel copyWith({
    String? id,
    String? ownerUid,
    String? nombreNegocio,
    String? descripcion,
    String? categoria,
    GeoPoint? ubicacion,
    String? direccion,
    String? telefono,
    String? fotoUrl,
    Map<String, String>? horarios,
  }) {
    return NegocioModel(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      nombreNegocio: nombreNegocio ?? this.nombreNegocio,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      ubicacion: ubicacion ?? this.ubicacion,
      direccion: direccion ?? this.direccion,
      telefono: telefono ?? this.telefono,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      horarios: horarios ?? this.horarios,
    );
  }
}
