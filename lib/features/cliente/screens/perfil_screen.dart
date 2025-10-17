// lib/features/cliente/screens/perfil_screen.dart
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; 

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    // Mostrar loading mientras se carga la información
    if (authState.isLoading || user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Navegar a configuración
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // Header del perfil
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  user.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  user.correo,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                if (user.telefono.isNotEmpty)
                  Text(
                    'Teléfono: ${user.telefono}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
          const Divider(),

          // Opciones del perfil
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial de pedidos'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              context.go('/cliente/historial');
            },
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Ubicación'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              //widget de seleccion de ubicacion
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Seleccionar ubicación'),
                    content: const Text('Aquí va el widget de selección de ubicación'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          // Implementar la lógica para guardar la ubicación seleccionada
                          Navigator.pop(context);
                        },
                        child: const Text('Guardar'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Métodos de pago'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Implementar métodos de pago
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notificaciones'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Implementar notificaciones
            },
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Ayuda y soporte'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Implementar ayuda
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              _showLogoutDialog(context, ref);
            },
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cerrar sesión'),
            content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                child: const Text('Cerrar sesión'),
              ),
            ],
          ),
    );
  }
}
