import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto_model.dart';

class ProductoService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 📌 Crear producto
  Future<void> crearProducto(ProductoModel producto) async {
    final docRef = _db.collection('productos').doc(); // genera un ID único
    final nuevoProducto = producto.copyWith(id: docRef.id);
    await docRef.set(nuevoProducto.toMap());
  }

  // 📌 Obtener producto por ID
  Future<ProductoModel?> getProductoById(String id) async {
    final doc = await _db.collection('productos').doc(id).get();
    if (!doc.exists) return null;
    return ProductoModel.fromMap(doc.data()!, doc.id);
  }

  // 📌 Productos disponibles (para clientes)
  Stream<List<ProductoModel>> getProductosDisponibles() {
    return _db
        .collection('productos')
        .where('disponible', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => ProductoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  // 📌 Productos por negocio
  Stream<List<ProductoModel>> getProductosPorNegocio(String negocioId) {
    return _db
        .collection('productos')
        .where('negocioId', isEqualTo: negocioId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => ProductoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  // 📌 Buscar productos por nombre o etiquetas
  Stream<List<ProductoModel>> buscarProductos(String query) {
    return _db
        .collection('productos')
        .where('etiquetas', arrayContains: query.toLowerCase())
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => ProductoModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  // 📌 Actualizar producto
  Future<void> actualizarProducto(ProductoModel producto) async {
    await _db.collection('productos').doc(producto.id).update(producto.toMap());
  }

  // 📌 Cambiar disponibilidad de producto
  Future<void> cambiarDisponibilidad(String id, bool disponible) async {
    await _db.collection('productos').doc(id).update({
      'disponible': disponible,
    });
  }

  // 📌 Eliminar producto
  Future<void> eliminarProducto(String id) async {
    await _db.collection('productos').doc(id).delete();
  }
}
