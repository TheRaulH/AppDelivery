// lib/screens/cliente/ubicacion/ubicacion_screen.dart
// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:appdelivery/providers/auth_provider.dart';

class UbicacionScreen extends ConsumerStatefulWidget {
  const UbicacionScreen({super.key});

  @override
  ConsumerState<UbicacionScreen> createState() => _UbicacionScreenState();
}

class _UbicacionScreenState extends ConsumerState<UbicacionScreen> {
  final TextEditingController _direccionController = TextEditingController();
  final MapController _mapController = MapController();

  bool _isLoading = false;
  String? _errorMessage;
  LatLng? _selectedLatLng;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionActual();
  }

  @override
  void dispose() {
    _direccionController.dispose();
    super.dispose();
  }

  Future<void> _obtenerUbicacionActual() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Verificar permisos de ubicación
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'El servicio de ubicación está desactivado';
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Permisos de ubicación denegados';
            _isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage =
              'Permisos de ubicación permanentemente denegados. Active los permisos en configuración';
          _isLoading = false;
        });
        return;
      }

      // Obtener ubicación actual
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final currentLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _selectedLatLng = currentLatLng;
        _isLoading = false;
      });

      // Mover el mapa al centro
      _mapController.move(currentLatLng, 16);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al obtener la ubicación: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _guardarUbicacion() async {
    if (_selectedLatLng == null) {
      setState(() {
        _errorMessage = 'Selecciona una ubicación en el mapa';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authState = ref.read(authStateProvider);
      final user = authState.user;

      if (user == null) {
        setState(() {
          _errorMessage = 'Usuario no autenticado';
          _isLoading = false;
        });
        return;
      }

      final geoPoint = GeoPoint(
        _selectedLatLng!.latitude,
        _selectedLatLng!.longitude,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
            'ubicacion': geoPoint,
            'direccion':
                _direccionController.text.isNotEmpty
                    ? _direccionController.text
                    : 'Ubicación actual',
            'ultimaActualizacionUbicacion': FieldValue.serverTimestamp(),
          });

      ref
          .read(authStateProvider.notifier)
          .updateUserLocation(
            geoPoint,
            _direccionController.text.isNotEmpty
                ? _direccionController.text
                : 'Ubicación actual',
          );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ubicación guardada exitosamente')),
        );
        context.pop();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al guardar la ubicación: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar Ubicación'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Mapa interactivo
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLatLng ?? const LatLng(0, 0),
                    initialZoom: 15,
                    onTap: (tapPosition, point) {
                      setState(() {
                        _selectedLatLng = point;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.appdelivery',
                    ),
                    if (_selectedLatLng != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _selectedLatLng!,
                            width: 60,
                            height: 60,
                            child: GestureDetector(
                              onPanUpdate: (details) {
                                // mover marcador arrastrando
                                final center = _mapController.camera.center;
                                final zoom = _mapController.camera.zoom;
                                final newLatLng = _mapController.camera;
                                    center;
                                setState(() {
                                  _selectedLatLng =
                                      _mapController.camera.center;
                                });
                                                            },
                              child: const Icon(
                                Icons.location_on,
                                size: 50,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                // Botón para centrar en ubicación actual
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: "btn-location",
                    backgroundColor: Colors.white,
                    onPressed: _obtenerUbicacionActual,
                    child: const Icon(Icons.my_location, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),

          // Información debajo del mapa
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                                  mainAxisSize:
                    MainAxisSize.min,

                children: [
                  TextField(
                    controller: _direccionController,
                    decoration: const InputDecoration(
                      labelText: 'Dirección específica (opcional)',
                      hintText: 'Ej: Casa 123, Edificio XYZ, Referencia...',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_city),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),

                  if (_selectedLatLng != null)
                    Text(
                      'Lat: ${_selectedLatLng!.latitude.toStringAsFixed(6)}, '
                      'Lng: ${_selectedLatLng!.longitude.toStringAsFixed(6)}',
                      style: theme.textTheme.bodySmall,
                    ),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),

                  const SizedBox(height: 24), // Espacio en lugar de Spacer()

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardarUbicacion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child:
                          _isLoading
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              : const Text('Guardar Ubicación'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
