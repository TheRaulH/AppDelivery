import 'package:appdelivery/models/negocio_model.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NegocioService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 📌 Crear negocio
  Future<void> crearNegocio(NegocioModel negocio) async {
    final docRef = _db.collection('negocios').doc(); // genera ID automático
    await docRef.set(negocio.copyWith(id: docRef.id).toMap());
  }

  // 📌 Obtener negocio por ID
  Future<NegocioModel?> getNegocioById(String id) async {
    final doc = await _db.collection('negocios').doc(id).get();
    if (!doc.exists) return null;
    return NegocioModel.fromMap(doc.data()!, doc.id);
  }

  // 📌 Obtener todos los negocios (para clientes/admin)
  Stream<List<NegocioModel>> getNegocios() {
    return _db
        .collection('negocios')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => NegocioModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  // 📌 Obtener negocios por categoría
  Stream<List<NegocioModel>> getNegociosPorCategoria(String categoria) {
    return _db
        .collection('negocios')
        .where('categoria', isEqualTo: categoria)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => NegocioModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  // 📌 Actualizar negocio
  Future<void> actualizarNegocio(NegocioModel negocio) async {
    await _db.collection('negocios').doc(negocio.id).update(negocio.toMap());
  }

  // 📌 Eliminar negocio
  Future<void> eliminarNegocio(String id) async {
    await _db.collection('negocios').doc(id).delete();
  }

  // 📌 Obtener productos de un negocio
  Stream<List<ProductoModel>> getProductosDeNegocio(String negocioId) {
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

  // Buscar negocio por ownerUid
  Future<NegocioModel?> getNegocioPorOwnerUid(String ownerUid) async {
    final query =
        await _db
            .collection('negocios')
            .where('ownerUid', isEqualTo: ownerUid)
            .limit(1)
            .get();

    if (query.docs.isNotEmpty) {
      return NegocioModel.fromMap(query.docs.first.data(), query.docs.first.id);
    }
    return null;
  }

  Future<void> actualizarProducto(ProductoModel producto) async {
    await _db.collection('productos').doc(producto.id).update(producto.toMap());
  }

  Future<void> crearProducto(ProductoModel nuevoProducto) async {
    final docRef = _db.collection('productos').doc(); // genera ID automático
    await docRef.set(nuevoProducto.copyWith(id: docRef.id).toMap());
  }

  Future<void> eliminarProducto(String id) async {
    await _db.collection('productos').doc(id).delete();
  }
}
