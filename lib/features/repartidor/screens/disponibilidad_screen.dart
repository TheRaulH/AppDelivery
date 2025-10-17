// ignore_for_file: body_might_complete_normally_catch_error

import 'package:appdelivery/models/user_model.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/services/user_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';

class DisponibilidadScreen extends ConsumerStatefulWidget {
  const DisponibilidadScreen({super.key});

  @override
  ConsumerState<DisponibilidadScreen> createState() =>
      _DisponibilidadScreenState();
}

class _DisponibilidadScreenState extends ConsumerState<DisponibilidadScreen> {
  final Location _location = Location();
  LatLng? _currentLatLng;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    if (kIsWeb) {
      // 🌐 En web: solo pedimos ubicación inicial (sin permisos)
      final loc = await _location.getLocation().catchError((_) {});
      if (loc.latitude != null && loc.longitude != null) {
        final latLng = LatLng(loc.latitude!, loc.longitude!);
        setState(() => _currentLatLng = latLng);

        final user = ref.read(currentUserProvider);
        if (user != null) {
          await ref
              .read(userServiceProvider)
              .updateUserLocation(
                user.uid,
                GeoPoint(loc.latitude!, loc.longitude!),
              );
        }
      }
      return;
    }

    // 📱 En móvil: permisos + servicio
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled && !(await _location.requestService())) return;

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    // Ubicación inicial
    final loc = await _location.getLocation();
    if (loc.latitude != null && loc.longitude != null) {
      final latLng = LatLng(loc.latitude!, loc.longitude!);
      setState(() => _currentLatLng = latLng);

      final user = ref.read(currentUserProvider);
      if (user != null) {
        await ref
            .read(userServiceProvider)
            .updateUserLocation(
              user.uid,
              GeoPoint(loc.latitude!, loc.longitude!),
            );
      }
    }

    // 🔄 Escuchar cambios en tiempo real
    _location.onLocationChanged.listen((loc) async {
      if (loc.latitude != null && loc.longitude != null) {
        final latLng = LatLng(loc.latitude!, loc.longitude!);
        setState(() => _currentLatLng = latLng);

        final user = ref.read(currentUserProvider);
        if (user != null) {
          await ref
              .read(userServiceProvider)
              .updateUserLocation(
                user.uid,
                GeoPoint(loc.latitude!, loc.longitude!),
              );
        }
      }
    });
  }


  Future<void> _toggleDisponibilidad(UserModel user) async {
    if (_updating) return;
    setState(() => _updating = true);

    try {
      await usersRef.doc(user.uid).update({
        'disponible': !user.disponible,
        'ultimaActualizacionDisponibilidad': DateTime.now(),
      });
    } catch (e) {
      debugPrint("❌ Error actualizando disponibilidad: $e");
    }

    setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Disponibilidad del Repartidor")),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // Estado de conexión
          Text(
            user.disponible ? "🚚 Estás en línea" : "🔴 Estás desconectado",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: user.disponible ? Colors.green : Colors.red,
            ),
          ),

          const SizedBox(height: 20),

          // Botón grande
          ElevatedButton(
            onPressed: () => _toggleDisponibilidad(user),
            style: ElevatedButton.styleFrom(
              backgroundColor: user.disponible ? Colors.red : Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child:
                _updating
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                      user.disponible ? "Desconectarse" : "Conectarse",
                      style: const TextStyle(fontSize: 20, color: Colors.white),
                    ),
          ),

          const SizedBox(height: 30),

          // Mapa en tiempo real
          Expanded(
            child:
                _currentLatLng == null
                    ? const Center(child: CircularProgressIndicator())
                    : FlutterMap(
                      options: MapOptions(
                        initialCenter: _currentLatLng!,
                        initialZoom: 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.appdelivery',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _currentLatLng!,
                              width: 60,
                              height: 60,
                              child: const Icon(
                                Icons.location_on,
                                size: 40,
                                color: Colors.deepOrange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}
