import 'package:appdelivery/models/negocio_model.dart';
import 'package:appdelivery/models/pedido_model.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/negocio_provider.dart'; 
import 'package:appdelivery/providers/auth_provider.dart';

class DashboardVendedor extends ConsumerStatefulWidget {
  const DashboardVendedor({super.key});

  @override
  ConsumerState<DashboardVendedor> createState() => _DashboardVendedorState();
}

class _DashboardVendedorState extends ConsumerState<DashboardVendedor> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _initializeData());
  }


  Future<void> _initializeData() async {
    try {
      final authState = ref.read(authStateProvider);
      if (authState.user != null) {
        // Cargar negocio del usuario
        await ref
            .read(negocioNotifierProvider.notifier)
            .obtenerNegocioPorOwnerID(authState.user!.uid);

        // Cargar pedidos del negocio
        final negocioState = ref.read(negocioNotifierProvider);
        if (negocioState.negocioSeleccionado != null) {
          await ref
              .read(pedidosProvider.notifier)
              .initializePedidos(userId: authState.user!.uid);
        }
      }
    } catch (e) {
      print('Error inicializando dashboard: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await _initializeData();
  }

  @override
  Widget build(BuildContext context) {
    final negocioState = ref.watch(negocioNotifierProvider);
    final pedidosState = ref.watch(pedidosProvider);
    final authState = ref.watch(authStateProvider);

    if (_isLoading || authState.isLoading) {
      return _buildLoadingScreen();
    }

    if (authState.user == null) {
      return _buildNoAuthScreen();
    }

    final negocio = negocioState.negocioSeleccionado;
    final productos = negocioState.productosDelNegocio;
    final pedidos = pedidosState.pedidos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Vendedor'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView( 
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con saludo
              _buildHeader(context, authState.user?.nombre ?? 'Vendedor'),
              const SizedBox(height: 24),

              // Negocio info
              if (negocio != null) _buildNegocioInfo(negocio),
              const SizedBox(height: 24),

              // Tarjetas de estadísticas
              _buildStatsGrid(productos, pedidos, negocio != null),
              const SizedBox(height: 24), 

              // Pedidos recientes (si hay)
              if (pedidos.isNotEmpty) _buildRecentOrders(pedidos),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando dashboard...'),
          ],
        ),
      ),
    );
  }

  Widget _buildNoAuthScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_circle, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Debes iniciar sesión',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Inicia sesión para acceder al dashboard',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navegar a login
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Iniciar Sesión'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¡Hola, $userName! 👋',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Resumen de tu negocio',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildNegocioInfo(NegocioModel negocio) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.store, size: 40, color: Colors.orange[700]),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    negocio.nombreNegocio,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    negocio.direccion,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (negocio.telefono != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '📞 ${negocio.telefono!}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reemplazar _buildStatsGrid()
  Widget _buildStatsGrid(
    List<ProductoModel> productos,
    List<PedidoModel> pedidos,
    bool hasNegocio,
  ) {
    final productosDisponibles = productos.where((p) => p.disponible).length;
    final pedidosPendientes =
        pedidos.where((p) => p.estado == 'pendiente').length;
    final pedidosActivos =
        pedidos
            .where(
              (p) =>
                  p.estado == 'preparando' || p.estado == 'listo_para_retirar',
            )
            .length;

    return Column(
      children: [
        // Fila 1 de tarjetas
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Productos',
                value: productos.length.toString(),
                subtitle: '$productosDisponibles disponibles',
                icon: Icons.inventory_2,
                color: Colors.green,
                hasData: hasNegocio,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                title: 'Pedidos Hoy',
                value: pedidos.length.toString(),
                subtitle: '$pedidosPendientes pendientes',
                icon: Icons.shopping_bag,
                color: Colors.blue,
                hasData: hasNegocio,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16), // Espacio entre filas
        // Fila 2 de tarjetas
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'En Proceso',
                value: pedidosActivos.toString(),
                subtitle: 'Pedidos activos',
                icon: Icons.local_shipping,
                color: Colors.orange,
                hasData: hasNegocio,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                title: 'Ingresos',
                value: '\$${_calcularIngresos(pedidos).toStringAsFixed(2)}',
                subtitle: 'Hoy',
                icon: Icons.attach_money,
                color: Colors.purple,
                hasData: hasNegocio,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool hasData,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: hasData ? color : Colors.grey),
            const SizedBox(height: 12),
            Text(
              hasData ? value : '-',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: hasData ? color : Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: hasData ? Colors.grey[700] : Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: hasData ? Colors.grey[600] : Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildRecentOrders(List<PedidoModel> pedidos) {
    final pedidosRecientes = pedidos.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pedidos Recientes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...pedidosRecientes.map((pedido) => _buildOrderItem(pedido)),
        if (pedidos.length > 3) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/pedidos');
              },
              child: const Text('Ver todos los pedidos →'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOrderItem(PedidoModel pedido) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getStatusColor(pedido.estado).withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getStatusIcon(pedido.estado),
            size: 20,
            color: _getStatusColor(pedido.estado),
          ),
        ),
        title: Text(
          'Pedido #${pedido.id.substring(0, 8)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Total: \$${pedido.total.toStringAsFixed(2)}',
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Chip(
          label: Text(
            _getStatusText(pedido.estado),
            style: TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: _getStatusColor(pedido.estado),
        ),
      ),
    );
  }

  double _calcularIngresos(List<PedidoModel> pedidos) {
    final hoy = DateTime.now();
    final pedidosHoy =
        pedidos.where((pedido) {
          return pedido.creado.year == hoy.year &&
              pedido.creado.month == hoy.month &&
              pedido.creado.day == hoy.day;
        }).toList();

    return pedidosHoy.fold(0.0, (sum, pedido) => sum + pedido.total);
  }

  Color _getStatusColor(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'aceptado':
        return Colors.blue;
      case 'preparando':
        return Colors.purple;
      case 'listo_para_retirar':
        return Colors.teal;
      case 'en_camino':
        return Colors.green;
      case 'entregado':
        return Colors.green.shade700;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String estado) {
    switch (estado) {
      case 'pendiente':
        return Icons.pending;
      case 'aceptado':
        return Icons.check_circle;
      case 'preparando':
        return Icons.restaurant;
      case 'listo_para_retirar':
        return Icons.redo;
      case 'en_camino':
        return Icons.local_shipping;
      case 'entregado':
        return Icons.done_all;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String estado) {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'aceptado':
        return 'Aceptado';
      case 'preparando':
        return 'Preparando';
      case 'listo_para_retirar':
        return 'Listo';
      case 'en_camino':
        return 'En camino';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }
}
