import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/models/pedido_model.dart';

class HistorialScreen extends ConsumerStatefulWidget {
  const HistorialScreen({super.key});

  @override
  ConsumerState<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends ConsumerState<HistorialScreen> {
  String _filtroSeleccionado = 'todos';
  final List<String> _filtros = ['todos', 'entregado', 'cancelado'];

  @override
  void initState() {
    super.initState();
    // Asegurar que los pedidos estén cargados
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authStateProvider);
      if (authState.user != null) {
        ref
            .read(pedidosProvider.notifier)
            .initializePedidos(
              userId: authState.user!.uid,
              userType: authState.user!.rol,
            );
      }
    });
  }

  List<PedidoModel> _filtrarPedidos(List<PedidoModel> pedidos) {
    if (_filtroSeleccionado == 'todos') {
      return pedidos
          .where((p) => p.estado == 'entregado' || p.estado == 'cancelado')
          .toList();
    }
    return pedidos.where((p) => p.estado == _filtroSeleccionado).toList();
  }

  String _formatearFecha(DateTime fecha) {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    return '${fecha.day} de ${meses[fecha.month - 1]} de ${fecha.year}';
  }

  String _formatearHora(DateTime fecha) {
    return '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'entregado':
        return Icons.check_circle;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  Widget _buildFiltros() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filtros.length,
        itemBuilder: (context, index) {
          final filtro = _filtros[index];
          final isSelected = _filtroSeleccionado == filtro;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(_getTextoFiltro(filtro)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filtroSeleccionado = filtro;
                });
              },
              selectedColor: Colors.blue.withAlpha(75),
              checkmarkColor: Colors.blue,
            ),
          );
        },
      ),
    );
  }

  String _getTextoFiltro(String filtro) {
    switch (filtro) {
      case 'todos':
        return 'Todos';
      case 'entregado':
        return 'Entregados';
      case 'cancelado':
        return 'Cancelados';
      default:
        return filtro;
    }
  }

  Widget _buildPedidoCard(PedidoModel pedido) {
    final fechaEntrega = pedido.entregado ?? pedido.cancelado ?? pedido.creado;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => _mostrarDetallesPedido(pedido),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pedido #${pedido.id.substring(0, 8)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pedido.direccionEntrega,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Icon(
                        _getEstadoIcon(pedido.estado),
                        color: _getEstadoColor(pedido.estado),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${pedido.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatearFecha(fechaEntrega),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatearHora(fechaEntrega),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getEstadoColor(pedido.estado).withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  pedido.estado.toUpperCase(),
                  style: TextStyle(
                    color: _getEstadoColor(pedido.estado),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDetallesPedido(PedidoModel pedido) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Pedido #${pedido.id.substring(0, 8)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        children: [
                          _buildDetalleItem(
                            'Estado',
                            pedido.estado.toUpperCase(),
                          ),
                          _buildDetalleItem(
                            'Dirección',
                            pedido.direccionEntrega,
                          ),
                          _buildDetalleItem(
                            'Total',
                            '\$${pedido.total.toStringAsFixed(2)}',
                          ),
                          _buildDetalleItem(
                            'Método de pago',
                            pedido.metodoPago,
                          ),
                          _buildDetalleItem(
                            'Fecha creación',
                            _formatearFecha(pedido.creado),
                          ),
                          if (pedido.entregado != null)
                            _buildDetalleItem(
                              'Fecha entrega',
                              _formatearFecha(pedido.entregado!),
                            ),
                          if (pedido.cancelado != null)
                            _buildDetalleItem(
                              'Fecha cancelación',
                              _formatearFecha(pedido.cancelado!),
                            ),
                          const SizedBox(height: 16),
                          const Text(
                            'Items del pedido:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...pedido.items
                              .map(
                                (item) => Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    title: Text(item.nombre),
                                    subtitle: Text(
                                      'Cantidad: ${item.cantidad}',
                                    ),
                                    trailing: Text(
                                      '\$${item.precio.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              ,
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Widget _buildDetalleItem(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$titulo:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(valor, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final pedidosState = ref.watch(pedidosProvider);

    if (authState.user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Historial de Entregas'),
          centerTitle: true,
        ),
        body: const Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Entregas'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(pedidosProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body:
          pedidosState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : pedidosState.hasError
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(pedidosState.errorMessage ?? 'Error desconocido'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed:
                          () => ref.read(pedidosProvider.notifier).refresh(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              )
              : Column(
                children: [
                  _buildFiltros(),
                  Expanded(
                    child: () {
                      final pedidosFiltrados = _filtrarPedidos(
                        pedidosState.pedidos,
                      );

                      if (pedidosFiltrados.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay entregas en el historial',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Ordenar por fecha (más recientes primero)
                      pedidosFiltrados.sort((a, b) {
                        final fechaA = a.entregado ?? a.cancelado ?? a.creado;
                        final fechaB = b.entregado ?? b.cancelado ?? b.creado;
                        return fechaB.compareTo(fechaA);
                      });

                      return RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(pedidosProvider.notifier).refresh();
                        },
                        child: ListView.builder(
                          itemCount: pedidosFiltrados.length,
                          itemBuilder: (context, index) {
                            return _buildPedidoCard(pedidosFiltrados[index]);
                          },
                        ),
                      );
                    }(),
                  ),
                ],
              ),
    );
  }
}
