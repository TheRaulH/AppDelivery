import 'package:appdelivery/features/vendedor/screens/mi_negocio_vendedor.dart';
import 'package:appdelivery/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/models/negocio_model.dart';

class PerfilVendedor extends ConsumerStatefulWidget {
  const PerfilVendedor({super.key});

  @override
  ConsumerState<PerfilVendedor> createState() => _PerfilVendedorState();
}

class _PerfilVendedorState extends ConsumerState<PerfilVendedor> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  void _cargarDatos() {
    final user = ref.read(authStateProvider).user;
    if (user != null) {
      ref
          .read(negocioServiceProvider)
          .getNegocioPorOwnerUid(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final negocioState = ref.watch(negocioNotifierProvider);
    final user = authState.user;
    final negocio = negocioState.negocioSeleccionado;

    // Verificar si está cargando
    if (authState.isLoading || negocioState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información personal del vendedor
            _buildSeccionPerfil(user),

            const SizedBox(height: 24),

            // Información del negocio
            _buildSeccionNegocio(negocio, user),

            const SizedBox(height: 24),

            // Configuraciones
            _buildSeccionConfiguraciones(),

            const SizedBox(height: 24),

            // Acciones
            _buildSeccionAcciones(),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionPerfil(UserModel? user) {
    final nombre = user?.nombre ?? 'Nombre no disponible';
    final email = user?.correo ?? 'Email no disponible';
    final telefono = user?.telefono ?? 'Teléfono no disponible';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información Personal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Avatar y nombre
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.orange,
                  child: Text(
                    nombre
                        .split(' ')
                        .map((n) => n.isNotEmpty ? n[0] : '')
                        .take(2)
                        .join(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Vendedor',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editarPerfil(),
                  icon: const Icon(Icons.edit),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Información de contacto
            _buildInfoItem(Icons.email, 'Email', email),
            const SizedBox(height: 8),
            _buildInfoItem(Icons.phone, 'Teléfono', telefono),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionNegocio(NegocioModel? negocio, UserModel? user) {
    final bool tieneNegocio = negocio != null;
    final bool esPropietario =
        tieneNegocio && user != null && negocio.ownerUid == user.uid;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Mi Negocio',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (tieneNegocio && esPropietario)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MiNegocioVendedor(),
                        ),
                      );
                    },
                    child: const Text('Administrar'),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (!tieneNegocio)
              Column(
                children: [
                  Icon(Icons.store_outlined, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'No tienes un negocio configurado',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MiNegocioVendedor(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Configurar Negocio'),
                  ),
                ],
              )
            else if (!esPropietario)
              Column(
                children: [
                  Icon(Icons.warning, size: 48, color: Colors.orange),
                  const SizedBox(height: 8),
                  Text(
                    'Este negocio no te pertenece',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _buildInfoItem(Icons.store, 'Nombre', negocio.nombreNegocio),
                  const SizedBox(height: 8),
                  _buildInfoItem(
                    Icons.category,
                    'Categoría',
                    negocio.categoria,
                  ),
                  const SizedBox(height: 8),
                  _buildInfoItem(
                    Icons.location_on,
                    'Dirección',
                    negocio.direccion,
                  ),
                  const SizedBox(height: 8),
                  if (negocio.telefono != null)
                    Column(
                      children: [
                        _buildInfoItem(
                          Icons.phone,
                          'Teléfono',
                          negocio.telefono!,
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  // Estado del negocio (puedes añadir este campo a tu modelo si no existe)
                  Row(
                    children: [
                      Icon(Icons.circle, color: Colors.green, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Activo',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionConfiguraciones() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuraciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notificaciones'),
              subtitle: const Text('Configurar alertas de pedidos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _configurarNotificaciones(),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Cambiar Contraseña'),
              subtitle: const Text('Actualizar tu contraseña'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _cambiarContrasena(),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.payment),
              title: const Text('Métodos de Pago'),
              subtitle: const Text('Configurar cómo recibes pagos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _configurarPagos(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionAcciones() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Acciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Ayuda y Soporte'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _mostrarAyuda(),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Acerca de la App'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _mostrarAcercaDe(),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => _cerrarSesion(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Métodos de acción
  void _editarPerfil() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Editar Perfil'),
            content: const Text(
              'Funcionalidad de edición de perfil en desarrollo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _configurarNotificaciones() {
    // Implementar configuración de notificaciones
  }

  void _cambiarContrasena() {
    // Implementar cambio de contraseña
  }

  void _configurarPagos() {
    // Implementar configuración de métodos de pago
  }

  void _mostrarAyuda() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Ayuda y Soporte'),
            content: const Text(
              'Para soporte, contacta: soporte@appdelivery.com',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  void _mostrarAcercaDe() {
    showAboutDialog(
      context: context,
      applicationName: 'App Delivery - Vendedor',
      applicationVersion: '1.0.0',
      children: [
        const Text('Aplicación para vendedores del sistema de delivery.'),
      ],
    );
  }

  void _cerrarSesion() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cerrar Sesión'),
            content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    await ref.read(authServiceProvider).logout();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sesión cerrada exitosamente'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error al cerrar sesión: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cerrar Sesión'),
              ),
            ],
          ),
    );
  }
}
