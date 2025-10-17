import 'package:appdelivery/models/carrito_model.dart';
import 'package:appdelivery/models/pedido_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 

// Provider para el estado del carrito
final carritoProvider = StateNotifierProvider<CarritoNotifier, CarritoModel>((
  ref,
) {
  return CarritoNotifier();
});

class CarritoNotifier extends StateNotifier<CarritoModel> {
  CarritoNotifier() : super(CarritoModel());

  // Agregar producto al carrito
  void agregarProducto(CarritoItem nuevoItem) {
    final index = state.items.indexWhere(
      (item) => item.productoId == nuevoItem.productoId,
    );

    if (index != -1) {
      // Si el producto ya existe, incrementar la cantidad
      final items = List<CarritoItem>.from(state.items);
      items[index] = items[index].copyWith(
        cantidad: items[index].cantidad + nuevoItem.cantidad,
      );
      state = state.copyWith(items: items);
    } else {
      // Si es un producto nuevo, agregarlo
      state = state.copyWith(items: [...state.items, nuevoItem]);
    }
  }

  // Incrementar cantidad de un producto
  void incrementarCantidad(String productoId) {
    final index = state.items.indexWhere(
      (item) => item.productoId == productoId,
    );
    if (index != -1) {
      final items = List<CarritoItem>.from(state.items);
      items[index] = items[index].copyWith(cantidad: items[index].cantidad + 1);
      state = state.copyWith(items: items);
    }
  }

  // Decrementar cantidad de un producto
  void decrementarCantidad(String productoId) {
    final index = state.items.indexWhere(
      (item) => item.productoId == productoId,
    );
    if (index != -1) {
      final items = List<CarritoItem>.from(state.items);
      if (items[index].cantidad > 1) {
        items[index] = items[index].copyWith(
          cantidad: items[index].cantidad - 1,
        );
        state = state.copyWith(items: items);
      } else {
        // Si la cantidad es 1, remover el producto
        removerProducto(productoId);
      }
    }
  }

  // Remover producto del carrito
  void removerProducto(String productoId) {
    final items =
        state.items.where((item) => item.productoId != productoId).toList();
    state = state.copyWith(items: items);
  }

  // Actualizar cantidad específica de un producto
  void actualizarCantidad(String productoId, int nuevaCantidad) {
    if (nuevaCantidad <= 0) {
      removerProducto(productoId);
      return;
    }

    final index = state.items.indexWhere(
      (item) => item.productoId == productoId,
    );
    if (index != -1) {
      final items = List<CarritoItem>.from(state.items);
      items[index] = items[index].copyWith(cantidad: nuevaCantidad);
      state = state.copyWith(items: items);
    }
  }

  // Limpiar todo el carrito
  void limpiarCarrito() {
    state = CarritoModel();
  }

  // Verificar si un producto está en el carrito
  bool contieneProducto(String productoId) {
    return state.items.any((item) => item.productoId == productoId);
  }

  // Obtener la cantidad de un producto específico
  int cantidadDeProducto(String productoId) {
    final item = state.items.firstWhere(
      (item) => item.productoId == productoId,
      orElse:
          () => CarritoItem(
            productoId: '',
            nombre: '',
            precio: 0,
            cantidad: 0,
            negocioId: '',
          ),
    );
    return item.cantidad;
  }

  // Convertir carrito a items de pedido
  List<PedidoItem> toPedidoItems() {
    return state.items
        .map(
          (carritoItem) => PedidoItem(
            productoId: carritoItem.productoId,
            nombre: carritoItem.nombre,
            precio: carritoItem.precio,
            cantidad: carritoItem.cantidad,
          ),
        )
        .toList();
  }

  // Calcular subtotal del carrito
  double get subtotal => state.subtotal;

  // Obtener número total de items
  int get totalItems => state.totalItems;

  // Verificar si el carrito está vacío
  bool get isEmpty => state.isEmpty;

  // Verificar si hay productos de múltiples negocios
  bool get tieneMultiplesNegocios => state.tieneMultiplesNegocios;
}
