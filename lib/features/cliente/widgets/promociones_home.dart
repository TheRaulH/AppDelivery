import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:appdelivery/features/cliente/widgets/estados.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PromocionesSection extends ConsumerWidget {
  const PromocionesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(productosDisponiblesProvider);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "🔥 Promociones destacadas",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/cliente/promociones'),
                child: const Text("Ver todas"),
              ),
            ],
          ),
        ),
        productosAsync.when(
          data: (productos) {
            // Filtrar solo productos con precio promocional
            final productosConPromocion =
                productos
                    .where((producto) => producto.precioPromocional != null)
                    .toList();

            if (productosConPromocion.isEmpty) {
              return const EmptyState(
                message: "No hay promociones disponibles",
                icon: Icons.local_offer_outlined,
              );
            }

            // Tomar máximo 5 productos promocionales
            final destacados = productosConPromocion.take(5).toList();

            return Container(
              height: 200,
              margin: const EdgeInsets.only(top: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: destacados.length,
                itemBuilder: (_, i) => PromocionCard(producto: destacados[i]),
              ),
            );
          },
          loading:
              () => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              ),
          error:
              (err, _) =>
                  const ErrorState(message: "Error cargando promociones"),
        ),
      ],
    );
  }
}

class PromocionCard extends StatelessWidget {
  final ProductoModel producto;

  const PromocionCard({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final tienePromocion = producto.precioPromocional != null;
    final porcentajeDescuento =
        tienePromocion
            ? _calcularPorcentajeDescuento(
              producto.precio,
              producto.precioPromocional!,
            )
            : 0;

    return GestureDetector(
      onTap: () {
        // Navegar al detalle del producto o negocio
        context.push('/negocio/${producto.negocioId}');
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen del producto
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 100,
                    color: Colors.grey[200],
                    child:
                        producto.imagenUrl != null
                            ? CachedNetworkImage(
                              imageUrl: producto.imagenUrl!,
                              fit: BoxFit.cover,
                              placeholder:
                                  (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                              errorWidget:
                                  (context, url, error) => const Icon(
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

                  // Badge de oferta
                  if (tienePromocion)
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
                          "$porcentajeDescuento%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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

                  // Precios
                  if (tienePromocion)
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
                        const SizedBox(height: 2),
                        Text(
                          "Bs. ${producto.precio.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      "Bs. ${producto.precio.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calcularPorcentajeDescuento(
    double precioOriginal,
    double precioPromocional,
  ) {
    final descuento = precioOriginal - precioPromocional;
    final porcentaje = (descuento / precioOriginal * 100).round();
    return porcentaje;
  }
}
