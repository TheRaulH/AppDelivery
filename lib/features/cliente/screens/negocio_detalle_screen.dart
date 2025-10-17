// negocio_detalle_screen.dart
import 'package:appdelivery/features/cliente/widgets/producto_card.dart';
import 'package:appdelivery/models/carrito_model.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:appdelivery/providers/carrito_provider.dart';
import 'package:appdelivery/models/negocio_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NegocioDetalleScreen extends ConsumerStatefulWidget {
  final String negocioId;
  const NegocioDetalleScreen({super.key, required this.negocioId});

  @override
  ConsumerState<NegocioDetalleScreen> createState() =>
      _NegocioDetalleScreenState();
}

class _NegocioDetalleScreenState extends ConsumerState<NegocioDetalleScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar datos del negocio y productos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(negocioNotifierProvider.notifier)
          .obtenerNegocioPorId(widget.negocioId);
      ref
          .read(productoNotifierProvider.notifier)
          .obtenerProductosPorNegocio(widget.negocioId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final negocioState = ref.watch(negocioNotifierProvider);
    final productoState = ref.watch(productoNotifierProvider);
    final carritoState = ref.watch(carritoProvider);

    final negocio = negocioState.negocioSeleccionado;
    final productos = productoState.productos;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // AppBar con imagen del negocio
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    negocio?.nombreNegocio ?? 'Cargando...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      shadows: [
                        Shadow(
                          blurRadius: 10.0,
                          color: Colors.black,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                  background:
                      negocio?.fotoUrl != null
                          ? CachedNetworkImage(
                            imageUrl: negocio!.fotoUrl!,
                            fit: BoxFit.cover,
                            placeholder:
                                (context, url) => Container(
                                  color: Colors.grey[300],
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                            errorWidget:
                                (context, url, error) => Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.store, size: 60),
                                ),
                          )
                          : Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.store, size: 60),
                          ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed:
                        () => _mostrarInformacionCompleta(context, negocio),
                  ),
                ],
              ),

              // Información del negocio
              SliverToBoxAdapter(child: _buildNegocioInfo(negocio)),

              // Header de productos
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: Text(
                    'Productos (${productos.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Lista de productos
              if (productoState.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (productoState.error != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Error: ${productoState.error}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else if (productos.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No hay productos disponibles en este negocio',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final producto = productos[index];
                    return ProductoCard(producto: producto);
                  }, childCount: productos.length),
                ),

              // Espacio adicional al final para el botón fijo
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),

          // Botón fijo del carrito en la parte inferior
          if (carritoState.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: _buildCarritoButton(carritoState),
            ),
        ],
      ),
    );
  }

  Widget _buildCarritoButton(CarritoModel carritoState) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.go('/cliente/carrito'),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shopping_cart, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Ver carrito',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${carritoState.totalItems} productos',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Bs. ${carritoState.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNegocioInfo(NegocioModel? negocio) {
    if (negocio == null) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Categoría y estado
          Row(
            children: [
              // Categoría
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    negocio.categoria,
                    style: TextStyle(
                      color: Colors.blue[800],
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Estado de apertura (puedes implementar lógica de horarios)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Abierto',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Descripción
          if (negocio.descripcion.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  negocio.descripcion,
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 14,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
              ],
            ),

          // Información de contacto compacta
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (negocio.direccion.isNotEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on,
                      size: 20,
                      color: Colors.red,
                    ),
                    title: Text(
                      negocio.direccion,
                      style: const TextStyle(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    minLeadingWidth: 24,
                  ),
                if (negocio.telefono != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.phone,
                      size: 20,
                      color: Colors.blue,
                    ),
                    title: Text(
                      negocio.telefono!,
                      style: const TextStyle(fontSize: 14),
                    ),
                    minLeadingWidth: 24,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _mostrarInformacionCompleta(
    BuildContext context,
    NegocioModel? negocio,
  ) {
    if (negocio == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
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
              const Text(
                'Información completa',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Horarios (solo si existen)
              if (negocio.horarios != null && negocio.horarios!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Horarios de atención',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._buildHorariosWidgets(negocio.horarios!),
                    const SizedBox(height: 20),
                  ],
                ),

              // Información adicional
              const Text(
                'Contacto',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              if (negocio.telefono != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone, color: Colors.blue),
                  title: const Text('Teléfono'),
                  subtitle: Text(negocio.telefono!),
                ),
              if (negocio.direccion.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on, color: Colors.red),
                  title: const Text('Dirección'),
                  subtitle: Text(negocio.direccion),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildHorariosWidgets(Map<String, String> horarios) {
    final dias = [
      'lunes',
      'martes',
      'miercoles',
      'jueves',
      'viernes',
      'sabado',
      'domingo',
    ];

    return dias.map((dia) {
      final activo = horarios['$dia-activo'] == 'true';
      final apertura = horarios['$dia-apertura'] ?? '';
      final cierre = horarios['$dia-cierre'] ?? '';

      if (!activo || apertura.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                _getNombreDia(dia),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            Text('$apertura - $cierre'),
          ],
        ),
      );
    }).toList();
  }

  String _getNombreDia(String dia) {
    final nombres = {
      'lunes': 'Lunes',
      'martes': 'Martes',
      'miercoles': 'Miércoles',
      'jueves': 'Jueves',
      'viernes': 'Viernes',
      'sabado': 'Sábado',
      'domingo': 'Domingo',
    };
    return nombres[dia] ?? dia;
  }
}
