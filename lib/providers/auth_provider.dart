// ignore_for_file: avoid_print

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/models/user_model.dart';
import 'package:appdelivery/services/auth_service.dart';
import 'package:appdelivery/services/user_service.dart';

// 1. Estado de la autenticación
class AuthState {
  final User? firebaseUser;
  final UserModel? user;
  final bool isLoading;
  final bool isInitialized; // FIX 1: Añadir flag de inicialización
  final String? error;

  const AuthState({
    this.firebaseUser,
    this.user,
    this.isLoading = false,
    this.isInitialized = false, // FIX 1: Por defecto false
    this.error,
  });

  bool get isAuthenticated =>
      isInitialized && firebaseUser != null && user != null;
  bool get isClient => user?.rol == UserRole.cliente;
  bool get isSeller => user?.rol == UserRole.vendedor;
  bool get isDelivery => user?.rol == UserRole.repartidor;
  bool get isAdmin => user?.rol == UserRole.admin;

  Null get value => null;

  AuthState copyWith({
    User? firebaseUser,
    UserModel? user,
    bool? isLoading,
    bool? isInitialized,
    String? error,
  }) {
    return AuthState(
      firebaseUser: firebaseUser ?? this.firebaseUser,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      error: error ?? this.error,
    );
  }
}

// 2. Notifier (Lógica de negocio)
class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  late final AuthService _authService;
  late final UserService _userService;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<UserModel?>? _userSubscription;

  

  AuthNotifier(this._ref) : super(const AuthState(isLoading: true)) {
    // FIX 2: Empezar cargando
    _authService = _ref.read(authServiceProvider);
    _userService = _ref.read(userServiceProvider);
    _init();
  }

  void _init() async {
    try {
      print('🔄 Inicializando AuthNotifier...'); // Debug

      // FIX 3: Obtener el usuario actual inmediatamente
      final currentUser = _authService.currentUser;

      if (currentUser == null) {
        // FIX 4: No hay usuario, marcar como inicializado y no cargando
        print('👤 No hay usuario autenticado'); // Debug
        state = const AuthState(isInitialized: true, isLoading: false);

        // Escuchar cambios futuros
        _listenToAuthChanges();
        return;
      }

      // FIX 5: Hay usuario, cargar su perfil
      print('👤 Usuario encontrado: ${currentUser.uid}'); // Debug
      await _loadUserProfile(currentUser);

      // Escuchar cambios futuros
      _listenToAuthChanges();
    } catch (e) {
      print('❌ Error inicializando: $e'); // Debug
      state = const AuthState(
        isInitialized: true,
        isLoading: false,
        error: 'Error inicializando la aplicación',
      );
    }
  }

  void _listenToAuthChanges() {
    // Escuchar cambios de autenticación de Firebase
    _authSubscription = _authService.authStateChanges.listen((
      firebaseUser,
    ) async {
      print('🔄 Auth state changed: ${firebaseUser?.uid ?? 'null'}'); // Debug

      if (firebaseUser == null) {
        // FIX 6: Usuario se deslogeó
        print('👋 Usuario se deslogeó'); // Debug
        _userSubscription?.cancel();
        state = const AuthState(isInitialized: true, isLoading: false);
        return;
      }

      // FIX 7: Nuevo usuario o cambio de usuario
      await _loadUserProfile(firebaseUser);
    });
  }

  Future<void> _loadUserProfile(User firebaseUser) async {
    try {
      print('📋 Cargando perfil para: ${firebaseUser.uid}'); // Debug
      state = state.copyWith(
        firebaseUser: firebaseUser,
        isLoading: true,
        error: null,
      );

      // FIX 8: Cargar perfil una sola vez primero
      final userProfile = await _userService.getUserProfile(firebaseUser.uid);

      if (userProfile != null) {
        print(
          '✅ Perfil cargado: ${userProfile.nombre} - ${userProfile.rol}',
        ); // Debug
        state = state.copyWith(
          user: userProfile,
          isLoading: false,
          isInitialized: true,
        );
      } else {
        print('⚠️ No se encontró perfil para el usuario'); // Debug
        state = state.copyWith(
          error: 'Perfil de usuario no encontrado',
          isLoading: false,
          isInitialized: true,
        );
      }

      // FIX 9: Ahora sí escuchar cambios en tiempo real
      _userSubscription?.cancel();
      _userSubscription = _userService
          .streamUserProfile(firebaseUser.uid)
          .listen(
            (user) {
              print('🔄 Perfil actualizado: ${user.nombre}'); // Debug
              // ignore: unnecessary_null_comparison
              if (user != null) {
                state = state.copyWith(user: user, isLoading: false);
              }
            },
            onError: (error) {
              print('❌ Error en stream de usuario: $error'); // Debug
              state = state.copyWith(
                error: 'Error cargando perfil',
                isLoading: false,
              );
            },
          );
    } catch (e) {
      print('❌ Error cargando perfil: $e'); // Debug
      state = state.copyWith(
        error: 'Error cargando perfil de usuario',
        isLoading: false,
        isInitialized: true,
      );
    }
  }

  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _authService.loginWithEmail(email, password);
      // El cambio se manejará automáticamente por el stream
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(error: _mapAuthError(e.code), isLoading: false);
    } catch (e) {
      state = state.copyWith(error: 'Error desconocido', isLoading: false);
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String nombre,
    required String telefono,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final user = await _authService.registerWithEmail(email, password);

      if (user != null) {
        await _userService.createUserProfile(
          uid: user.uid,
          nombre: nombre,
          correo: email,
          telefono: telefono,
        );
        // El perfil se cargará automáticamente por el stream
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(error: _mapAuthError(e.code), isLoading: false);
    } catch (e) {
      state = state.copyWith(error: 'Error al registrar', isLoading: false);
      rethrow;
    }
  }

  Future<void> updateRole(UserRole newRole) async {
    if (state.firebaseUser == null) return;

    try {
      state = state.copyWith(isLoading: true);
      await _userService.updateUserRole(state.firebaseUser!.uid, newRole);
      // El cambio se reflejará automáticamente por el stream
    } catch (e) {
      state = state.copyWith(error: 'Error actualizando rol', isLoading: false);
      rethrow;
    }
  }

  // En tu auth_provider.dart
  void updateUserLocation(GeoPoint ubicacion, String direccion) {
    if (state.user != null) {
      final updatedUser = state.user!.copyWith(
        ubicacion: ubicacion,
        direccion: direccion,
      );
      state = state.copyWith(user: updatedUser);
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
      _userSubscription?.cancel();
      // El cambio se manejará automáticamente por el stream
    } catch (e) {
      print('❌ Error al cerrar sesión: $e'); // Debug
    }
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Usuario no encontrado';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'email-already-in-use':
        return 'El correo ya está registrado';
      case 'weak-password':
        return 'Contraseña muy débil';
      case 'invalid-email':
        return 'Correo inválido';
      default:
        return 'Error de autenticación';
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _userSubscription?.cancel();
    super.dispose();
  }
  // Añade este getter
  @override
  Stream<AuthState> get stream async* {
    yield state; // Emite el estado actual inmediatamente
    yield* _ref.read(authServiceProvider).authStateChanges.asyncMap((
      user,
    ) async {
      if (user == null) return const AuthState(isInitialized: true);

      final userProfile = await _userService.getUserProfile(user.uid);
      return AuthState(
        firebaseUser: user,
        user: userProfile,
        isInitialized: true,
      );
    });
  }
}

// 3. Providers Públicos
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final userServiceProvider = Provider<UserService>((ref) => UserService());

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);

// Provider de solo lectura para el usuario actual
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authStateProvider).user;
});

// Provider para verificar roles
final userRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(authStateProvider).user?.rol;
});

// FIX 10: Provider adicional para el router
final isAuthInitializedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).isInitialized;
});
