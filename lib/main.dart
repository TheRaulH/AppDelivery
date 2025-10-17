import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:appdelivery/routes/app_router.dart';
import 'package:appdelivery/core/theme.dart';

// Provider para manejar el estado del tema
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeData>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeData> {
  ThemeNotifier() : super(AppTheme.lightTheme);

  void toggleTheme() {
    state =
        state.brightness == Brightness.light
            ? AppTheme.darkTheme
            : AppTheme.lightTheme;
  }

  bool get isDarkMode => state.brightness == Brightness.dark;
}

void main() async {
  // Asegura que los widgets de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Firebase con las opciones por defecto para la plataforma actual
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Ejecuta la aplicación, envolviéndola en ProviderScope para Riverpod
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);
    final theme = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'App Delivery',
      theme: theme, // Usa el tema actual del provider
      darkTheme: AppTheme.darkTheme, // Define el tema oscuro
      themeMode:
          theme.brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
      routeInformationProvider: goRouter.routeInformationProvider,
      routeInformationParser: goRouter.routeInformationParser,
      routerDelegate: goRouter.routerDelegate,
      debugShowCheckedModeBanner: false,
      // Configuración adicional para el tema
      builder: (context, child) {
        return AnimatedTheme(data: theme, child: child!);
      },
    );
  }
}
