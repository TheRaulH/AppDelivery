// lib/widgets/navigation/repartidor_shell.dart
import 'package:appdelivery/features/repartidor/widgets/notificacion_pedido_banner.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/providers/notificaciones_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RepartidorShell extends ConsumerWidget {
  final Widget child;

  const RepartidorShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificacionesAsync = ref.watch(notificacionesRepartidorProvider);
    final userid = ref.watch(authStateProvider).user?.uid;

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final bool isWideScreen = constraints.maxWidth >= 768;
            if (isWideScreen) {
              return _DesktopLayout(child: child);
            } else {
              return _MobileLayout(child: child);
            }
          },
        ),

        // 🔹 Overlay de notificación
        notificacionesAsync.when(
          data: (notificaciones) {
            if (notificaciones.isEmpty) return const SizedBox();
            final notif = notificaciones.first; // mostramos la primera

            return Align(
              alignment: Alignment.topCenter,
              child: NotificacionPedidoBanner(
                pedidoId: notif['id'],
                data: notif,
                onAceptar: () async {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(userid)
                      .collection('notificaciones_pedidos')
                      .doc(notif['id'])
                      .update({'procesado': true, 'aceptado': true});
                },
                onRechazar: () async {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(userid)
                      .collection('notificaciones_pedidos')
                      .doc(notif['id'])
                      .update({'procesado': true, 'aceptado': false});
                },
              ),
            );
          },
          loading: () => const SizedBox(),
          error: (_, _) => const SizedBox(),
        ),
      ],
    );
  }
}

/// Layout para móviles con navegación inferior
class _MobileLayout extends StatelessWidget {
  final Widget child;

  const _MobileLayout({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const _RepartidorBottomNavBar(),
    );
  }
}

/// Layout para escritorio con navegación lateral
class _DesktopLayout extends StatelessWidget {
  final Widget child;

  const _DesktopLayout({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [const _RepartidorSideNavBar(), Expanded(child: child)],
      ),
    );
  }
}

/// BottomNavigationBar para móvil
class _RepartidorBottomNavBar extends StatelessWidget {
  const _RepartidorBottomNavBar();

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;

    return NavigationBar(
      selectedIndex: _getCurrentIndex(currentPath),
      onDestinationSelected: (int index) => _navigateToIndex(context, index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.monetization_on_outlined),
          selectedIcon: Icon(Icons.monetization_on),
          label: 'Ganancias',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history),
          label: 'Historial',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }
}

/// NavigationRail para escritorio/tablet
class _RepartidorSideNavBar extends StatelessWidget {
  const _RepartidorSideNavBar();

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;
    final theme = Theme.of(context);

    return NavigationRail(
      extended: true,
      backgroundColor: theme.colorScheme.surface,
      selectedIndex: _getCurrentIndex(currentPath),
      onDestinationSelected: (int index) => _navigateToIndex(context, index),
      labelType: NavigationRailLabelType.none,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Inicio'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.monetization_on_outlined),
          selectedIcon: Icon(Icons.monetization_on),
          label: Text('Ganancias'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history),
          label: Text('Historial'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text('Perfil'),
        ),
      ],
    );
  }
}

/// 🔹 Funciones auxiliares
int _getCurrentIndex(String currentPath) {
  if (currentPath.startsWith('/repartidor/home')) return 0;
  if (currentPath.startsWith('/repartidor/ganancias')) return 1;
  if (currentPath.startsWith('/repartidor/historial')) return 2;
  if (currentPath.startsWith('/repartidor/perfil')) return 3;
  return 0;
}

void _navigateToIndex(BuildContext context, int index) {
  switch (index) {
    case 0:
      context.go('/repartidor/home');
      break;
    case 1:
      context.go('/repartidor/ganancias');
      break;
    case 2:
      context.go('/repartidor/historial');
      break;
    case 3:
      context.go('/repartidor/perfil');
      break;
  }
}
