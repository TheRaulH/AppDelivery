import 'package:appdelivery/models/pedido_item_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PedidoModel {
  final String id;
  final String clienteId;
  final String negocioId;
  final String? repartidorId;
  final String? adminId;

  final List<PedidoItem> items;

  final double subtotal;
  final double costoEnvio;
  final double impuestos;
  final double total;

  final String direccionEntrega;
  final GeoPoint ubicacionCliente;
  final GeoPoint ubicacionNegocio;
  final GeoPoint? ubicacionRepartidor;

  final String metodoPago;
  final String estadoPago;

  final String estado;
  // Estados: "pendiente", "aceptado", "preparando", "listo_para_retirar", "en_camino", "entregado", "cancelado"

  final DateTime creado;
  final DateTime? aceptado;
  final DateTime? entregado;
  final DateTime? cancelado;
    final DateTime? listoParaRetirar;


  // 🆕 Campo para seguimiento de asignación
  final DateTime? asignadoRepartidor;

  PedidoModel({
    required this.id,
    required this.clienteId,
    required this.negocioId,
    this.repartidorId,
    this.adminId,
    required this.items,
    required this.subtotal,
    required this.costoEnvio,
    required this.impuestos,
    required this.total,
    required this.direccionEntrega,
    required this.ubicacionCliente,
    required this.ubicacionNegocio,
    this.ubicacionRepartidor,
    required this.metodoPago,
    required this.estadoPago,
    required this.estado,
    required this.creado,
    this.aceptado,
    this.entregado,
    this.cancelado,
    this.listoParaRetirar,
    this.asignadoRepartidor,
  });

  factory PedidoModel.fromMap(Map<String, dynamic> map, String id) {
    return PedidoModel(
      id: id,
      clienteId: map['clienteId'] ?? '',
      negocioId: map['negocioId'] ?? '',
      repartidorId: map['repartidorId'],
      adminId: map['adminId'],
      items:
          (map['items'] as List)
              .map((e) => PedidoItem.fromMap(Map<String, dynamic>.from(e)))
              .toList(),
      subtotal: (map['subtotal'] as num).toDouble(),
      costoEnvio: (map['costoEnvio'] as num).toDouble(),
      impuestos: (map['impuestos'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
      direccionEntrega: map['direccionEntrega'] ?? '',
      ubicacionCliente: map['ubicacionCliente'] ?? GeoPoint(0, 0),
      ubicacionNegocio: map['ubicacionNegocio'] ?? GeoPoint(0, 0),
      ubicacionRepartidor: map['ubicacionRepartidor'],
      metodoPago: map['metodoPago'] ?? 'efectivo',
      estadoPago: map['estadoPago'] ?? 'pendiente',
      estado: map['estado'] ?? 'pendiente',
      creado: (map['creado'] as Timestamp).toDate(),
      aceptado:
          map['aceptado'] != null
              ? (map['aceptado'] as Timestamp).toDate()
              : null,
      entregado:
          map['entregado'] != null
              ? (map['entregado'] as Timestamp).toDate()
              : null,
      cancelado:
          map['cancelado'] != null
              ? (map['cancelado'] as Timestamp).toDate()
              : null,
      listoParaRetirar: map['listoParaRetirar'] != null
          ? (map['listoParaRetirar'] as Timestamp).toDate()
          : null,
      asignadoRepartidor: map['asignadoRepartidor'] != null
          ? (map['asignadoRepartidor'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clienteId': clienteId,
      'negocioId': negocioId,
      'repartidorId': repartidorId,
      'adminId': adminId,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'costoEnvio': costoEnvio,
      'impuestos': impuestos,
      'total': total,
      'direccionEntrega': direccionEntrega,
      'ubicacionCliente': ubicacionCliente,
      'ubicacionNegocio': ubicacionNegocio,
      'ubicacionRepartidor': ubicacionRepartidor,
      'metodoPago': metodoPago,
      'estadoPago': estadoPago,
      'estado': estado,
      'creado': creado,
      'aceptado': aceptado,
      'entregado': entregado,
      'cancelado': cancelado,
      'listoParaRetirar': listoParaRetirar,
      'asignadoRepartidor': asignadoRepartidor,
    };
  }

  PedidoModel copyWith({
    String? id,
    String? clienteId,
    String? negocioId,
    String? repartidorId,
    String? adminId,
    List<PedidoItem>? items,
    double? subtotal,
    double? costoEnvio,
    double? impuestos,
    double? total,
    String? direccionEntrega,
    GeoPoint? ubicacionCliente,
    GeoPoint? ubicacionNegocio,
    GeoPoint? ubicacionRepartidor,
    String? metodoPago,
    String? estadoPago,
    String? estado,
    DateTime? creado,
    DateTime? aceptado,
    DateTime? entregado,
    DateTime? cancelado,
    DateTime? listoParaRetirar,
    DateTime? asignadoRepartidor,
  }) {
    return PedidoModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      negocioId: negocioId ?? this.negocioId,
      repartidorId: repartidorId ?? this.repartidorId,
      adminId: adminId ?? this.adminId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      costoEnvio: costoEnvio ?? this.costoEnvio,
      impuestos: impuestos ?? this.impuestos,
      total: total ?? this.total,
      direccionEntrega: direccionEntrega ?? this.direccionEntrega,
      ubicacionCliente: ubicacionCliente ?? this.ubicacionCliente,
      ubicacionNegocio: ubicacionNegocio ?? this.ubicacionNegocio,
      ubicacionRepartidor: ubicacionRepartidor ?? this.ubicacionRepartidor,
      metodoPago: metodoPago ?? this.metodoPago,
      estadoPago: estadoPago ?? this.estadoPago,
      estado: estado ?? this.estado,
      creado: creado ?? this.creado,
      aceptado: aceptado ?? this.aceptado,
      entregado: entregado ?? this.entregado,
      cancelado: cancelado ?? this.cancelado,
      listoParaRetirar: listoParaRetirar ?? this.listoParaRetirar,
      asignadoRepartidor: asignadoRepartidor ?? this.asignadoRepartidor,
    );
  }
}
