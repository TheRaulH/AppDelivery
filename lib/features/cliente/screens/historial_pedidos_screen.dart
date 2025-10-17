// lib/screens/cliente/historial_pedidos/historial_pedidos_screen.dart
import 'package:appdelivery/models/pedido_model.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:intl/intl.dart';

class HistorialPedidosScreen extends ConsumerStatefulWidget {
  const HistorialPedidosScreen({super.key});

  @override
  ConsumerState<HistorialPedidosScreen> createState() =>
      _HistorialPedidosScreenState();
}

class _HistorialPedidosScreenState
    extends ConsumerState<HistorialPedidosScreen> {
  @override
  void initState() {
    super.initState();
    final authState = ref.read(authStateProvider);
    final user = authState.user;
    // Inicializar pedidos cuando se abre la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pedidosProvider.notifier).initializePedidos(
            userId: user?.uid,
            userType: user?.rol,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pedidosState = ref.watch(pedidosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Pedidos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(pedidosProvider.notifier).refresh(),
          ),
        ],
      ),
      body: _buildContent(pedidosState),
    );
  }

  Widget _buildContent(PedidosState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${state.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(pedidosProvider.notifier).refresh(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (!state.hasData) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay pedidos en tu historial'),
            SizedBox(height: 8),
            Text(
              'Realiza tu primer pedido para comenzar',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Filtrar solo pedidos entregados o cancelados para el historial
    final pedidosHistorial =
        state.pedidos
            .where(
              (pedido) =>
                  pedido.estado == 'entregado' || pedido.estado == 'cancelado',
            )
            .toList();

    if (pedidosHistorial.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No hay pedidos en tu historial'),
            SizedBox(height: 8),
            Text(
              'Los pedidos completados aparecerán aquí',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Ordenar por fecha de creación (más reciente primero)
    pedidosHistorial.sort((a, b) => b.creado.compareTo(a.creado));

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(pedidosProvider.notifier).refresh();
      },
      child: ListView.builder(
        itemCount: pedidosHistorial.length,
        itemBuilder: (context, index) {
          final pedido = pedidosHistorial[index];
          return _buildPedidoCard(pedido);
        },
      ),
    );
  }

  Widget _buildPedidoCard(PedidoModel pedido) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final estadoColor = _getEstadoColor(pedido.estado);
    final estadoTexto = _getEstadoTexto(pedido.estado);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: estadoColor.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(_getEstadoIcon(pedido.estado), color: estadoColor),
        ),
        title: Text(
          'Pedido #${pedido.id.substring(0, 8)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fecha: ${dateFormat.format(pedido.creado)}'),
            Text('Estado: $estadoTexto'),
            Text('${pedido.items.length} producto(s)'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Bs. ${pedido.total.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (pedido.estadoPago != 'pagado')
              Text(
                _getEstadoPagoTexto(pedido.estadoPago),
                style: TextStyle(
                  color: _getEstadoPagoColor(pedido.estadoPago),
                  fontSize: 12,
                ),
              ),
          ],
        ),
        onTap: () {
          // Navegar a detalle del pedido
          // context.push('/cliente/pedidos/${pedido.id}');
        },
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String _getEstadoTexto(String estado) {
    switch (estado) {
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'entregado':
        return Icons.check_circle;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.shopping_bag;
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
        return 'Pago pendiente';
      case 'fallido':
        return 'Pago fallido';
      default:
        return estadoPago;
    }
  }
}
