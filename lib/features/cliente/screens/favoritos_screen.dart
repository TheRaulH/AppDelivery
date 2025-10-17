// lib/features/cliente/screens/favoritos_screen.dart
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

// Asegúrate de importar tus providers y servicios
import '../../../providers/auth_provider.dart';  
import '../../../models/producto_model.dart'; // 💡 Tu modelo de producto

class FavoritosScreen extends ConsumerWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    ref.read(
      userServiceProvider,
    ); // Asegurarse de leer el servicio

    // Manejar estado de carga inicial o si no hay usuario
    if (authState.isLoading || user == null) {
      // Muestra un indicador de carga mientras el estado de autenticación se resuelve.
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<String> favoritosIds = user.favoritosProductos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Favoritos'),
        automaticallyImplyLeading:
            false, // O true si quieres el botón de regresar
      ),
      body:
          favoritosIds.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favoritosIds.length,
                itemBuilder: (context, index) {
                  final productoId = favoritosIds[index];

                  // 💡 Observa el provider para obtener los datos completos del producto.
                  final productoAsyncValue = ref.watch(
                    productoByIdProvider(productoId),
                  );

                  return productoAsyncValue.when(
                    // Estado de carga para cada ítem individual
                    loading: () => _buildShimmerLoadingItem(),
                    // Estado de error para cada ítem
                    error:
                        (err, stack) => Center(
                          child: Text(
                            'Error al cargar producto: ${err.toString()}',
                          ),
                        ),
                    // Datos disponibles
                    data: (producto) {
                      if (producto == null) {
                        // Si el producto no se encuentra (e.g., fue eliminado de la DB)
                        return const SizedBox.shrink();
                      }
                      return _buildFavoriteItem(
                        context,
                        ref,
                        producto, // 💡 Pasa el objeto ProductoModel real
                      );
                    },
                  );
                },
              ),
    );
  }

  // Se refactoriza para recibir directamente el ProductoModel
  Widget _buildFavoriteItem(
    BuildContext context,
    WidgetRef ref,
    ProductoModel producto, // 💡 Ahora recibe el objeto ProductoModel
  ) {
    final userService = ref.read(userServiceProvider);
    final user = ref.read(authStateProvider).user;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          // Lógica para navegar a la página de detalles del producto (usando producto.id)
          // Ejemplo: Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductoDetalleScreen(producto: producto)));
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl:
                      producto.imagenUrl ??
                      'https://placehold.co/70x70/E0E0E0/9E9E9E?text=No+Img', // Fallback
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => _buildShimmerPlaceholder(),
                  errorWidget:
                      (context, url, error) => const Icon(
                        Icons.restaurant,
                        size: 40,
                        color: Colors.grey,
                      ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      producto.descripcion,
                      style: TextStyle(color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        // Asegúrate que tu ProductoModel tenga un campo 'rating'
                         
                        const Icon(
                          Icons.delivery_dining,
                          color: Colors.grey,
                          size: 16,
                        ),
                        // Asegúrate que tu ProductoModel tenga un campo 'tiempoEstimado'
                         
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  if (user != null) {
                    HapticFeedback.lightImpact();
                    await userService.removeProductoFavorito(
                      user.uid,
                      producto.id,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              '¡Aún no tienes favoritos!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega tus restaurantes y productos favoritos para verlos aquí.',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Aquí podrías navegar a la pantalla principal o de exploración de productos.
                // Ejemplo: Navigator.of(context).push(MaterialPageRoute(builder: (_) => HomeScreen()));
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(Icons.search),
              label: const Text('Explorar ahora'),
            ),
          ],
        ),
      ),
    );
  }

  // Shimmer para un solo item
  Widget _buildShimmerLoadingItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 12, width: 120, color: Colors.white),
                    const SizedBox(height: 8),
                    Container(height: 10, width: 150, color: Colors.white),
                    const SizedBox(height: 8),
                    Container(height: 10, width: 90, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Shimmer para la imagen individual
  Widget _buildShimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
