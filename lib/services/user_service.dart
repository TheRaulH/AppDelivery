import 'package:appdelivery/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 

final usersRef = FirebaseFirestore.instance.collection('users');

class UserService {
  Future<void> createUserProfile({
    required String uid,
    required String nombre,
    required String correo,
    required String telefono,
  }) async {
    final user = UserModel(
      uid: uid,
      nombre: nombre,
      correo: correo,
      telefono: telefono,
      rol: UserRole.cliente, // ← Todos inician como cliente
      creado: DateTime.now(),
    );

    await usersRef.doc(uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, uid);
  }

  Future<void> updateUserRole(String uid, UserRole nuevoRol) async {
    await usersRef.doc(uid).update({'rol': nuevoRol.name});
  }

  Stream<UserModel> streamUserProfile(String uid) {
    return usersRef.doc(uid).snapshots().map((doc) {
      return UserModel.fromMap(doc.data()!, doc.id);
    });
  }

  //update location
  Future<void> updateUserLocation(String uid, GeoPoint geoPoint) async {
    await usersRef.doc(uid).update({
      'ubicacion': geoPoint,
      'ultimaActualizacionUbicacion': DateTime.now(),
    });
  }

  /// Agregar producto a favoritos
  Future<void> addProductoFavorito(String uid, String productoId) async {
    await usersRef.doc(uid).update({
      'favoritosProductos': FieldValue.arrayUnion([productoId]),
    });
  }

  /// Quitar producto de favoritos
  Future<void> removeProductoFavorito(String uid, String productoId) async {
    await usersRef.doc(uid).update({
      'favoritosProductos': FieldValue.arrayRemove([productoId]),
    });
  }

  /// Toggle favorito (si está, lo quita; si no, lo agrega)
  Future<void> toggleProductoFavorito(String uid, String productoId) async {
    final user = await getUserProfile(uid);
    if (user == null) return;

    if (user.favoritosProductos.contains(productoId)) {
      await removeProductoFavorito(uid, productoId);
    } else {
      await addProductoFavorito(uid, productoId);
    }
  }

  /// Verifica si un producto está en favoritos
  Future<bool> isProductoFavorito(String uid, String productoId) async {
    final user = await getUserProfile(uid);
    if (user == null) return false;
    return user.favoritosProductos.contains(productoId);
  }
}
