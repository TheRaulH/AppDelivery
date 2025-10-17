// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

import 'package:flutter/material.dart'; 
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:appdelivery/models/negocio_model.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/providers/auth_provider.dart'; // Asume que tienes este provider

class MiNegocioVendedor extends ConsumerWidget {
  const MiNegocioVendedor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    ref.watch(negocioNotifierProvider);
    final negociosStream = ref.watch(todosNegociosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Negocio'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 2,
      ),
      body: () {
        // Estado de carga de auth
        if (authState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error de auth
        if (authState.error != null) {
          return Center(
            child: Text('Error de autenticación: ${authState.error}'),
          );
        }

        // Usuario no autenticado
        if (!authState.isAuthenticated) {
          return const Center(
            child: Text('Debes iniciar sesión para gestionar tu negocio'),
          );
        }

        // Usuario autenticado
        final user = authState.user!;

        return negociosStream.when(
          data: (negocios) {
            // Buscar si el usuario actual tiene un negocio
            final miNegocio =
                negocios
                    .where((negocio) => negocio.ownerUid == user.uid)
                    .firstOrNull;

            if (miNegocio == null) {
              // El usuario no tiene negocio, mostrar opción para crear
              return _buildCreateBusinessView(
                context,
                ref,
                user.uid,
                user.telefono, // 🔹 uso de tu UserModel (no phoneNumber de FirebaseUser)
              );
            } else {
              // El usuario tiene negocio, mostrar/editar
              return _buildBusinessView(context, ref, miNegocio, user.telefono);
            }
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(todosNegociosProvider),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
        );
      }(),
    );
  }


