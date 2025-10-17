import 'dart:async';

import 'package:appdelivery/core/utils.dart';
import 'package:appdelivery/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pedido_model.dart';
import '../services/pedidos_service.dart';
import '../providers/auth_provider.dart';

// 🔹 ESTADOS PARA EL PROVIDER

/// Estado de carga de pedidos
enum PedidosLoadingState { initial, loading, loaded, error }

/// Estado completo para pedidos
class PedidosState {
  final List<PedidoModel> pedidos;
  final PedidosLoadingState loadingState;
  final String? errorMessage;
  final bool isCreatingPedido;
  final bool isUpdatingPedido;
  final bool isProcessing;
  final Map<String, PedidoModel> pedidosCache;
  final DateTime? lastUpdated;

  const PedidosState({
    this.pedidos = const [],
    this.loadingState = PedidosLoadingState.initial,
    this.errorMessage,
    this.isCreatingPedido = false,
    this.isUpdatingPedido = false,
    this.isProcessing = false,
    this.pedidosCache = const {},
    this.lastUpdated,
  });

  PedidosState copyWith({
    List<PedidoModel>? pedidos,
    PedidosLoadingState? loadingState,
    String? errorMessage,
    bool? isCreatingPedido,
    bool? isUpdatingPedido,
    bool? isProcessing,
    Map<String, PedidoModel>? pedidosCache,
    DateTime? lastUpdated,
    bool clearError = false,
  }) {
    return PedidosState(
      pedidos: pedidos ?? this.pedidos,
      loadingState: loadingState ?? this.loadingState,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isCreatingPedido: isCreatingPedido ?? this.isCreatingPedido,
      isUpdatingPedido: isUpdatingPedido ?? this.isUpdatingPedido,
      isProcessing: isProcessing ?? this.isProcessing,
      pedidosCache: pedidosCache ?? this.pedidosCache,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  bool get hasError => errorMessage != null;
  bool get isLoading => loadingState == PedidosLoadingState.loading;
  bool get hasData => pedidos.isNotEmpty; 

  List<PedidoModel> get pedidosPendientes =>
      pedidos.where((p) => p.estado == 'pendiente').toList();
  List<PedidoModel> get pedidosAceptados =>
      pedidos.where((p) => p.estado == 'aceptado').toList();
  List<PedidoModel> get pedidosPreparando =>
      pedidos.where((p) => p.estado == 'preparando').toList();
  List<PedidoModel> get pedidosEnCamino =>
      pedidos.where((p) => p.estado == 'en_camino').toList();
  List<PedidoModel> get pedidosEntregados =>
      pedidos.where((p) => p.estado == 'entregado').toList();
  List<PedidoModel> get pedidosListosParaRetirar =>
      pedidos.where((p) => p.estado == 'listo_para_retirar').toList();
}

// 🔹 PROVIDER DEL SERVICIO
final pedidosServiceProvider = Provider<PedidosService>((ref) {
  return PedidosService();
});

// 🔹 NOTIFIER PRINCIPAL
class PedidosNotifier extends StateNotifier<PedidosState> {
  final PedidosService _service;
  final Ref _ref;

  // Stream subscriptions para diferentes tipos de pedidos
  StreamSubscription<List<PedidoModel>>? _pedidosSubscription;

  PedidosNotifier(this._service, this._ref) : super(const PedidosState());

  @override
  void dispose() {
    _pedidosSubscription?.cancel();
    super.dispose();
  }

  // 🔹 MÉTODOS PRINCIPALES

  /// Inicializar pedidos según el tipo de usuario
  Future<void> initializePedidos({String? userId, UserRole? userType}) async {
    try {
      state = state.copyWith(
        loadingState: PedidosLoadingState.loading,
        clearError: true,
      );

      // Si no se proporciona userId/userType, obtenerlos del auth provider
      final authState = _ref.read(authStateProvider);
      final currentUserId = userId ?? authState.user?.uid;
      final currentUserType = userType ?? authState.user?.rol;

      if (currentUserId == null || currentUserType == null) {
        throw Exception('Usuario no autenticado');
      }

      // Cancelar subscription anterior si existe
      await _pedidosSubscription?.cancel();

      // Iniciar stream según el tipo de usuario
      Stream<List<PedidoModel>> pedidosStream;

      switch (currentUserType) {
        case UserRole.cliente:
          pedidosStream = _service.obtenerPedidosCliente(currentUserId);
          break;

        case UserRole.vendedor:
          // 🔹 Buscar el negocio que pertenece a este vendedor
          final querySnapshot =
              await FirebaseFirestore.instance
                  .collection('negocios')
                  .where('ownerUid', isEqualTo: currentUserId)
                  .limit(1)
                  .get();

          if (querySnapshot.docs.isEmpty) {
            throw Exception('El vendedor no tiene un negocio asociado');
          }

          final negocioId = querySnapshot.docs.first.id;

          pedidosStream = _service.obtenerPedidosNegocio(negocioId);
          break;

        case UserRole.repartidor:
          pedidosStream = _service.obtenerPedidosRepartidor(currentUserId);
          break;

        case UserRole.admin:
          pedidosStream = _service.obtenerTodosPedidos();
          break;
      }

      // Suscribirse al stream
      _pedidosSubscription = pedidosStream.listen(
        (pedidos) {
          final cache = <String, PedidoModel>{};
          for (final pedido in pedidos) {
            cache[pedido.id] = pedido;
          }

          state = state.copyWith(
            pedidos: pedidos,
            loadingState: PedidosLoadingState.loaded,
            pedidosCache: cache,
            lastUpdated: DateTime.now(),
            clearError: true,
          );
        },
        onError: (error) {
          state = state.copyWith(
            loadingState: PedidosLoadingState.error,
            errorMessage: _getErrorMessage(error),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        loadingState: PedidosLoadingState.error,
        errorMessage: _getErrorMessage(e),
      );
    }
  }

  /// Crear nuevo pedido (CLIENTE)
  Future<String?> crearPedido(PedidoModel pedido) async {
    try {
      state = state.copyWith(isCreatingPedido: true, clearError: true);

      final pedidoId = await _service.crearPedido(pedido);

      state = state.copyWith(isCreatingPedido: false);
      return pedidoId;
    } catch (e) {
      state = state.copyWith(
        isCreatingPedido: false,
        errorMessage: _getErrorMessage(e),
      );
      return null;
    }
  }

  // 🆕 MÉTODO PARA ASIGNACIÓN AUTOMÁTICA
  Future<void> asignarRepartidorAutomatico(String pedidoId) async {
    try {
      state = state.copyWith(isProcessing: true);

      // 1. Obtener el pedido
      final pedido = await _service.obtenerPedidoPorId(pedidoId);
      if (pedido == null) throw Exception('Pedido no encontrado');

      // 2. Buscar repartidores disponibles cercanos (ej: 200 km de radio)
      final repartidoresDisponibles = await _service
          .buscarRepartidoresDisponibles(pedido.ubicacionNegocio, 200.0);

      if (repartidoresDisponibles.isEmpty) {
        // ❌ No hay repartidores → marcar pedido
        await _service.actualizarEstado(pedidoId, 'listo_para_retirar');
        throw Exception('No hay repartidores disponibles en este momento');
      }

      // 3. Ordenar por proximidad
      repartidoresDisponibles.sort((a, b) {
        final distA = AppUtils.calcularDistancia(
          pedido.ubicacionNegocio.latitude,
          pedido.ubicacionNegocio.longitude,
          a.ubicacion!.latitude,
          a.ubicacion!.longitude,
        );

        final distB = AppUtils.calcularDistancia(
          pedido.ubicacionNegocio.latitude,
          pedido.ubicacionNegocio.longitude,
          b.ubicacion!.latitude,
          b.ubicacion!.longitude,
        );

        return distA.compareTo(distB);
      });

      // 4. Intentar asignar en orden
      bool asignado = false;
      for (final repartidor in repartidoresDisponibles) {
        try {
          // Notificar al repartidor
          await _service.notificarRepartidor(repartidor.uid, pedidoId);

          // Esperar respuesta (timeout de 60s)
          final respuesta = await _esperarRespuestaRepartidor(
            repartidor.uid,
            pedidoId,
          );

          if (respuesta == true) {
            // ✅ Repartidor aceptó
            await _service.actualizarPedidoConRepartidor(
              pedidoId: pedidoId,
              repartidorId: repartidor.uid,
            );
            await _service.actualizarEstado(pedidoId, 'asignado');
            asignado = true;
            break;
          } else {
            // ❌ Rechazado o timeout → probar siguiente
            continue;
          }
        } catch (e) {
          // Falló con este repartidor, continuar con el siguiente
          continue;
        }
      }

      if (!asignado) {
        // ⏱ Si ninguno aceptó → marcar pedido como "listo_para_retirar"
        await _service.actualizarEstado(pedidoId, 'listo_para_retirar');
        throw Exception('Ningún repartidor aceptó el pedido');
      }
    } catch (e) {
      state = state.copyWith(errorMessage: 'Error en asignación: $e');
      rethrow;
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }


  Future<bool> _esperarRespuestaRepartidor(
    String repartidorId,
    String pedidoId,
  ) {
    final completer = Completer<bool>();
    final timeout = Duration(seconds: 60);

    final sub = _service.db
        .collection('users')
        .doc(repartidorId)
        .collection('notificaciones_pedidos')
        .doc(pedidoId)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data();
            if (data?['procesado'] == true) {
              completer.complete(data?['aceptado'] == true);
            }
          }
        });

    // Si pasa el timeout sin respuesta
    Future.delayed(timeout, () {
      if (!completer.isCompleted) completer.complete(false);
    });

    // Cancelar subscripción al terminar
    return completer.future.whenComplete(() => sub.cancel());
  }


  // 🆕 ACTUALIZAR ESTADO CON ASIGNACIÓN AUTOMÁTICA
  Future<bool> actualizarEstado(String pedidoId, String nuevoEstado) async {
    try {
      state = state.copyWith(isProcessing: true);

      await _service.actualizarEstado(pedidoId, nuevoEstado);

      // 🆕 ASIGNACIÓN AUTOMÁTICA AL CAMBIAR A "listo_para_retirar"
      if (nuevoEstado == 'listo_para_retirar') {
        // Pequeña pausa antes de asignar
        await Future.delayed(const Duration(seconds: 2));
        await asignarRepartidorAutomatico(pedidoId);
      }

      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Error: $e');
      return false;
    } finally {
      state = state.copyWith(isProcessing: false);
    }
  }

  /// Asignar repartidor (VENDEDOR/ADMIN)
  Future<bool> asignarRepartidor(String pedidoId, String repartidorId) async {
    try {
      state = state.copyWith(isUpdatingPedido: true, clearError: true);

      await _service.asignarRepartidor(pedidoId, repartidorId);

      state = state.copyWith(isUpdatingPedido: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isUpdatingPedido: false,
        errorMessage: _getErrorMessage(e),
      );
      return false;
    }
  }

  /// Actualizar ubicación del repartidor (REPARTIDOR)
  Future<bool> actualizarUbicacionRepartidor(
    String pedidoId,
    GeoPoint nuevaUbicacion,
  ) async {
    try {
      await _service.actualizarUbicacionRepartidor(pedidoId, nuevaUbicacion);
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: _getErrorMessage(e));
      return false;
    }
  }

  /// Actualizar estado del pago
  Future<bool> actualizarEstadoPago(
    String pedidoId,
    String nuevoEstadoPago,
  ) async {
    try {
      state = state.copyWith(isUpdatingPedido: true, clearError: true);

      await _service.actualizarEstadoPago(pedidoId, nuevoEstadoPago);

      state = state.copyWith(isUpdatingPedido: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isUpdatingPedido: false,
        errorMessage: _getErrorMessage(e),
      );
      return false;
    }
  }

  /// Cancelar pedido
  Future<bool> cancelarPedido(String pedidoId, {String? motivo}) async {
    try {
      state = state.copyWith(isUpdatingPedido: true, clearError: true);

      await _service.cancelarPedido(pedidoId, motivo: motivo);

      state = state.copyWith(isUpdatingPedido: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isUpdatingPedido: false,
        errorMessage: _getErrorMessage(e),
      );
      return false;
    }
  }

  /// Obtener pedido por ID (con cache)
  Future<PedidoModel?> obtenerPedidoPorId(String pedidoId) async {
    try {
      // Verificar cache primero
      if (state.pedidosCache.containsKey(pedidoId)) {
        return state.pedidosCache[pedidoId];
      }

      // Si no está en cache, obtener de Firestore
      final pedido = await _service.obtenerPedidoPorId(pedidoId);

      if (pedido != null) {
        // Actualizar cache
        final updatedCache = Map<String, PedidoModel>.from(state.pedidosCache);
        updatedCache[pedidoId] = pedido;

        state = state.copyWith(pedidosCache: updatedCache);
      }

      return pedido;
    } catch (e) {
      state = state.copyWith(errorMessage: _getErrorMessage(e));
      return null;
    }
  }

  // 🔹 MÉTODOS DE FILTRADO Y UTILIDAD

  /// Filtrar pedidos por estado
  List<PedidoModel> filtrarPorEstado(String estado) {
    return state.pedidos.where((pedido) => pedido.estado == estado).toList();
  }

  /// Obtener pedidos pendientes
  List<PedidoModel> get pedidosPendientes => filtrarPorEstado('pendiente');

  /// Obtener pedidos aceptados
  List<PedidoModel> get pedidosAceptados => filtrarPorEstado('aceptado');

  /// Obtener pedidos en preparación
  List<PedidoModel> get pedidosPreparando => filtrarPorEstado('preparando');

  /// Obtener pedidos en camino
  List<PedidoModel> get pedidosEnCamino => filtrarPorEstado('en_camino');

  /// Obtener pedidos entregados
  List<PedidoModel> get pedidosEntregados => filtrarPorEstado('entregado');

  /// Obtener pedidos cancelados
  List<PedidoModel> get pedidosCancelados => filtrarPorEstado('cancelado');

  /// Obtener estadísticas básicas
  Map<String, int> get estadisticas {
    final stats = <String, int>{};
    for (final pedido in state.pedidos) {
      stats[pedido.estado] = (stats[pedido.estado] ?? 0) + 1;
    }
    return stats;
  }

  /// Limpiar error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Refrescar pedidos
  Future<void> refresh() async {
    final authState = _ref.read(authStateProvider);
    await initializePedidos(
      userId: authState.user?.uid,
      userType: authState.user!.rol,
    );
  }

  // 🔹 MÉTODOS PRIVADOS

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'No tienes permisos para realizar esta acción';
        case 'not-found':
          return 'Pedido no encontrado';
        case 'unavailable':
          return 'Servicio temporalmente no disponible';
        default:
          print('Error de Firebase: ${error.message}');
          return 'Error de Firebase: ${error.message}';
      }
    }
    return error.toString();
  }
}

