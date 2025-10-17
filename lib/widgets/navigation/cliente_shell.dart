import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ClienteShell extends StatelessWidget {
  final Widget child;

  const ClienteShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: child, bottomNavigationBar: const _ClienteNavBar());
  }
}

class _ClienteNavBar extends StatelessWidget {
  const _ClienteNavBar();

  @override
  Widget build(BuildContext context) {
    final String currentPath = GoRouterState.of(context).matchedLocation;

    // Determinar índice actual basado en la ruta
    int getCurrentIndex() {
      if (currentPath.startsWith('/cliente/home')) return 0;
      if (currentPath.startsWith('/cliente/buscar')) return 1;
      if (currentPath.startsWith('/cliente/carrito')) return 2;
      if (currentPath.startsWith('/cliente/perfil')) return 3;
      return 0; // Default
    }

    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: Colors.deepOrange.shade100,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      child: NavigationBar(
        backgroundColor: Colors.white,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.1),
        selectedIndex: getCurrentIndex(),
        onDestinationSelected: (int index) {
          switch (index) {
            case 0:
              context.go('/cliente/home');
              break;
            case 1:
              context.go('/cliente/buscar');
              break;
            case 2:
              context.go('/cliente/carrito');
              break;
            case 3:
              context.go('/cliente/perfil');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Buscar',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Carrito',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
