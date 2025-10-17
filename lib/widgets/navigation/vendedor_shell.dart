//lib/widgets/navigation/vendedor_shell.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VendedorShell extends StatelessWidget {
  final Widget child;

  const VendedorShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determinar si usar navegación móvil o de escritorio
        final bool isWideScreen = constraints.maxWidth >= 768;

        if (isWideScreen) {
          // Navegación lateral para pantallas grandes (web/tablet)
          return _DesktopLayout(child: child);
        } else {
          // Navegación inferior para móviles
          return _MobileLayout(child: child);
        }
      },
    );
  }
}

// Layout para móviles con navegación inferior
class _MobileLayout extends StatelessWidget {
  final Widget child;

  const _MobileLayout({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const _VendedorBottomNavBar(),
    );
  }
}

// Layout para escritorio con navegación lateral
class _DesktopLayout extends StatelessWidget {
  final Widget child;

  const _DesktopLayout({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [const _VendedorSideNavBar(), Expanded(child: child)],
      ),
    );
  }
}

// Navegación inferior para móviles
class _VendedorBottomNavBar extends StatelessWidget {
  const _VendedorBottomNavBar();

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;

    return NavigationBar(
      selectedIndex: _getCurrentIndex(currentPath),
      onDestinationSelected: (int index) => _navigateToIndex(context, index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.store_outlined),
          selectedIcon: Icon(Icons.store),
          label: 'Mi Negocio',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: 'Productos',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Pedidos',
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

// Navegación lateral para escritorio
class _VendedorSideNavBar extends StatelessWidget {
  const _VendedorSideNavBar();

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;
    final theme = Theme.of(context);

    return NavigationRail(
      extended: true,
      backgroundColor: theme.colorScheme.surface,
      selectedIndex: _getCurrentIndex(currentPath),
      onDestinationSelected: (int index) => _navigateToIndex(context, index),
      labelType: NavigationRailLabelType.none, // Ya que extended está en true
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.store_outlined),
          selectedIcon: Icon(Icons.store),
          label: Text('Mi Negocio'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: Text('Productos'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: Text('Pedidos'),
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

// Funciones auxiliares compartidas
int _getCurrentIndex(String currentPath) {
  if (currentPath.startsWith('/vendedor/home')) return 0;
  if (currentPath.startsWith('/vendedor/mi-negocio')) return 1;
  if (currentPath.startsWith('/vendedor/productos')) return 2;
  if (currentPath.startsWith('/vendedor/pedidos')) return 3;
  if (currentPath.startsWith('/vendedor/perfil')) return 4;
  return 0; // Default al dashboard
}

void _navigateToIndex(BuildContext context, int index) {
  switch (index) {
    case 0:
      context.go('/vendedor/home');
      break;
    case 1:
      context.go('/vendedor/mi-negocio');
      break;
    case 2:
      context.go('/vendedor/productos');
      break;
    case 3:
      context.go('/vendedor/pedidos');
      break;
    case 4:
      context.go('/vendedor/perfil');
      break;
  }
}
