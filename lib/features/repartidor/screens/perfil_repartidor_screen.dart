import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/auth_provider.dart'; 

class PerfilRepartidorScreen extends ConsumerWidget {
  const PerfilRepartidorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil'), centerTitle: true),
      body:
          authState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : user == null
              ? const Center(
                child: Text(
                  'No se encontró información del repartidor',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Avatar
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.blue,
                      backgroundImage:
                          user.fotoUrl != null
                              ? NetworkImage(user.fotoUrl!)
                              : null,
                      child:
                          user.fotoUrl == null
                              ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.white,
                              )
                              : null,
                    ),
                    const SizedBox(height: 16),

                    // Nombre
                    Text(
                      user.nombre,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Calificación (dummy o futura integración)
                    const Text(
                      'Calificación: 4.8/5.0',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    // Email
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('Correo Electrónico'),
                      subtitle: Text(user.correo),
                    ),

                    // Teléfono
                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text('Número de Teléfono'),
                      subtitle: Text(user.telefono),
                    ),

                    // Dirección (si existe)
                    if (user.direccion != null)
                      ListTile(
                        leading: const Icon(Icons.home),
                        title: const Text('Dirección'),
                        subtitle: Text(user.direccion!),
                      ),

                    // Estado de disponibilidad
                    ListTile(
                      leading: Icon(
                        user.disponible ? Icons.check_circle : Icons.cancel,
                        color: user.disponible ? Colors.green : Colors.red,
                      ),
                      title: const Text('Disponibilidad'),
                      subtitle: Text(
                        user.disponible
                            ? 'En línea (recibiendo pedidos)'
                            : 'Desconectado',
                      ),
                    ),

                    // Pedidos activos
                    ListTile(
                      leading: const Icon(Icons.delivery_dining),
                      title: const Text('Pedidos en curso'),
                      subtitle: Text('${user.pedidosActivos}'),
                    ),

                    const SizedBox(height: 30),

                    // Botón cerrar sesión
                    ElevatedButton.icon(
                      onPressed: () async {
                        await ref.read(authStateProvider.notifier).logout();
                        if (context.mounted) {
                          Navigator.of(
                            context,
                          ).pushNamedAndRemoveUntil('/', (_) => false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                      ),
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: const Text(
                        'Cerrar Sesión',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
