import 'package:appdelivery/models/pedido_model.dart';
import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; 

class PedidosVendedor extends ConsumerStatefulWidget {
  const PedidosVendedor({super.key});

  @override
  ConsumerState<PedidosVendedor> createState() => _PedidosVendedorState();
}

class _PedidosVendedorState extends ConsumerState<PedidosVendedor>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _expandedPedidos = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pedidosProvider.notifier).initializePedidos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pedidosState = ref.watch(pedidosProvider);
    final estadisticas = ref.watch(estadisticasPedidosProvider);
    final isTablet = MediaQuery.of(context).size.width > 600;

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Pedidos'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed:
                pedidosState.isLoading
                    ? null
                    : () => ref.read(pedidosProvider.notifier).refresh(),
          ),
          if (pedidosState.isProcessing)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              text: 'Todos (${pedidosState.pedidos.length})',
              icon: const Icon(Icons.list_alt, size: 18),
            ),
            Tab(
              text: 'Pendientes (${estadisticas['pendiente'] ?? 0})',
              icon: const Icon(Icons.pending_actions, size: 18),
            ),
            Tab(
              text: 'Aceptados (${estadisticas['aceptado'] ?? 0})',
              icon: const Icon(Icons.check_circle_outline, size: 18),
            ),
            Tab(
              text: 'Preparando (${estadisticas['preparando'] ?? 0})',
              icon: const Icon(Icons.restaurant, size: 18),
            ),
            Tab(
              text: 'Listos (${estadisticas['listo_para_retirar'] ?? 0})',
              icon: const Icon(Icons.check_box, size: 18),
            ),
            Tab(
              text: 'En Camino (${estadisticas['en_camino'] ?? 0})',
              icon: const Icon(Icons.local_shipping, size: 18),
            ),
            Tab(
              text: 'Completados (${estadisticas['entregado'] ?? 0})',
              icon: const Icon(Icons.done_all, size: 18),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildEstadisticasPanel(estadisticas, isTablet),

          if (pedidosState.hasError)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Colors.red.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pedidosState.errorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed:
                        () => ref.read(pedidosProvider.notifier).clearError(),
                    child: const Text('Cerrar', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPedidosList(pedidosState.pedidos, isTablet),
                _buildPedidosList(pedidosState.pedidosPendientes, isTablet),
                _buildPedidosList(pedidosState.pedidosAceptados, isTablet),
                _buildPedidosList(pedidosState.pedidosPreparando, isTablet),
                _buildPedidosList(
                  pedidosState.pedidosListosParaRetirar,
                  isTablet,
                ),
                _buildPedidosList(pedidosState.pedidosEnCamino, isTablet),
                _buildPedidosList(pedidosState.pedidosEntregados, isTablet),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadisticasPanel(Map<String, int> estadisticas, bool isTablet) {
    final total = estadisticas.values.fold(0, (sum, count) => sum + count);
    final pendientes = estadisticas['pendiente'] ?? 0;
    final activos =
        (estadisticas['aceptado'] ?? 0) +
        (estadisticas['preparando'] ?? 0) +
        (estadisticas['listo_para_retirar'] ?? 0) +
        (estadisticas['en_camino'] ?? 0);

    return Container(
      padding: EdgeInsets.all(isTablet ? 20 : 12),
      color: Colors.grey.shade50,
      child:
          isTablet
              ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatCard(
                    'Total Pedidos',
                    total.toString(),
                    Icons.receipt_long,
                    Colors.blue,
                    isTablet,
                  ),
                  _buildStatCard(
                    'Pendientes',
                    pendientes.toString(),
                    Icons.pending_actions,
                    Colors.orange,
                    isTablet,
                  ),
                  _buildStatCard(
                    'Activos',
                    activos.toString(),
                    Icons.local_shipping,
                    Colors.green,
                    isTablet,
                  ),
                ],
              )
              : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard(
                    'Total',
                    total.toString(),
                    Icons.receipt_long,
                    Colors.blue,
                    isTablet,
                  ),
                  _buildStatCard(
                    'Pendientes',
                    pendientes.toString(),
                    Icons.pending_actions,
                    Colors.orange,
                    isTablet,
                  ),
                  _buildStatCard(
                    'Activos',
                    activos.toString(),
                    Icons.local_shipping,
                    Colors.green,
                    isTablet,
                  ),
                ],
              ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isTablet,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 12 : 8,
        horizontal: isTablet ? 20 : 12,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: isTablet ? 28 : 20),
          SizedBox(height: isTablet ? 6 : 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 13 : 10,
              color: color.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPedidosList(List<PedidoModel> pedidos, bool isTablet) {
    final pedidosState = ref.watch(pedidosProvider);

    if (pedidosState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pedidos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: isTablet ? 80 : 64,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: isTablet ? 20 : 16),
            Text(
              'No hay pedidos',
              style: TextStyle(
                fontSize: isTablet ? 20 : 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: isTablet ? 12 : 8),
            Text(
              'Los pedidos aparecerán aquí cuando los recibas',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: isTablet ? 16 : 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(pedidosProvider.notifier).refresh(),
      child:
          isTablet ? _buildTabletLayout(pedidos) : _buildMobileLayout(pedidos),
    );
  }

  Widget _buildTabletLayout(List<PedidoModel> pedidos) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        return _buildPedidoCard(pedido, isTablet: true);
      },
    );
  }

  Widget _buildMobileLayout(List<PedidoModel> pedidos) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        return _buildPedidoCard(pedido, isTablet: false);
      },
    );
  }

  Widget _buildPedidoCard(PedidoModel pedido, {required bool isTablet}) {
    final isExpanded = _expandedPedidos[pedido.id] ?? false;

    return Card(
      margin: EdgeInsets.symmetric(vertical: isTablet ? 0 : 4, horizontal: 0),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con estado y número de pedido
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Pedido #${pedido.id.substring(0, 8)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 16 : 14,
                    ),
                  ),
                ),
                _buildEstadoChip(pedido.estado, isTablet),
              ],
            ),

            SizedBox(height: isTablet ? 12 : 8),

            // Información básica
            _buildInfoRow(
              'Cliente ID:',
              pedido.clienteId.substring(0, 8),
              isTablet,
            ),
            _buildInfoRow(
              'Total:',
              '\$${pedido.total.toStringAsFixed(2)}',
              isTablet,
            ),
            _buildInfoRow(
              'Fecha:',
              DateFormat('dd/MM/yyyy HH:mm').format(pedido.creado),
              isTablet,
            ),

            if (pedido.repartidorId != null)
              _buildInfoRow(
                'Repartidor:',
                pedido.repartidorId!.substring(0, 8),
                isTablet,
              ),

            SizedBox(height: isTablet ? 16 : 12),

            // Botones de acción
            _buildMainActionButtons(pedido, isTablet),

            SizedBox(height: isTablet ? 12 : 8),

            // Botón para expandir detalles
            GestureDetector(
              onTap: () {
                setState(() {
                  _expandedPedidos[pedido.id] = !isExpanded;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isExpanded ? 'Ocultar detalles' : 'Ver detalles',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                        fontSize: isTablet ? 14 : 13,
                      ),
                    ),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.blue.shade700,
                      size: isTablet ? 20 : 18,
                    ),
                  ],
                ),
              ),
            ),

            // Detalles expandidos
            if (isExpanded) _buildPedidoDetails(pedido, isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isTablet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isTablet ? 80 : 60,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainActionButtons(PedidoModel pedido, bool isTablet) {
    final isProcessing = ref.watch(pedidosProvider).isProcessing;
    final buttonHeight = isTablet ? 40.0 : 36.0;
    final fontSize = isTablet ? 14.0 : 12.0;

    switch (pedido.estado) {
      case 'pendiente':
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed:
                    isProcessing ? null : () => _aceptarPedido(pedido.id),
                icon: Icon(Icons.check, size: isTablet ? 18 : 16),
                label: Text('Aceptar', style: TextStyle(fontSize: fontSize)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: Size(0, buttonHeight),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    isProcessing ? null : () => _rechazarPedido(pedido.id),
                icon: Icon(Icons.close, size: isTablet ? 18 : 16),
                label: Text('Rechazar', style: TextStyle(fontSize: fontSize)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  minimumSize: Size(0, buttonHeight),
                ),
              ),
            ),
          ],
        );

      case 'aceptado':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                isProcessing
                    ? null
                    : () => _cambiarEstado(pedido.id, 'preparando'),
            icon: Icon(Icons.restaurant, size: isTablet ? 18 : 16),
            label: Text(
              'Iniciar Preparación',
              style: TextStyle(fontSize: fontSize),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              minimumSize: Size(0, buttonHeight),
            ),
          ),
        );

      case 'preparando':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                isProcessing
                    ? null
                    : () => _cambiarEstado(pedido.id, 'listo_para_retirar'),
            icon: Icon(Icons.check_box, size: isTablet ? 18 : 16),
            label: Text('Marcar Listo', style: TextStyle(fontSize: fontSize)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: Size(0, buttonHeight),
            ),
          ),
        );

      case 'listo_para_retirar':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                isProcessing
                    ? null
                    : () => _iniciarAsignacionAutomatica(pedido.id),
            icon: Icon(Icons.local_shipping, size: isTablet ? 18 : 16),
            label: Text(
              'Asignar Repartidor',
              style: TextStyle(fontSize: fontSize),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              minimumSize: Size(0, buttonHeight),
            ),
          ),
        );

      case 'en_camino':
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_shipping,
                color: Colors.green.shade600,
                size: isTablet ? 20 : 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Pedido en camino',
                style: TextStyle(
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w500,
                  fontSize: fontSize,
                ),
              ),
            ],
          ),
        );

      case 'entregado':
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.done_all,
                color: Colors.teal.shade600,
                size: isTablet ? 20 : 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Pedido completado',
                style: TextStyle(
                  color: Colors.teal.shade600,
                  fontWeight: FontWeight.w500,
                  fontSize: fontSize,
                ),
              ),
            ],
          ),
        );

      case 'cancelado':
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cancel,
                color: Colors.red.shade600,
                size: isTablet ? 20 : 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Pedido cancelado',
                style: TextStyle(
                  color: Colors.red.shade600,
                  fontWeight: FontWeight.w500,
                  fontSize: fontSize,
                ),
              ),
            ],
          ),
        );

      default:
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: isTablet ? 12 : 8),
          child: Text(
            'Estado: ${pedido.estado}',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: fontSize),
          ),
        );
    }
  }

  Widget _buildEstadoChip(String estado, bool isTablet) {
    Color color;
    String label;
    IconData icon;

    switch (estado) {
      case 'pendiente':
        color = Colors.orange;
        label = 'Pendiente';
        icon = Icons.pending_actions;
        break;
      case 'aceptado':
        color = Colors.blue;
        label = 'Aceptado';
        icon = Icons.check_circle_outline;
        break;
      case 'preparando':
        color = Colors.purple;
        label = 'Preparando';
        icon = Icons.restaurant;
        break;
      case 'listo_para_retirar':
        color = Colors.teal;
        label = 'Listo';
        icon = Icons.check_box;
        break;
      case 'en_camino':
        color = Colors.green;
        label = 'En Camino';
        icon = Icons.local_shipping;
        break;
      case 'entregado':
        color = Colors.green.shade700;
        label = 'Entregado';
        icon = Icons.done_all;
        break;
      case 'cancelado':
        color = Colors.red;
        label = 'Cancelado';
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        label = estado;
        icon = Icons.help_outline;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 10 : 8,
        vertical: isTablet ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isTablet ? 16 : 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: isTablet ? 12 : 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPedidoDetails(PedidoModel pedido, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dirección de entrega
        _buildDetailSection('Dirección de Entrega', [
          pedido.direccionEntrega,
        ], isTablet),

        SizedBox(height: isTablet ? 16 : 12),

        // Productos
        _buildDetailSection(
          'Productos',
          pedido.items
              .map(
                (p) =>
                    '${p.cantidad}x ${p.nombre} - \$${(p.precio * p.cantidad).toStringAsFixed(2)}',
              )
              .toList(),
          isTablet,
        ),

        SizedBox(height: isTablet ? 16 : 12),

        // Información de pago
        _buildDetailSection('Información de Pago', [
          'Método: ${pedido.metodoPago}',
          'Estado: ${pedido.estadoPago}',
          'Subtotal: \$${pedido.subtotal.toStringAsFixed(2)}',
          'Envío: \$${pedido.costoEnvio.toStringAsFixed(2)}',
          'Impuestos: \$${pedido.impuestos.toStringAsFixed(2)}',
          'Total: \$${pedido.total.toStringAsFixed(2)}',
        ], isTablet),

        SizedBox(height: isTablet ? 16 : 12),

        // Botón de cancelar si es aplicable
        if (pedido.estado != 'entregado' && pedido.estado != 'cancelado')
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  ref.watch(pedidosProvider).isProcessing
                      ? null
                      : () => _cancelarPedido(pedido.id),
              icon: Icon(Icons.cancel, size: isTablet ? 18 : 16),
              label: Text(
                'Cancelar Pedido',
                style: TextStyle(fontSize: isTablet ? 14 : 12),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: Size(0, isTablet ? 40 : 36),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDetailSection(String title, List<String> items, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 15 : 14,
            color: Colors.grey.shade800,
          ),
        ),
        SizedBox(height: isTablet ? 6 : 4),
        ...items.map(
          (item) => Padding(
            padding: EdgeInsets.only(left: isTablet ? 12 : 8, top: 2),
            child: Text(
              item,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: isTablet ? 14 : 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Métodos de acción
  Future<void> _aceptarPedido(String pedidoId) async {
    final result = await ref
        .read(pedidosProvider.notifier)
        .actualizarEstado(pedidoId, 'aceptado');
    if (result) {
      _showSnackBar('Pedido aceptado correctamente', Colors.green);
    }
  }

  Future<void> _rechazarPedido(String pedidoId) async {
    final result = await _mostrarDialogoConfirmacion(
      '¿Rechazar pedido?',
      '¿Estás seguro de que quieres rechazar este pedido?',
    );

    if (result == true) {
      final success = await ref
          .read(pedidosProvider.notifier)
          .cancelarPedido(pedidoId, motivo: 'Rechazado por el vendedor');
      if (success) {
        _showSnackBar('Pedido rechazado', Colors.orange);
      }
    }
  }

  Future<void> _cambiarEstado(String pedidoId, String nuevoEstado) async {
    final result = await ref
        .read(pedidosProvider.notifier)
        .actualizarEstado(pedidoId, nuevoEstado);
    if (result) {
      String mensaje = '';
      switch (nuevoEstado) {
        case 'preparando':
          mensaje = 'Preparación iniciada';
          break;
        case 'listo_para_retirar':
          mensaje = 'Pedido listo para entrega';
          break;
        default:
          mensaje = 'Estado actualizado';
      }
      _showSnackBar(mensaje, Colors.blue);
    }
  }

  Future<void> _iniciarAsignacionAutomatica(String pedidoId) async {
    final result = await _mostrarDialogoConfirmacion(
      'Asignar Repartidor',
      '¿Iniciar asignación automática de repartidor?',
    );

    if (result == true) {
      try {
        // Esto activará la asignación automática
        final success = await ref
            .read(pedidosProvider.notifier)
            .actualizarEstado(pedidoId, 'listo_para_retirar');

        if (success) {
          _showSnackBar('Buscando repartidor disponible...', Colors.blue);

          // Opcional: Mostrar diálogo de espera
          _mostrarDialogoEsperaAsignacion(pedidoId);
        }
      } catch (e) {
        _showSnackBar('Error en asignación: $e', Colors.red);
      }
    }
  }

  void _mostrarDialogoEsperaAsignacion(String pedidouid) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        // Reemplaza 'pedidoId' con la variable que contenga el ID del pedido
        final String pedidoId = pedidouid;

        return AlertDialog(
          title: const Text('Asignando Repartidor'),
          content: StreamBuilder<DocumentSnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('pedidos')
                    .doc(pedidoId)
                    .snapshots(),
            builder: (context, snapshot) {
              // Manejo de errores o carga inicial
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Buscando repartidor disponible..."),
                  ],
                );
              }

              // Si hay un error, puedes mostrar un mensaje
              if (snapshot.hasError) {
                return const Text('Ocurrió un error. Inténtalo de nuevo.');
              }

              // Si no hay datos, también puedes mostrar un indicador
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Text('Pedido no encontrado.');
              }

              // Lógica principal: obtener el estado y actuar en consecuencia
              final data = snapshot.data!.data() as Map<String, dynamic>;
              final estado = data['estado'];

              if (estado == 'asignado') {
                // Cerrar el diálogo y mostrar un mensaje de éxito
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.pop(context); // cerrar el AlertDialog
                  _showSnackBar('✅ Pedido asignado', Colors.green);
                });
              } else if (estado == 'listo_para_retirar') {
                // Cerrar el diálogo y mostrar un mensaje de error
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.pop(context); // cerrar el AlertDialog
                  _showSnackBar('❌ Ningún repartidor aceptó', Colors.red);
                });
              }

              // El contenido predeterminado del diálogo mientras se espera
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Buscando repartidor disponible..."),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _cancelarPedido(String pedidoId) async {
    final motivo = await _mostrarDialogoCancelacion();
    if (motivo != null) {
      final result = await ref
          .read(pedidosProvider.notifier)
          .cancelarPedido(pedidoId, motivo: motivo);
      if (result) {
        _showSnackBar('Pedido cancelado', Colors.red);
      }
    }
  }

  // Diálogos auxiliares
  Future<bool?> _mostrarDialogoConfirmacion(
    String titulo,
    String mensaje,
  ) async {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(titulo),
            content: Text(mensaje),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirmar'),
              ),
            ],
          ),
    );
  }

  Future<String?> _mostrarDialogoCancelacion() async {
    final motivoController = TextEditingController();

    return showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancelar Pedido'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('¿Por qué deseas cancelar este pedido?'),
                const SizedBox(height: 16),
                TextField(
                  controller: motivoController,
                  decoration: const InputDecoration(
                    labelText: 'Motivo de cancelación',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed:
                    () => Navigator.of(context).pop(motivoController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirmar Cancelación'),
              ),
            ],
          ),
    );
  }

  void _showSnackBar(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
