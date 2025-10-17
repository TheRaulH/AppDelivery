import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/models/pedido_model.dart';

class GananciasScreen extends ConsumerStatefulWidget {
  const GananciasScreen({super.key});

  @override
  ConsumerState<GananciasScreen> createState() => _GananciasScreenState();
}

class _GananciasScreenState extends ConsumerState<GananciasScreen> {
  String _periodoSeleccionado = 'semana';
  final List<String> _periodos = ['hoy', 'semana', 'mes', 'año'];

  // Configuración de ganancias por entrega (esto podría venir de un servicio)
  static const double _gananciaPorEntrega = 15.0; // Ganancia fija por entrega
  static const double _porcentajeComision = 0.10; // 10% del total del pedido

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

  // ignore: unused_element
  List<PedidoModel> _filtrarPedidosPorPeriodo(List<PedidoModel> pedidos) {
    final ahora = DateTime.now();
    DateTime fechaInicio;

    switch (_periodoSeleccionado) {
      case 'hoy':
        fechaInicio = DateTime(ahora.year, ahora.month, ahora.day);
        break;
      case 'semana':
        final diasHastaLunes = ahora.weekday - 1;
        fechaInicio = DateTime(
          ahora.year,
          ahora.month,
          ahora.day - diasHastaLunes,
        );
        break;
      case 'mes':
        fechaInicio = DateTime(ahora.year, ahora.month, 1);
        break;
      case 'año':
        fechaInicio = DateTime(ahora.year, 1, 1);
        break;
      default:
        fechaInicio = DateTime(ahora.year, ahora.month, ahora.day - 7);
    }

    return pedidos.where((pedido) {
      if (pedido.estado != 'entregado' || pedido.entregado == null) {
        return false;
      }
      return pedido.entregado!.isAfter(fechaInicio);
    }).toList();
  }

  double _calcularGanancias(List<PedidoModel> pedidos) {
    double totalGanancias = 0;

    for (final pedido in pedidos) {
      // Ganancia fija por entrega + porcentaje del total
      final gananciaEntrega = _gananciaPorEntrega;
      final gananciaComision = pedido.total * _porcentajeComision;
      totalGanancias += gananciaEntrega + gananciaComision;
    }

    return totalGanancias;
  }

  String _getTituloPeriodo() {
    switch (_periodoSeleccionado) {
      case 'hoy':
        return 'Ganancias de hoy';
      case 'semana':
        return 'Ganancias de la semana';
      case 'mes':
        return 'Ganancias del mes';
      case 'año':
        return 'Ganancias del año';
      default:
        return 'Ganancias';
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  String _formatearHora(DateTime fecha) {
    return '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  double _calcularGananciaPorPedido(PedidoModel pedido) {
    return _gananciaPorEntrega + (pedido.total * _porcentajeComision);
  }

  Widget _buildSelectoresPeriodo() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _periodos.length,
        itemBuilder: (context, index) {
          final periodo = _periodos[index];
          final isSelected = _periodoSeleccionado == periodo;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(_getTextoPeriodo(periodo)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _periodoSeleccionado = periodo;
                });
              },
              selectedColor: Colors.green.withAlpha(75),
              checkmarkColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  String _getTextoPeriodo(String periodo) {
    switch (periodo) {
      case 'hoy':
        return 'Hoy';
      case 'semana':
        return 'Semana';
      case 'mes':
        return 'Mes';
      case 'año':
        return 'Año';
      default:
        return periodo;
    }
  }

  Widget _buildResumenGanancias(List<PedidoModel> pedidosEntregados) {
    final totalGanancias = _calcularGanancias(pedidosEntregados);
    final totalEntregas = pedidosEntregados.length;

    return Card(
      elevation: 6,
      margin: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green.shade400, Colors.green.shade600],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text(
                _getTituloPeriodo(),
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                totalGanancias.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildEstadistica(
                    'Entregas',
                    totalEntregas.toString(),
                    Icons.delivery_dining,
                  ),
                  Container(width: 1, height: 40, color: Colors.white30),
                  _buildEstadistica(
                    'Promedio',
                    totalEntregas > 0
                        ? '\${(totalGanancias / totalEntregas).toStringAsFixed(2)}'
                        : '\$0.00',
                    Icons.trending_up,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEstadistica(String titulo, String valor, IconData icono) {
    return Column(
      children: [
        Icon(icono, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          titulo,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildHistorialPagos(List<PedidoModel> pedidosEntregados) {
    final pedidosOrdenados = [...pedidosEntregados];
    pedidosOrdenados.sort((a, b) => b.entregado!.compareTo(a.entregado!));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Historial de entregas',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        pedidosOrdenados.isEmpty
            ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.monetization_on_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay entregas en este período',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            )
            : ListView.builder(
              shrinkWrap: true, // 👈 importante para que no ocupe todo
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pedidosOrdenados.length,
              itemBuilder: (context, index) {
                final pedido = pedidosOrdenados[index];
                final ganancia = _calcularGananciaPorPedido(pedido);

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delivery_dining,
                        color: Colors.green,
                      ),
                    ),
                    title: Text(
                      'Pedido #${pedido.id.substring(0, 8)}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pedido.direccionEntrega,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_formatearFecha(pedido.entregado!)} - ${_formatearHora(pedido.entregado!)}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '+${ganancia.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Total: ${pedido.total.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _mostrarDetallesGanancia(pedido, ganancia),
                  ),
                );
              },
            ),
      ],
    );
  }

  void _mostrarDetallesGanancia(PedidoModel pedido, double ganancia) {
    final gananciaFija = _gananciaPorEntrega;
    final gananciaComision = pedido.total * _porcentajeComision;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                  'Detalles de Ganancia',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pedido #${pedido.id.substring(0, 8)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetalleGanancia('Ganancia por entrega', gananciaFija),
                _buildDetalleGanancia(
                  'Comisión (${(_porcentajeComision * 100).toStringAsFixed(0)}%)',
                  gananciaComision,
                ),
                const Divider(thickness: 2),
                _buildDetalleGanancia('Total ganado', ganancia, esTotal: true),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total del pedido:',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '\${pedido.total.toStringAsFixed(2)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Entregado el:',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${_formatearFecha(pedido.entregado!)} - ${_formatearHora(pedido.entregado!)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildDetalleGanancia(
    String concepto,
    double monto, {
    bool esTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            concepto,
            style: TextStyle(
              fontSize: esTotal ? 18 : 16,
              fontWeight: esTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '+\${monto.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: esTotal ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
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
        appBar: AppBar(title: const Text('Mis Ganancias'), centerTitle: true),
        body: const Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Ganancias'),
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
                  _buildSelectoresPeriodo(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(pedidosProvider.notifier).refresh();
                      },
                      child: ListView(
                        children: [
                          _buildResumenGanancias(pedidosState.pedidos),
                          _buildHistorialPagos(pedidosState.pedidos),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
