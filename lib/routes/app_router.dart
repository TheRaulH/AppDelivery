//lib/routes/app_router.dart
// ignore_for_file: avoid_print

import 'dart:async';

import 'package:appdelivery/features/auth/screens/onboarding_screen.dart';
import 'package:appdelivery/features/cliente/screens/buscar_screen.dart';
import 'package:appdelivery/features/cliente/screens/carrito_screen.dart';
import 'package:appdelivery/features/cliente/screens/confirmar_pedido_screen.dart';
import 'package:appdelivery/features/cliente/screens/favoritos_screen.dart';
 import 'package:appdelivery/features/cliente/screens/historial_pedidos_screen.dart';
import 'package:appdelivery/features/cliente/screens/negocio_detalle_screen.dart';
import 'package:appdelivery/features/cliente/screens/perfil_screen.dart';
import 'package:appdelivery/features/cliente/screens/promociones.dart';
import 'package:appdelivery/features/cliente/screens/seguimiento_pedido_screen.dart';
import 'package:appdelivery/features/repartidor/screens/disponibilidad_screen.dart';
import 'package:appdelivery/features/repartidor/screens/ganancias_screen.dart';
import 'package:appdelivery/features/repartidor/screens/historial_screen.dart';
import 'package:appdelivery/features/repartidor/screens/pedido_activo_screen.dart';
import 'package:appdelivery/features/repartidor/screens/perfil_repartidor_screen.dart';
import 'package:appdelivery/features/vendedor/screens/dashboard_vendedor.dart';
import 'package:appdelivery/features/vendedor/screens/mi_negocio_vendedor.dart';
import 'package:appdelivery/features/vendedor/screens/perfil_vendedor.dart';
import 'package:appdelivery/features/cliente/screens/ubicacion_screen.dart';
import 'package:appdelivery/models/user_model.dart';
import 'package:appdelivery/providers/onboarding_provider.dart';
import 'package:appdelivery/widgets/navigation/cliente_shell.dart';
import 'package:appdelivery/widgets/navigation/repartidor_shell.dart';
import 'package:appdelivery/widgets/navigation/vendedor_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:appdelivery/features/auth/screens/login_screen.dart';
import 'package:appdelivery/features/auth/screens/register_screen.dart';

import 'package:appdelivery/features/admin/screens/dashboard_admin.dart';
import 'package:appdelivery/features/admin/screens/lista_usuarios.dart';
import 'package:appdelivery/features/admin/screens/crear_usuario.dart';
import 'package:appdelivery/features/admin/screens/pedidos_admin.dart';
import 'package:appdelivery/features/cliente/screens/home_cliente.dart'; 
 
import 'package:appdelivery/features/vendedor/screens/pedidos_vendedor.dart';
import 'package:appdelivery/features/vendedor/screens/productos_vendedor.dart';

import 'package:appdelivery/features/pedido/screens/detalle_pedido.dart';
import 'package:appdelivery/providers/auth_provider.dart';

// Pantallas de carga
import 'package:appdelivery/features/auth/screens/loading_screen.dart';

