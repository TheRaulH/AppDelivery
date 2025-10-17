
// Pantalla completa de promociones
import 'package:appdelivery/features/cliente/widgets/estados.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PromocionesScreen extends ConsumerWidget {
  const PromocionesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(productosDisponiblesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🔥 Todas las Promociones'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: productosAsync.when(
        data: (productos) {
          // Filtrar solo productos con promoción
          final productosConPromocion = productos
              .where((producto) => producto.precioPromocional != null)
              .toList();

          if (productosConPromocion.isEmpty) {
            return const Center(
              child: EmptyState(
                message: "No hay promociones disponibles",
                icon: Icons.local_offer_outlined, 
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: productosConPromocion.length,
            itemBuilder: (context, index) {
              final producto = productosConPromocion[index];
              return _buildPromocionGridCard(producto, context);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => const Center(
          child: ErrorState(message: "Error cargando promociones"),
        ),
      ),
    );
  }

  Widget _buildPromocionGridCard(ProductoModel producto, BuildContext context) {
    final porcentajeDescuento = _calcularPorcentajeDescuento(
      producto.precio,
      producto.precioPromocional!,
    );

    return GestureDetector(
      onTap: () => context.push('/negocio/${producto.negocioId}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen con badge de descuento
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: producto.imagenUrl != null
                        ? CachedNetworkImage(
                            imageUrl: producto.imagenUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.fastfood,
                              size: 40,
                              color: Colors.grey,
                            ),
                          )
                        : const Icon(
                            Icons.fastfood,
                            size: 40,
                            color: Colors.grey,
                          ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.red, Colors.orange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "$porcentajeDescuento% OFF",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Información del producto
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  
                  // Tipo de producto
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      producto.tipo,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Precios
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bs. ${producto.precioPromocional!.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "Bs. ${producto.precio.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calcularPorcentajeDescuento(double precioOriginal, double precioPromocional) {
    final descuento = precioOriginal - precioPromocional;
    final porcentaje = (descuento / precioOriginal * 100).round();
    return porcentaje;
  }
}

// Provider para productos en promoción
final productosPromocionesProvider = Provider<List<ProductoModel>>((ref) {
  final productos = ref.watch(productosDisponiblesProvider).value ?? [];
  return productos
      .where((producto) => producto.precioPromocional != null)
      .toList();
});