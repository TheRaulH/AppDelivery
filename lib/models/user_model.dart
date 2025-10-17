import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { cliente, repartidor, vendedor, admin }

class UserModel {
  final String uid;
  final String nombre;
  final String correo;
  final String telefono;
  final UserRole rol;
  final String? fotoUrl;
  final bool activo;
  final DateTime creado;
  final GeoPoint? ubicacion;
  final String? direccion;
  final List<String> favoritosProductos;

  // 🆕 Campos para asignación automática
  final bool disponible; // si el repartidor está disponible para recibir pedidos
  final int pedidosActivos; // cuántos pedidos tiene en curso
  final DateTime? ultimaActualizacionDisponibilidad;

  
  UserModel({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.telefono,
    required this.rol,
    this.fotoUrl,
    this.activo = true,
    required this.creado,
    this.ubicacion,
    this.direccion,
    this.favoritosProductos = const [],
    this.disponible = false,
    this.pedidosActivos = 0,
    this.ultimaActualizacionDisponibilidad,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) => UserModel(
    uid: uid,
    nombre: map['nombre'],
    correo: map['correo'],
    telefono: map['telefono'],
    rol: UserRole.values.firstWhere((e) => e.name == map['rol']),
    fotoUrl: map['fotoUrl'],
    activo: map['activo'] ?? true,
    creado: (map['creado'] as Timestamp).toDate(),
    ubicacion: map['ubicacion'],
    direccion: map['direccion'],
    favoritosProductos: List<String>.from(map['favoritosProductos'] ?? []),
    disponible: map['disponible'] ?? false,
    pedidosActivos: map['pedidosActivos'] ?? 0,
    ultimaActualizacionDisponibilidad: map['ultimaActualizacionDisponibilidad'] != null
        ? (map['ultimaActualizacionDisponibilidad'] as Timestamp).toDate()
        : null,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'correo': correo,
    'telefono': telefono,
    'rol': rol.name,
    'fotoUrl': fotoUrl,
    'activo': activo,
    'creado': Timestamp.fromDate(creado),
    'ubicacion': ubicacion,
    'direccion': direccion,
    'favoritosProductos': favoritosProductos,
    'disponible': disponible,
    'pedidosActivos': pedidosActivos,
    'ultimaActualizacionDisponibilidad': ultimaActualizacionDisponibilidad != null
        ? Timestamp.fromDate(ultimaActualizacionDisponibilidad!)
        : null,
  };

  UserModel copyWith({
    String? uid,
    String? nombre,
    String? correo,
    String? telefono,
    UserRole? rol,
    String? fotoUrl,
    bool? activo,
    DateTime? creado,
    GeoPoint? ubicacion,
    String? direccion,
    List<String>? favoritosProductos,
    bool? disponible,
    int? pedidosActivos,
    DateTime? ultimaActualizacionDisponibilidad,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      telefono: telefono ?? this.telefono,
      rol: rol ?? this.rol,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      activo: activo ?? this.activo,
      creado: creado ?? this.creado,
      ubicacion: ubicacion ?? this.ubicacion,
      direccion: direccion ?? this.direccion,
      favoritosProductos: favoritosProductos ?? this.favoritosProductos,
      disponible: disponible ?? this.disponible,
      pedidosActivos: pedidosActivos ?? this.pedidosActivos,
      ultimaActualizacionDisponibilidad: ultimaActualizacionDisponibilidad ?? this.ultimaActualizacionDisponibilidad,
    );
  }
  bool get puedeAceptarPedidos => disponible && activo && pedidosActivos < 3;

}
