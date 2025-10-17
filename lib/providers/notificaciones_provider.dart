// lib/providers/notificaciones_provider.dart
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final notificacionesRepartidorProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) async* {
      final userId = ref.watch(authStateProvider).user?.uid;
      if (userId == null) {
        yield [];
        return;
      }

      final snapshots =
          FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .collection('notificaciones_pedidos')
              .where('procesado', isEqualTo: false)
              .snapshots();

      await for (final snap in snapshots) {
        yield snap.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
      }
    });
