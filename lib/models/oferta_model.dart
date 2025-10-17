import 'package:cloud_firestore/cloud_firestore.dart';
class OfertaModel {
  final String id;
  final String pedidoId;
  final String repartidorId;
  final double precio;
  final int tiempoEstimadoMin;
  final DateTime creada;

  OfertaModel({
    required this.id,
    required this.pedidoId,
    required this.repartidorId,
    required this.precio,
    required this.tiempoEstimadoMin,
    required this.creada,
  });

  factory OfertaModel.fromMap(Map<String, dynamic> map, String id) =>
      OfertaModel(
        id: id,
        pedidoId: map['pedidoId'],
        repartidorId: map['repartidorId'],
        precio: (map['precio'] as num).toDouble(),
        tiempoEstimadoMin: map['tiempoEstimadoMin'],
        creada: (map['creada'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
    'pedidoId': pedidoId,
    'repartidorId': repartidorId,
    'precio': precio,
    'tiempoEstimadoMin': tiempoEstimadoMin,
    'creada': creada,
  };
}