  Widget _buildCreateBusinessView(
    BuildContext context,
    WidgetRef ref,
    String userUid,
    String? userPhone,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              '¡Crea tu negocio!',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Comienza a vender tus productos creando tu negocio en nuestra plataforma.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(negocioNotifierProvider.notifier).toggleEditing();
                  _initializeNewBusiness(ref, userUid, userPhone);
                },
                icon: const Icon(Icons.add_business),
                label: const Text('Crear Mi Negocio'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessView(
    BuildContext context,
    WidgetRef ref,
    NegocioModel negocio,
    String? userPhone,
  ) {
    final negocioState = ref.watch(negocioNotifierProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (!negocioState.isEditing) ...[
              _buildBusinessCard(context, negocio),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(negocioNotifierProvider.notifier)
                        .cargarEnFormulario(negocio);
                    ref.read(negocioNotifierProvider.notifier).toggleEditing();
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar Negocio'),
                ),
              ),
            ] else ...[
              _buildBusinessForm(context, ref, userPhone),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessCard(BuildContext context, NegocioModel negocio) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDesktop) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildBusinessInfo(negocio)),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: _buildMapView(negocio.ubicacion, isReadOnly: true),
                  ),
                ],
              ),
            ] else ...[
              _buildBusinessInfo(negocio),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _buildMapView(negocio.ubicacion, isReadOnly: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfo(NegocioModel negocio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          negocio.nombreNegocio,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(negocio.descripcion, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 16),
        _buildInfoRow(Icons.location_on, negocio.direccion),
        if (negocio.telefono != null)
          _buildInfoRow(Icons.phone, negocio.telefono!),
        _buildInfoRow(Icons.category, negocio.categoria),
        if (negocio.horarios != null) ...[
          const SizedBox(height: 16),
          const Text(
            'Horarios:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...negocio.horarios!.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('${entry.key}: ${entry.value}'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildBusinessForm(
    BuildContext context,
    WidgetRef ref,
    String? userPhone,
  ) {
    final negocioState = ref.watch(negocioNotifierProvider);
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: negocioState.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    negocioState.negocioSeleccionado == null
                        ? 'Crear Negocio'
                        : 'Editar Negocio',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ref
                          .read(negocioNotifierProvider.notifier)
                          .toggleEditing();
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (isDesktop) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildFormFields(ref, userPhone)),
                    const SizedBox(width: 16),
                    Expanded(flex: 3, child: _buildMapSection(ref)),
                  ],
                ),
              ] else ...[
                _buildFormFields(ref, userPhone),
                const SizedBox(height: 16),
                _buildMapSection(ref),
              ],

              const SizedBox(height: 24),
              _buildFormButtons(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields(WidgetRef ref, String? userPhone) {
    final negocioState = ref.watch(negocioNotifierProvider);

    return Column(
      children: [
        TextFormField(
          controller: negocioState.nombreController,
          decoration: const InputDecoration(
            labelText: 'Nombre del Negocio',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.store),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'El nombre es obligatorio';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: negocioState.descripcionController,
          decoration: const InputDecoration(
            labelText: 'Descripción',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La descripción es obligatoria';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        TextFormField(
          controller: negocioState.direccionController,
          decoration: const InputDecoration(
            labelText: 'Dirección',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_on),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La dirección es obligatoria';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: negocioState.telefonoController,
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
            ),
            if (userPhone != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  negocioState.telefonoController.text = userPhone;
                },
                icon: const Icon(Icons.content_copy),
                tooltip: 'Copiar mi número',
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        _buildScheduleSection(ref),
      ],
    );
  }

  Widget _buildScheduleSection(WidgetRef ref) {
    final negocioState = ref.watch(negocioNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Horarios de Atención',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...negocioState.horarios.entries.map(
          (entry) => Card(
            child: ListTile(
              title: Text(entry.key),
              trailing: Switch(
                value: entry.value["activo"] ?? false,
                onChanged: (value) {
                  ref
                      .read(negocioNotifierProvider.notifier)
                      .toggleDia(entry.key, value);
                },
              ),
              subtitle:
                  entry.value["activo"] == true
                      ? Text(
                        '${entry.value["abre"]} - ${entry.value["cierra"]}',
                      )
                      : const Text('Cerrado'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapSection(WidgetRef ref) {
    final negocioState = ref.watch(negocioNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ubicación en el Mapa',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildMapView(negocioState.ubicacion),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Toca en el mapa para seleccionar la ubicación',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildMapView(dynamic ubicacion, {bool isReadOnly = false}) {
    LatLng center;

    if (ubicacion is LatLng) {
      center = ubicacion;
    } else if (ubicacion != null &&
        ubicacion.latitude != null &&
        ubicacion.longitude != null) {
      center = LatLng(ubicacion.latitude, ubicacion.longitude);
    } else {
      // Ubicación por defecto (puedes cambiarla por la de tu ciudad)
      center = const LatLng(-12.0464, -77.0428); // Lima, Perú
    }

    return Consumer(
      builder: (context, ref, child) {
        return FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 15.0,
            onTap:
                isReadOnly
                    ? null
                    : (tapPosition, point) {
                      ref
                          .read(negocioNotifierProvider.notifier)
                          .setUbicacion(point);
                    },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: center,
                  width: 40,
                  height: 40,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildFormButtons(BuildContext context, WidgetRef ref) {
    final negocioState = ref.watch(negocioNotifierProvider);
    final authState = ref.watch(authStateProvider);

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              ref.read(negocioNotifierProvider.notifier).toggleEditing();
            },
            child: const Text('Cancelar'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed:
                negocioState.isLoading
                    ? null
                    : () async {
                      if (authState.isLoading) {
                        return; // Evita ejecutar mientras carga
                      }

                      if (!authState.isAuthenticated) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Debes iniciar sesión para guardar un negocio',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final user = authState.user!;
                      await ref
                          .read(negocioNotifierProvider.notifier)
                          .guardarNegocio(ownerUid: user.uid);

                      if (negocioState.error == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Negocio guardado exitosamente'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(negocioState.error!),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
            child:
                negocioState.isLoading
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : Text(
                      negocioState.negocioSeleccionado == null
                          ? 'Crear'
                          : 'Guardar',
                    ),
          ),
        ),
      ],
    );
  }


  void _initializeNewBusiness(
    WidgetRef ref,
    String userUid,
    String? userPhone,
  ) {
    // Inicializar campos para un nuevo negocio
    final notifier = ref.read(negocioNotifierProvider.notifier);

    // Limpiar controllers
    notifier.state.nombreController.clear();
    notifier.state.descripcionController.clear();
    notifier.state.direccionController.clear();
    notifier.state.telefonoController.text = userPhone ?? '';

    // Establecer ubicación por defecto
    notifier.setUbicacion(const LatLng(-12.0464, -77.0428));
  }
}
