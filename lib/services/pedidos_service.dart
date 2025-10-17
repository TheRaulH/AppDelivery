
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pedido_model.dart';
import '../models/user_model.dart';
import 'package:appdelivery/core/utils.dart';

class PedidosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  FirebaseFirestore get db => _db;

  /// 🔹 Crear un nuevo pedido (CLIENTE)
  Future<String> crearPedido(PedidoModel pedido) async {
    final doc = _db.collection('pedidos').doc();
    final pedidoConId = pedido.copyWith(id: doc.id);
    await doc.set(pedidoConId.toMap());
    return doc.id;
  }

  /// 🔹 Obtener pedidos de un cliente
  Stream<List<PedidoModel>> obtenerPedidosCliente(String clienteId) {
    return _db
        .collection('pedidos')
        .where('clienteId', isEqualTo: clienteId)
        .orderBy('creado', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PedidoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// 🔹 Obtener pedidos de un negocio (VENDEDOR)
  Stream<List<PedidoModel>> obtenerPedidosNegocio(String negocioId) {
    return _db
        .collection('pedidos')
        .where('negocioId', isEqualTo: negocioId)
        .orderBy('creado', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PedidoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// 🔹 Obtener pedidos asignados a un repartidor
  Stream<List<PedidoModel>> obtenerPedidosRepartidor(String repartidorId) {
    return _db
        .collection('pedidos')
        .where('repartidorId', isEqualTo: repartidorId)
        .orderBy('creado', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PedidoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// 🔹 Obtener todos los pedidos (ADMIN)
  Stream<List<PedidoModel>> obtenerTodosPedidos() {
    return _db
        .collection('pedidos')
        .orderBy('creado', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PedidoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// 🔹 Actualizar estado del pedido
  Future<void> actualizarEstado(String pedidoId, String nuevoEstado) async {
    final updateData = {
      'estado': nuevoEstado,
      if (nuevoEstado == 'aceptado') 'aceptado': FieldValue.serverTimestamp(),
      if (nuevoEstado == 'entregado') 'entregado': FieldValue.serverTimestamp(),
      if (nuevoEstado == 'cancelado') 'cancelado': FieldValue.serverTimestamp(),
      if (nuevoEstado == 'listo_para_retirar')
        'listo_para_retirar': FieldValue.serverTimestamp(),
    };

    await _db.collection('pedidos').doc(pedidoId).update(updateData);
  }

  /// 🔹 Asignar repartidor a un pedido (VENDEDOR o ADMIN)
  Future<void> asignarRepartidor(String pedidoId, String repartidorId) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'repartidorId': repartidorId,
      'asignadoRepartidor': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 Actualizar ubicación del repartidor (REPARTIDOR)
  Future<void> actualizarUbicacionRepartidor(
    String pedidoId,
    GeoPoint nuevaUbicacion,
  ) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'ubicacionRepartidor': nuevaUbicacion,
    });
  }

  /// 🔹 Actualizar estado del pago
  Future<void> actualizarEstadoPago(
    String pedidoId,
    String nuevoEstadoPago,
  ) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'estadoPago': nuevoEstadoPago,
    });
  }

  /// 🔹 Cancelar pedido (CLIENTE, VENDEDOR o ADMIN)
  Future<void> cancelarPedido(String pedidoId, {String? motivo}) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'estado': 'cancelado',
      'cancelado': FieldValue.serverTimestamp(),
      'motivoCancelacion': motivo,
    });
  }

  /// 🔹 Obtener un pedido por ID
  Future<PedidoModel?> obtenerPedidoPorId(String pedidoId) async {
    final doc = await _db.collection('pedidos').doc(pedidoId).get();
    if (!doc.exists) return null;
    return PedidoModel.fromMap(doc.data()!, doc.id);
  }

  // 🆕 NUEVOS MÉTODOS PARA ASIGNACIÓN AUTOMÁTICA

  /// 🔹 Buscar repartidores disponibles cercanos
  Future<List<UserModel>> buscarRepartidoresDisponibles(
    GeoPoint ubicacionNegocio,
    double radioKm,
  ) async {
    try {
      // Obtener todos los repartidores disponibles
      final querySnapshot =
          await _db
              .collection('users')
              .where('rol', isEqualTo: 'repartidor')
              .where('disponible', isEqualTo: true)
              .where('activo', isEqualTo: true)
              .where(
                'pedidosActivos',
                isLessThan: 3,
              ) // Máximo 3 pedidos activos
              .get();

      final repartidores =
          querySnapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList();

      print('Found ${repartidores.length} available couriers');

      // Filtrar por distancia (implementación básica)
      return _filtrarRepartidoresCercanos(
        repartidores,
        ubicacionNegocio,
        radioKm,
      );
      
    } catch (e) {
      print('Error buscando repartidores: $e');
      throw Exception('Error buscando repartidores: $e');
    }
  }

  /// 🔹 Filtrar repartidores por distancia
  List<UserModel> _filtrarRepartidoresCercanos(
    List<UserModel> repartidores,
    GeoPoint ubicacionNegocio,
    double radioKm,
  ) {

    print('Filtering couriers within $radioKm km of business location');
    return repartidores.where((repartidor) {
      if (repartidor.ubicacion == null) return false;

      print('ubicacion negocio: ${ubicacionNegocio.latitude}, ${ubicacionNegocio.longitude}');
      print('ubicacion repartidor: ${repartidor.ubicacion!.latitude}, ${repartidor.ubicacion!.longitude}');

      final distancia = AppUtils.calcularDistancia(
        ubicacionNegocio.latitude,
        ubicacionNegocio.longitude,
        repartidor.ubicacion!.latitude,
        repartidor.ubicacion!.longitude,
      );

      print('Found ${repartidores.length} nearby couriers');
      print('Distance to courier ${repartidor.uid}: $distancia km');

      return distancia <= radioKm;
    }).toList();
  }

  

  /// 🔹 Notificar a un repartidor sobre un nuevo pedido
  Future<void> notificarRepartidor(String repartidorId, String pedidoId) async {
    await _db
        .collection('users')
        .doc(repartidorId)
        .collection('notificaciones_pedidos')
        .doc(pedidoId)
        .set({
          'pedidoId': pedidoId,
          'timestamp': FieldValue.serverTimestamp(),
          'estado': 'pendiente',
          'leido': false,
        });
  }

  /// 🔹 Procesar respuesta del repartidor
  Future<bool> procesarRespuestaRepartidor(
    String repartidorId,
    String pedidoId,
    bool aceptado,
  ) async {
    try {
      if (aceptado) {
        // Asignar pedido al repartidor
        await asignarRepartidor(pedidoId, repartidorId);

        // Actualizar contador de pedidos activos del repartidor
        await _actualizarContadorPedidosRepartidor(repartidorId, 1);

        // Cambiar estado del pedido a "asignado" o "en_camino"
        await actualizarEstado(pedidoId, 'en_camino');

        // Marcar notificación como procesada
        await _marcarNotificacionProcesada(repartidorId, pedidoId, true);

        return true;
      } else {
        // Marcar notificación como rechazada
        await _marcarNotificacionProcesada(repartidorId, pedidoId, false);

        return false;
      }
    } catch (e) {
      throw Exception('Error procesando respuesta: $e');
    }
  }

  /// 🔹 Actualizar contador de pedidos activos del repartidor
  Future<void> _actualizarContadorPedidosRepartidor(
    String repartidorId,
    int incremento,
  ) async {
    await _db.collection('users').doc(repartidorId).update({
      'pedidosActivos': FieldValue.increment(incremento),
    });
  }

  /// 🔹 Marcar notificación como procesada
  Future<void> _marcarNotificacionProcesada(
    String repartidorId,
    String pedidoId,
    bool aceptado,
  ) async {
    await _db
        .collection('users')
        .doc(repartidorId)
        .collection('notificaciones_pedidos')
        .doc(pedidoId)
        .update({
          'procesado': true,
          'aceptado': aceptado,
          'timestampRespuesta': FieldValue.serverTimestamp(),
        });
  }

  /// 🔹 Liberar pedido si ningún repartidor lo acepta
  Future<void> liberarPedidoSinAsignar(String pedidoId) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'repartidorId': null,
      'asignadoRepartidor': null,
      'estado':
          'listo_para_retirar', // Volver a estado disponible para asignación
    });
  }

  /// 🔹 Obtener pedidos que esperan asignación
  Stream<List<PedidoModel>> obtenerPedidosPendientesAsignacion() {
    return _db
        .collection('pedidos')
        .where('estado', isEqualTo: 'listo_para_retirar')
        .where('repartidorId', isNull: true)
        .orderBy('creado', descending: false) // Los más antiguos primero
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PedidoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// 🔹 Actualizar disponibilidad del repartidor
  Future<void> actualizarDisponibilidadRepartidor(
    String repartidorId,
    bool disponible,
  ) async {
    await _db.collection('users').doc(repartidorId).update({
      'disponible': disponible,
      'ultimaActualizacionDisponibilidad': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 Obtener estadísticas de repartidores
  Future<Map<String, dynamic>> obtenerEstadisticasRepartidor(
    String repartidorId,
  ) async {
    final pedidosSnapshot =
        await _db
            .collection('pedidos')
            .where('repartidorId', isEqualTo: repartidorId)
            .get();

    final totalPedidos = pedidosSnapshot.docs.length;
    final pedidosEntregados =
        pedidosSnapshot.docs
            .where((doc) => doc.data()['estado'] == 'entregado')
            .length;
    final pedidosActivos =
        pedidosSnapshot.docs
            .where(
              (doc) =>
                  doc.data()['estado'] == 'en_camino' ||
                  doc.data()['estado'] == 'listo_para_retirar',
            )
            .length;

    return {
      'totalPedidos': totalPedidos,
      'pedidosEntregados': pedidosEntregados,
      'pedidosActivos': pedidosActivos,
      'ratioEntrega': totalPedidos > 0 ? pedidosEntregados / totalPedidos : 0,
    };
  }

  //funcion await _service.actualizarPedidoConRepartidor(
  Future<void> actualizarPedidoConRepartidor(
     {required String pedidoId, required String repartidorId}
  ) async {
    await _db.collection('pedidos').doc(pedidoId).update({
      'repartidorId': repartidorId,
      'asignadoRepartidor': FieldValue.serverTimestamp(),
      'estado': 'en_camino',
    });
  }
}
