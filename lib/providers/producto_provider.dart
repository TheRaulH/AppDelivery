import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/services/producto_service.dart';

// Estado del producto
class ProductoState {
  final bool isLoading;
  final List<ProductoModel> productos;
  final ProductoModel? productoSeleccionado;
  final String? error;

  ProductoState({
    this.isLoading = false,
    this.productos = const [],
    this.productoSeleccionado,
    this.error,
  });

  ProductoState copyWith({
    bool? isLoading,
    List<ProductoModel>? productos,
    ProductoModel? productoSeleccionado,
    String? error,
  }) {
    return ProductoState(
      isLoading: isLoading ?? this.isLoading,
      productos: productos ?? this.productos,
      productoSeleccionado: productoSeleccionado ?? this.productoSeleccionado,
      error: error ?? this.error,
    );
  }
}

// Notifier para productos
class ProductoNotifier extends StateNotifier<ProductoState> {
  final ProductoService _productoService;

  ProductoNotifier(this._productoService) : super(ProductoState());

  // 📌 Crear producto
  Future<void> crearProducto(ProductoModel producto) async {
    try { 
      state = state.copyWith(isLoading: true, error: null);
      await _productoService.crearProducto(producto);
      state = state.copyWith(isLoading: false);
    } catch (e) { 
      state = state.copyWith(
        isLoading: false,
        error: 'Error al crear producto: $e',
      );
    }
  }

  // 📌 Obtener producto por ID
  Future<void> obtenerProductoPorId(String id) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final producto = await _productoService.getProductoById(id);
      state = state.copyWith(isLoading: false, productoSeleccionado: producto);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al obtener producto: $e',
      );
    }
  }

  // 📌 Obtener productos por negocio
  Future<void> obtenerProductosPorNegocio(String negocioId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final productos = _productoService.getProductosPorNegocio(
        negocioId,
      );
      productos.listen((productosList) {
        state = state.copyWith(isLoading: false, productos: productosList);
      }).onError((error) {
        state = state.copyWith(
          isLoading: false,
          error: 'Error al obtener productos: $error',
        );
      });
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al obtener productos: $e',
      );
    }
  }   

  // 📌 Actualizar producto
  Future<void> actualizarProducto(ProductoModel producto) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _productoService.actualizarProducto(producto);

      // Actualizar en la lista local si existe
      final index = state.productos.indexWhere((p) => p.id == producto.id);
      if (index != -1) {
        final nuevosProductos = List<ProductoModel>.from(state.productos);
        nuevosProductos[index] = producto;
        state = state.copyWith(
          isLoading: false,
          productos: nuevosProductos,
          productoSeleccionado: producto,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al actualizar producto: $e',
      );
    }
  }

  // 📌 Cambiar disponibilidad
  Future<void> cambiarDisponibilidad(String id, bool disponible) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _productoService.cambiarDisponibilidad(id, disponible);

      // Actualizar en la lista local
      final index = state.productos.indexWhere((p) => p.id == id);
      if (index != -1) {
        final nuevosProductos = List<ProductoModel>.from(state.productos);
        nuevosProductos[index] = nuevosProductos[index].copyWith(
          disponible: disponible,
        );
        state = state.copyWith(isLoading: false, productos: nuevosProductos);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al cambiar disponibilidad: $e',
      );
    }
  }

  // 📌 Eliminar producto
  Future<void> eliminarProducto(String id) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _productoService.eliminarProducto(id);

      // Remover de la lista local
      final nuevosProductos = state.productos.where((p) => p.id != id).toList();
      state = state.copyWith(
        isLoading: false,
        productos: nuevosProductos,
        productoSeleccionado:
            state.productoSeleccionado?.id == id
                ? null
                : state.productoSeleccionado,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al eliminar producto: $e',
      );
    }
  }

  // 📌 Limpiar error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // 📌 Limpiar producto seleccionado
  void clearProductoSeleccionado() {
    state = state.copyWith(productoSeleccionado: null);
  }
}

// Providers
final productoServiceProvider = Provider<ProductoService>((ref) {
  return ProductoService();
});

final productoNotifierProvider =
    StateNotifierProvider<ProductoNotifier, ProductoState>((ref) {
      final productoService = ref.watch(productoServiceProvider);
      return ProductoNotifier(productoService);
    });

// Stream providers para diferentes vistas
final productosDisponiblesProvider = StreamProvider<List<ProductoModel>>((ref) {
  final productoService = ref.watch(productoServiceProvider);
  return productoService.getProductosDisponibles();
});

final productosPorNegocioProvider =
    StreamProvider.family<List<ProductoModel>, String>((ref, negocioId) {
      final productoService = ref.watch(productoServiceProvider);
      return productoService.getProductosPorNegocio(negocioId);
    });

final productosBusquedaProvider =
    StreamProvider.family<List<ProductoModel>, String>((ref, query) {
      final productoService = ref.watch(productoServiceProvider);
      return productoService.buscarProductos(query);
    });

final productoByIdProvider = FutureProvider.family<ProductoModel?, String>((
  ref,
  productoId,
) async {
   final productoService = ref.watch(productoServiceProvider);
   return await productoService.getProductoById(productoId);
});