// 🔹 PROVIDERS PRINCIPALES
final pedidosProvider = StateNotifierProvider<PedidosNotifier, PedidosState>((
  ref,
) {
  final service = ref.read(pedidosServiceProvider);
  return PedidosNotifier(service, ref);
});

// 🔹 PROVIDERS DE CONVENIENCIA

/// Provider que obtiene pedidos específicos por estado
final pedidosPorEstadoProvider = Provider.family<List<PedidoModel>, String>((
  ref,
  estado,
) {
  final pedidosState = ref.watch(pedidosProvider);
  return pedidosState.pedidos
      .where((pedido) => pedido.estado == estado)
      .toList();
});

/// Provider para pedidos pendientes
final pedidosPendientesProvider = Provider<List<PedidoModel>>((ref) {
  return ref.watch(pedidosPorEstadoProvider('pendiente'));
});

/// Provider para pedidos activos (no entregados ni cancelados)
final pedidosActivosProvider = Provider<List<PedidoModel>>((ref) {
  final pedidosState = ref.watch(pedidosProvider);
  return pedidosState.pedidos
      .where(
        (pedido) =>
            pedido.estado != 'entregado' && pedido.estado != 'cancelado',
      )
      .toList();
});

/// Provider para pedidos activos de un usuario por uid
final pedidosActivosPorUsuarioProvider =
    Provider.family<List<PedidoModel>, String>((ref, userId) {
      final pedidosState = ref.watch(pedidosProvider);

      return pedidosState.pedidos
          .where(
            (pedido) =>
                pedido.estado != 'entregado' &&
                pedido.estado != 'cancelado' &&
                pedido.clienteId == userId,
          )
          .toList();
    });

