import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:appdelivery/models/pedido_model.dart'; 

class PedidoActivoScreen extends ConsumerStatefulWidget {
  final String pedidoId;

  const PedidoActivoScreen({super.key, required this.pedidoId});

  @override
  ConsumerState<PedidoActivoScreen> createState() => _PedidoActivoScreenState();
}

class _PedidoActivoScreenState extends ConsumerState<PedidoActivoScreen> {
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    // Cargar el pedido específico si no está en cache
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pedidosProvider.notifier).obtenerPedidoPorId(widget.pedidoId);
    });
  }

  Future<void> _actualizarEstadoPedido(String nuevoEstado) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    final success = await ref
        .read(pedidosProvider.notifier)
        .actualizarEstado(widget.pedidoId, nuevoEstado);

    setState(() {
      _isUpdating = false;
    });

    if (success) {
      _mostrarMensajeExito(nuevoEstado);
    } else {
      _mostrarMensajeError();
    }
  }

  void _mostrarMensajeExito(String estado) {
    String mensaje;
    switch (estado) {
      case 'en_camino':
        mensaje = 'Pedido marcado como recogido';
        break;
      case 'entregado':
        mensaje = 'Pedido entregado exitosamente';
        break;
      default:
        mensaje = 'Estado actualizado';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.green),
    );

    if (estado == 'entregado') {
      // Regresar a la pantalla anterior después de entregar
      Navigator.of(context).pop();
    }
  }

  void _mostrarMensajeError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Error al actualizar el estado del pedido'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildAccionButton(PedidoModel pedido) {
    String textoBoton;
    String proximoEstado;
    Color colorBoton;

    switch (pedido.estado) {
      case 'listo_para_retirar':
        textoBoton = 'Confirmar Recogida';
        proximoEstado = 'en_camino';
        colorBoton = Colors.orange;
        break;
      case 'en_camino':
        textoBoton = 'Confirmar Entrega';
        proximoEstado = 'entregado';
        colorBoton = Colors.green;
        break;
      default:
        textoBoton = 'Estado no válido';
        proximoEstado = '';
        colorBoton = Colors.grey;
    }

    return ElevatedButton(
      onPressed:
          proximoEstado.isEmpty || _isUpdating
              ? null
              : () => _confirmarAccion(proximoEstado, textoBoton),
      style: ElevatedButton.styleFrom(
        backgroundColor: colorBoton,
        padding: const EdgeInsets.symmetric(vertical: 15),
        disabledBackgroundColor: Colors.grey,
      ),
      child:
          _isUpdating
              ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
              : Text(
                textoBoton,
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
    );
  }

  void _confirmarAccion(String proximoEstado, String accion) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirmar $accion'),
          content: Text('¿Estás seguro de que quieres $accion?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _actualizarEstadoPedido(proximoEstado);
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final pedidosState = ref.watch(pedidosProvider);
    final pedido = ref.watch(pedidoPorIdProvider(widget.pedidoId));

    if (pedidosState.isLoading || pedido == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Pedido #${widget.pedidoId}'),
          backgroundColor: Colors.blueAccent,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (pedidosState.hasError) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Pedido #${widget.pedidoId}'),
          backgroundColor: Colors.blueAccent,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(pedidosState.errorMessage ?? 'Error desconocido'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(pedidosProvider.notifier)
                      .obtenerPedidoPorId(widget.pedidoId);
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Pedido #${pedido.id.substring(0, 8)}'),
        backgroundColor: Colors.blueAccent,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: _getEstadoColor(pedido.estado),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getEstadoTexto(pedido.estado),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mapa placeholder
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, size: 64, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'Mapa con la ruta',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Información del pedido
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Información de recogida y entrega
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.store, color: Colors.orange),
                                const SizedBox(width: 8),
                                const Text(
                                  'Recoge en:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Negocio ID: ${pedido.negocioId}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            Text(
                              'Ubicación: ${pedido.ubicacionNegocio.latitude.toStringAsFixed(6)}, ${pedido.ubicacionNegocio.longitude.toStringAsFixed(6)}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const Divider(),
                            Row(
                              children: [
                                const Icon(Icons.person, color: Colors.blue),
                                const SizedBox(width: 8),
                                const Text(
                                  'Entrega a:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Cliente ID: ${pedido.clienteId}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            Text(
                              pedido.direccionEntrega,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Detalles del pedido
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detalles del pedido:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...pedido.items
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${item.cantidad}x ${item.nombre}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '\$${item.precio.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                ,
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\$${pedido.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Método de pago: ${pedido.metodoPago}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            Text(
                              'Creado: ${_formatearFecha(pedido.creado)}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            _buildAccionButton(pedido),
          ],
        ),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'listo_para_retirar':
        return Colors.orange;
      case 'en_camino':
        return Colors.blue;
      case 'entregado':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoTexto(String estado) {
    switch (estado) {
      case 'listo_para_retirar':
        return 'Listo para retirar';
      case 'en_camino':
        return 'En camino';
      case 'entregado':
        return 'Entregado';
      default:
        return estado.toUpperCase();
    }
  }
}