/// Un `ChangeNotifier` que escucha un stream y notifica a sus oyentes cuando el stream emite un evento.
/// Esto es útil para integrar streams con `GoRouter`'s `refreshListenable`.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners(); // Notifica el estado inicial
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/loading',
    // FIX 1: Usar isInitialized para el refresh
    refreshListenable: GoRouterRefreshStream(
      
      // Opción 2: Si necesitas reaccionar a cambios en el estado completo
      ref.watch(authStateProvider.notifier).stream,
    ),
    routes: [
      // Loading Route
      GoRoute(
        path: '/loading',
        name: 'loading',
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding', // FIX 2: Añadir name faltante
        builder: (_, _) => const OnboardingScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // CLIENTE - Shell Route con NavBar
      ShellRoute(
        builder: (context, state, child) => ClienteShell(child: child),
        routes: [
          GoRoute(
            path: '/cliente/home',
            name: 'cliente-home',
            builder: (context, state) => const HomeCliente(),
          ),
          GoRoute(
            path: '/cliente/buscar',
            name: 'cliente-buscar',
            builder: (context, state) => const BuscarScreen(),
          ),
          // Ruta para ver los detalles del negocio
          GoRoute(
            path: '/cliente/negocio/:id',
            name: 'cliente-negocio',
            builder:
                (context, state) => NegocioDetalleScreen(
                  negocioId: state.pathParameters['id']!,
                ),
          ),
          // Ruta para el carrito de compras
          GoRoute(
            path: '/cliente/carrito',
            name: 'cliente-carrito',
            builder: (context, state) => const CarritoScreen(),
          ),
          // La pantalla de ConfirmacionPedido
          GoRoute(
            path: '/cliente/confirmar-pedido',
            name: 'cliente-confirmar-pedido',
            builder: (context, state) => const ConfirmacionPedidoScreen(),
          ),
          GoRoute(
            path: '/cliente/seguimiento/:id',
            name: 'cliente-seguimiento',
            builder:
                (context, state) => SeguimientoPedidoScreen(
                  pedidoId: state.pathParameters['id']!, // 🚨 obligatorio
                ),
          ),
          GoRoute(
            path: '/cliente/favoritos',
            name: 'cliente-favoritos',
            builder: (context, state) => const FavoritosScreen(),
          ),
          GoRoute(
            path: '/cliente/promociones',
            name: 'cliente-promociones',
            builder: (context, state) => const PromocionesScreen(),
          ),
          GoRoute(
            path: '/cliente/historial-pedidos',
            name: 'cliente-historial-pedidos',
            builder: (context, state) => const HistorialPedidosScreen(),
          ),
          GoRoute(
            path: '/cliente/perfil',
            name: 'cliente-perfil',
            builder: (context, state) => const PerfilScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/cliente/ubicacion',
        name: 'cliente-ubicacion',
        builder: (context, state) => const UbicacionScreen(),
      ),


      ShellRoute(
        builder: (context, state, child) => RepartidorShell(child: child),
        routes: [
          GoRoute(
            path: '/repartidor/home',
            name: 'repartidor-home',
            builder: (context, state) => const DisponibilidadScreen(),
          ),
          GoRoute(
            path: '/repartidor/ganancias',
            name: 'repartidor-ganancias',
            builder: (context, state) => const GananciasScreen(),
          ),
          GoRoute(
            path: '/repartidor/historial',
            name: 'repartidor-historial',
            builder: (context, state) => const HistorialScreen(),
          ),
          GoRoute(
            path: '/repartidor/perfil',
            name: 'repartidor-perfil',
            builder: (context, state) => const PerfilRepartidorScreen(),
          ),
        ],
      ),

       
      GoRoute(
        path: '/repartidor/pedido-activo/:id',
        name: 'repartidor-pedido-activo',
        builder:
            (context, state) =>
                PedidoActivoScreen(pedidoId: state.pathParameters['id']!),
      ),

      // VENDEDOR - Shell Route con NavBar
      ShellRoute(
        builder: (context, state, child) => VendedorShell(child: child),
        routes: [
          GoRoute(
            path: '/vendedor/home',
            name: 'vendedor-home',
            builder: (context, state) => const DashboardVendedor(),
          ),
          GoRoute(
            path: '/vendedor/mi-negocio',
            name: 'vendedor-mi-negocio',
            builder: (context, state) => const MiNegocioVendedor(),
          ),
          GoRoute(
            path: '/vendedor/productos',
            name: 'vendedor-productos',
            builder: (context, state) => const ProductosVendedor(),
          ),
          GoRoute(
            path: '/vendedor/pedidos',
            name: 'vendedor-pedidos',
            builder: (context, state) => const PedidosVendedor(),
          ),
          GoRoute(
            path: '/vendedor/perfil',
            name: 'vendedor-perfil',
            builder: (context, state) => const PerfilVendedor(),
          ),
        ],
      ),


      // Admin Routes
      GoRoute(
        path: '/admin/dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const DashboardAdmin(),
      ),
      GoRoute(
        path: '/admin/usuarios',
        name: 'admin-usuarios',
        builder: (context, state) => const ListaUsuarios(),
      ),
      GoRoute(
        path: '/admin/crear-usuario',
        name: 'admin-crear-usuario',
        builder: (context, state) => const CrearUsuario(),
      ),
      GoRoute(
        path: '/admin/pedidos',
        name: 'admin-pedidos',
        builder: (context, state) => const PedidosAdmin(),
      ),

      // Pedidos compartidos
      GoRoute(
        path: '/pedido/detalle',
        name: 'pedido-detalle',
        builder: (context, state) => const DetallePedidoScreen(),
      ),
    ],
    redirect: (context, state) {
      print('🔄 Redirect called for: ${state.matchedLocation}');
      final authState = ref.read(authStateProvider);
      final onboardingCompleted = ref.read(onboardingCompletedProvider);
      final currentPath = state.matchedLocation;

      print(
        '🔐 Auth state - Loading: ${authState.isLoading}, Authenticated: ${authState.isAuthenticated}',
      );

      // 1. Primero verificar onboarding
      if (!onboardingCompleted) {
        if (currentPath == '/onboarding') {
          return null; // Ya está en onboarding
        }
        print('📱 Redirecting to onboarding');
        return '/onboarding';
      }

      // 2. Luego verificar inicialización
      if (!authState.isInitialized) {
        if (currentPath == '/loading') {
          return null;
        }
        print('🔄 App not initialized, staying in loading');
        return '/loading';
      }

      final isAuthenticated = authState.isAuthenticated;
      final user = authState.user;

      // FIX 6: Rutas públicas más específicas
      final publicRoutes = ['/loading', '/login', '/register', '/onboarding'];
      final isPublicRoute = publicRoutes.contains(currentPath);

      // Si no está autenticado
      if (!isAuthenticated) {
        if (isPublicRoute) {
          print('✅ Public route allowed: $currentPath'); // Debug
          return null;
        }
        print('🔐 Not authenticated, redirecting to login'); // Debug
        return '/login';
      }

      // FIX 7: Si está autenticado pero no tiene usuario, esperar
      if (isAuthenticated && user == null) {
        if (currentPath == '/loading') {
          return null;
        }
        print('👤 Authenticated but no user data, loading...'); // Debug
        return '/loading';
      }

      // Si está autenticado y tiene usuario
      if (isAuthenticated && user != null) {
        // Si está en una ruta pública, redirigir al home correspondiente
        if (isPublicRoute) {
          final homeRoute = _getHomeRouteForRole(user.rol);
          print('🏠 Redirecting to home: $homeRoute'); // Debug
          return homeRoute;
        }

        // Verificar autorización por rol
        if (!_isAuthorizedForRoute(currentPath, user.rol)) {
          final homeRoute = _getHomeRouteForRole(user.rol);
          print(
            '❌ Unauthorized for $currentPath, redirecting to $homeRoute',
          ); // Debug
          return homeRoute;
        }
      }

      print('✅ No redirect needed for: $currentPath'); // Debug
      return null;
    },
    // FIX 8: Mejor manejo de errores
    errorBuilder:
        (context, state) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Ruta no encontrada: ${state.matchedLocation}',
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Error: ${state.error}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // FIX 9: Limpiar y redirigir mejor
                    final authState = ref.read(authStateProvider);
                    if (authState.isAuthenticated && authState.user != null) {
                      context.go(_getHomeRouteForRole(authState.user!.rol));
                    } else {
                      context.go('/login');
                    }
                  },
                  child: const Text('Ir al inicio'),
                ),
              ],
            ),
          ),
        ),
  );
});

 

/// Obtiene la ruta home correspondiente según el rol del usuario
String _getHomeRouteForRole(UserRole rol) {
  switch (rol) {
    case UserRole.cliente:
      return '/cliente/home';
    case UserRole.repartidor:
      return '/repartidor/home';
    case UserRole.vendedor:
      return '/vendedor/home';
    case UserRole.admin:
      return '/admin/dashboard';
    }
}

/// Verifica si un usuario con cierto rol está autorizado para acceder a una ruta
bool _isAuthorizedForRoute(String path, UserRole rol) {
  // Rutas compartidas que todos los roles pueden acceder
  final sharedRoutes = ['/pedido/detalle'];
  if (sharedRoutes.any((route) => path.startsWith(route))) {
    return true;
  }

  switch (rol) {
    case UserRole.cliente:
      return path.startsWith('/cliente/') || sharedRoutes.contains(path);

    case UserRole.repartidor:
      return path.startsWith('/repartidor/') || sharedRoutes.contains(path);

    case UserRole.vendedor:
      return path.startsWith('/vendedor/') || sharedRoutes.contains(path);

    case UserRole.admin:
      // El admin puede acceder a todas las rutas
      return true;

    }
}