/// Provider para estadísticas de pedidos
final estadisticasPedidosProvider = Provider<Map<String, int>>((ref) {
  final pedidosState = ref.watch(pedidosProvider);
  final stats = <String, int>{};
  for (final pedido in pedidosState.pedidos) {
    stats[pedido.estado] = (stats[pedido.estado] ?? 0) + 1;
  }
  return stats;
});

/// Provider para un pedido específico por ID
final pedidoPorIdProvider = Provider.family<PedidoModel?, String>((
  ref,
  pedidoId,
) {
  final pedidosState = ref.watch(pedidosProvider);
  return pedidosState.pedidosCache[pedidoId];
});

/// Provider que indica si hay pedidos cargándose
final isLoadingPedidosProvider = Provider<bool>((ref) {
  final pedidosState = ref.watch(pedidosProvider);
  return pedidosState.isLoading;
});

/// Provider que indica si hay alguna operación en proceso
final isProcessingPedidosProvider = Provider<bool>((ref) {
  final pedidosState = ref.watch(pedidosProvider);
  return pedidosState.isProcessing;
});

/// Provider para manejar la inicialización automática
final autoInitializePedidosProvider = Provider<void>((ref) {
  // Escuchar cambios en el auth state
  ref.listen(authStateProvider, (previous, next) {
    if (next.user != null && previous?.user?.uid != next.user?.uid) {
      // Usuario cambió, reinicializar pedidos
      ref.read(pedidosProvider.notifier).initializePedidos();
    } else if (next.user == null && previous?.user != null) {
      // Usuario se deslogueó, limpiar estado
      // El estado se limpiará automáticamente cuando se dispose el notifier
    }
  });
});
