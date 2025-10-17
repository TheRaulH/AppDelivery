// lib/screens/cliente/seguimiento_pedido/seguimiento_pedido_screen.dart
import 'package:appdelivery/models/pedido_model.dart';
import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class SeguimientoPedidoScreen extends ConsumerStatefulWidget {
  final String pedidoId;

  const SeguimientoPedidoScreen({super.key, required this.pedidoId});

  @override
  ConsumerState<SeguimientoPedidoScreen> createState() =>
      _SeguimientoPedidoScreenState();
}

class _SeguimientoPedidoScreenState
    extends ConsumerState<SeguimientoPedidoScreen> {
  @override
  void initState() {
    super.initState();
    // Inicializar pedidos si es necesario
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pedidosState = ref.read(pedidosProvider);
      if (pedidosState.pedidos.isEmpty) {
        ref.read(pedidosProvider.notifier).initializePedidos();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pedido = ref.watch(pedidoPorIdProvider(widget.pedidoId));
    final pedidosState = ref.watch(pedidosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seguimiento del Pedido'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(pedidosProvider.notifier).refresh(),
          ),
        ],
      ),
      body: _buildContent(pedido, pedidosState),
    );
  }

  Widget _buildContent(PedidoModel? pedido, PedidosState pedidosState) {
    if (pedidosState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pedido == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Pedido no encontrado'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/cliente/pedidos'),
              child: const Text('Volver a mis pedidos'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(pedidosProvider.notifier).refresh();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(pedido),
            const SizedBox(height: 24),
            _buildProgressStepper(pedido),
            const SizedBox(height: 24),
            _buildOrderDetails(pedido),
            const SizedBox(height: 24),
            _buildPaymentInfo(pedido),
            const SizedBox(height: 24),
            _buildActions(pedido),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(PedidoModel pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pedido #${pedido.id.substring(0, 8)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(pedido.creado)}',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getEstadoColor(pedido.estado).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getEstadoTexto(pedido.estado),
                    style: TextStyle(
                      color: _getEstadoColor(pedido.estado),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getEstadoPagoColor(
                      pedido.estadoPago,
                    ).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getEstadoPagoTexto(pedido.estadoPago),
                    style: TextStyle(
                      color: _getEstadoPagoColor(pedido.estadoPago),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressStepper(PedidoModel pedido) {
    final steps = [
      _ProgressStep('Confirmado', 'pendiente', Icons.check_circle_outline),
      _ProgressStep('En preparación', 'preparando', Icons.restaurant),
      _ProgressStep('En camino', 'en_camino', Icons.delivery_dining),
      _ProgressStep('Entregado', 'entregado', Icons.verified_user),
    ];

    final currentStepIndex = steps.indexWhere(
      (step) => step.estado == pedido.estado,
    );
    final activeStep = currentStepIndex >= 0 ? currentStepIndex : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estado del Pedido',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...steps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              final isActive = index <= activeStep;
              final isCurrent = index == activeStep;

              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isActive ? Colors.blue : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    step.icon,
                    color: isActive ? Colors.white : Colors.grey[600],
                  ),
                ),
                title: Text(
                  step.title,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? Colors.black87 : Colors.grey[600],
                  ),
                ),
                trailing:
                    isCurrent
                        ? const CircularProgressIndicator(strokeWidth: 2)
                        : Icon(
                          isActive ? Icons.check : Icons.schedule,
                          color: isActive ? Colors.green : Colors.grey[400],
                        ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetails(PedidoModel pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalles del Pedido',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...pedido.items.map(
              (item) => ListTile(
                leading: const Icon(Icons.fastfood, size: 30),
                title: Text(item.nombre),
                subtitle: Text('Cantidad: ${item.cantidad}'),
                trailing: Text('Bs. ${item.subtotal.toStringAsFixed(2)}'),
              ),
            ),
            const Divider(),
            _buildCostRow('Subtotal:', pedido.subtotal),
            _buildCostRow('Costo de envío:', pedido.costoEnvio),
            _buildCostRow('Impuestos:', pedido.impuestos),
            const Divider(),
            _buildCostRow('TOTAL:', pedido.total, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfo(PedidoModel pedido) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Información de Pago',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.payment, color: Colors.green),
              title: const Text('Método de Pago'),
              subtitle: Text(_getMetodoPagoTexto(pedido.metodoPago)),
            ),
            ListTile(
              leading: const Icon(Icons.attach_money, color: Colors.blue),
              title: const Text('Estado de Pago'),
              subtitle: Text(_getEstadoPagoTexto(pedido.estadoPago)),
              trailing: Text(
                _getEstadoPagoTexto(pedido.estadoPago),
                style: TextStyle(
                  color: _getEstadoPagoColor(pedido.estadoPago),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(PedidoModel pedido) {
    return Column(
      children: [
        if (pedido.estado == 'pendiente' || pedido.estado == 'aceptado')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _cancelarPedido(pedido.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Cancelar Pedido'),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.go('/cliente/pedidos'),
            child: const Text('Volver a Mis Pedidos'),
          ),
        ),
      ],
    );
  }

  Widget _buildCostRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            'Bs. ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelarPedido(String pedidoId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancelar Pedido'),
            content: const Text(
              '¿Estás seguro de que deseas cancelar este pedido?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Sí, cancelar'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final success = await ref
          .read(pedidosProvider.notifier)
          .cancelarPedido(pedidoId);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido cancelado exitosamente')),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al cancelar el pedido')),
        );
      }
    }
  }

  // Métodos auxiliares para estilos y textos
  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      case 'en_camino':
        return Colors.blue;
      case 'preparando':
        return Colors.orange;
      case 'aceptado':
        return Colors.lightGreen;
      case 'pendiente':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoTexto(String estado) {
    switch (estado) {
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      case 'en_camino':
        return 'En Camino';
      case 'preparando':
        return 'En Preparación';
      case 'aceptado':
        return 'Aceptado';
      case 'pendiente':
        return 'Pendiente';
      default:
        return estado;
    }
  }

  Color _getEstadoPagoColor(String estadoPago) {
    switch (estadoPago) {
      case 'pagado':
        return Colors.green;
      case 'pendiente':
        return Colors.orange;
      case 'fallido':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoPagoTexto(String estadoPago) {
    switch (estadoPago) {
      case 'pagado':
        return 'Pagado';
      case 'pendiente':
        return 'Pendiente';
      case 'fallido':
        return 'Fallido';
      default:
        return estadoPago;
    }
  }

  String _getMetodoPagoTexto(String metodoPago) {
    switch (metodoPago) {
      case 'efectivo':
        return 'Efectivo';
      case 'tarjeta':
        return 'Tarjeta de Crédito/Débito';
      case 'paypal':
        return 'PayPal';
      default:
        return metodoPago;
    }
  }
}

class _ProgressStep {
  final String title;
  final String estado;
  final IconData icon;

  _ProgressStep(this.title, this.estado, this.icon);
}
