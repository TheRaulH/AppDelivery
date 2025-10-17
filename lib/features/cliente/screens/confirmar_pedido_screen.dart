// lib/screens/cliente/confirmar_pedido/confirmar_pedido_screen.dart
import 'package:appdelivery/models/carrito_model.dart';
import 'package:appdelivery/models/pedido_model.dart';
import 'package:appdelivery/providers/carrito_provider.dart';
import 'package:appdelivery/providers/pedido_provider.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:appdelivery/providers/auth_provider.dart';

class ConfirmacionPedidoScreen extends  ConsumerStatefulWidget {
  const ConfirmacionPedidoScreen({super.key});

  @override
  ConsumerState<ConfirmacionPedidoScreen> createState() =>
      _ConfirmacionPedidoScreenState();
}

class _ConfirmacionPedidoScreenState
    extends ConsumerState<ConfirmacionPedidoScreen> {
  String metodoPagoSeleccionado = 'efectivo';
  String direccionEntrega = '';
  final TextEditingController _direccionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Inicializar con dirección del usuario si está disponible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authStateProvider).user;
      if (user?.direccion != null) {
        _direccionController.text = user!.direccion!;
        direccionEntrega = user.direccion!;
      }
    });
  }

  @override
  void dispose() {
    _direccionController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final carrito = ref.watch(carritoProvider);
    ref.read(carritoProvider.notifier);
    final authState = ref.watch(authStateProvider);
    final pedidosState = ref.watch(pedidosProvider);

    // Simulamos costos (deberías calcular estos valores según tu lógica de negocio)
    final costoEnvio = 15.0;
    final impuestos = carrito.subtotal * 0.13; // 13% de impuestos
    final total = carrito.subtotal + costoEnvio + impuestos;

    // Si no hay items en el carrito, redirigir
    if (carrito.items.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/cliente/home');
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Pedido'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.shopping_cart,
                      size: 30,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resumen del Pedido',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Revisa los detalles antes de confirmar',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Lista de productos
            Card(
              elevation: 2,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.restaurant_menu),
                        const SizedBox(width: 8),
                        Text(
                          'Productos (${carrito.items.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: carrito.items.length,
                    separatorBuilder:
                        (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = carrito.items[index];
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            // Imagen del producto
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey[200],
                              ),
                              child:
                                  item.imagenUrl != null
                                      ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          item.imagenUrl!,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const Icon(
                                              Icons.fastfood,
                                              size: 25,
                                            );
                                          },
                                        ),
                                      )
                                      : const Icon(Icons.fastfood, size: 25),
                            ),
                            const SizedBox(width: 12),

                            // Información del producto
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nombre,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Bs. ${item.precio.toStringAsFixed(2)} x ${item.cantidad}',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Precio total del item
                            Text(
                              'Bs. ${item.subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Dirección de entrega
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Dirección de Entrega',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _direccionController,
                      decoration: const InputDecoration(
                        hintText: 'Ingresa tu dirección de entrega',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.home),
                      ),
                      onChanged: (value) {
                        setState(() {
                          direccionEntrega = value;
                        });
                      },
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Método de pago
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.payment,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Método de Pago',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      children: [
                        RadioListTile<String>(
                          title: const Row(
                            children: [
                              Icon(Icons.money, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Efectivo'),
                            ],
                          ),
                          value: 'efectivo',
                          groupValue: metodoPagoSeleccionado,
                          onChanged: (value) {
                            setState(() {
                              metodoPagoSeleccionado = value!;
                            });
                          },
                        ),
                        RadioListTile<String>(
                          title: const Row(
                            children: [
                              Icon(Icons.credit_card, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Tarjeta'),
                            ],
                          ),
                          value: 'tarjeta',
                          groupValue: metodoPagoSeleccionado,
                          onChanged: (value) {
                            setState(() {
                              metodoPagoSeleccionado = value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Resumen de costos
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.receipt,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Resumen de Pago',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCostRow('Subtotal:', carrito.subtotal),
                    _buildCostRow('Costo de envío:', costoEnvio),
                    _buildCostRow('Impuestos (13%):', impuestos),
                    const Divider(thickness: 2),
                    _buildCostRow('Total:', total, isTotal: true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Botón de confirmar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    pedidosState.isCreatingPedido ||
                            direccionEntrega.trim().isEmpty
                        ? null
                        : () => _confirmarPedido(
                          ref,
                          carrito,
                          authState,
                          total,
                          costoEnvio,
                          impuestos,
                        ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child:
                    pedidosState.isCreatingPedido
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : const Text(
                          'Confirmar Pedido',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
              ),
            ),

            if (direccionEntrega.trim().isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Por favor, ingresa una dirección de entrega',
                  style: TextStyle(color: Colors.red[600], fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            'Bs. ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarPedido(
    WidgetRef ref,
    CarritoModel carrito,
    dynamic authState,
    double total,
    double costoEnvio,
    double impuestos,
  ) async {
    final carritoNotifier = ref.read(carritoProvider.notifier);
    final pedidosNotifier = ref.read(pedidosProvider.notifier);

    try {
      // Crear el modelo del pedido
      final pedido = PedidoModel(
        id: '', // Se asignará en el servicio
        clienteId: authState.user!.uid,
        negocioId: carrito.negocioId ?? carrito.items.first.negocioId,
        repartidorId: null,
        adminId: null,
        items: carritoNotifier.toPedidoItems(),
        subtotal: carrito.subtotal,
        costoEnvio: costoEnvio,
        impuestos: impuestos,
        total: total,
        direccionEntrega: direccionEntrega.trim(),
        ubicacionCliente: const GeoPoint(0, 0), // TODO: Obtener ubicación real
        ubicacionNegocio: const GeoPoint(
          0,
          0,
        ), // TODO: Obtener ubicación del negocio
        ubicacionRepartidor: null,
        metodoPago: metodoPagoSeleccionado,
        estadoPago: 'pendiente',
        estado: 'pendiente',
        creado: DateTime.now(),
        aceptado: null,
        entregado: null,
        cancelado: null,
      );

      // Crear el pedido usando el provider
      final pedidoId = await pedidosNotifier.crearPedido(pedido);

      if (pedidoId != null && mounted) {
        // Limpiar carrito
        carritoNotifier.limpiarCarrito();

        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Pedido creado exitosamente!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navegar a seguimiento
        context.go('/cliente/seguimiento/$pedidoId');
      } else if (mounted) {
        // Mostrar error
        final errorMessage =
            ref.read(pedidosProvider).errorMessage ??
            'Error desconocido al crear el pedido';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
