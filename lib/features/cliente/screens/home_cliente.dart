// lib/screens/cliente/home/home_cliente_screen.dart
// ignore_for_file: unused_result

import 'package:appdelivery/features/cliente/widgets/app_bar_home.dart';
import 'package:appdelivery/features/cliente/widgets/aviso_ubicacion.dart';
import 'package:appdelivery/features/cliente/widgets/buscador_widget.dart';
import 'package:appdelivery/features/cliente/widgets/categorias_home.dart';
import 'package:appdelivery/features/cliente/widgets/estados.dart';
import 'package:appdelivery/features/cliente/widgets/negocio_card.dart';
import 'package:appdelivery/features/cliente/widgets/promociones_home.dart';
import 'package:appdelivery/features/cliente/widgets/quick_actions.dart'; 
import 'package:appdelivery/providers/pedido_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:appdelivery/models/negocio_model.dart'; 

class HomeCliente extends ConsumerStatefulWidget {
  const HomeCliente({super.key});

  @override
  ConsumerState<HomeCliente> createState() => _HomeClienteState();
}

class _HomeClienteState extends ConsumerState<HomeCliente> {

  //hacer una microtask
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(pedidosProvider.notifier).initializePedidos());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
 


    if (authState.isLoading || user == null) {
      

      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.deepOrange),
          ),
        ),
      );
    }

final pedidosActivos = ref.watch(
      pedidosActivosPorUsuarioProvider(user.uid),
    );


    final negocioState = ref.watch(negocioNotifierProvider);
    final categoriaSeleccionada = negocioState.categoriaFiltro;

    final negociosAsync =
        categoriaSeleccionada == "Todos"
            ? ref.watch(todosNegociosProvider)
            : ref.watch(negociosPorCategoriaProvider(categoriaSeleccionada));

 
        final bool hasLocation =
        user.ubicacion != null &&
        (user.ubicacion?.latitude != 0.0 || user.ubicacion?.longitude != 0.0);


    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: RefreshIndicator(
        onRefresh: () async {
          ref.refresh(todosNegociosProvider);
          ref.refresh(productosDisponiblesProvider);
        },
        child: CustomScrollView(
          slivers: [
            HomeClienteAppBar(user: user),

            SliverToBoxAdapter(
              child: Column(
                children: [
                  Hero(
                    tag: 'search-hero',
                    child: BuscadorWidget(
                      enabled: true,
                      onTap: () {
                        context.go('/cliente/buscar');
                      },
                    ),
                  ),

                  if (!hasLocation) const LocationPromptWidget(),

                  QuickActions(),
                  CategoriasChips(categoriaSeleccionada: categoriaSeleccionada),

                  PromocionesSection(),

                  // 🚚 Card de pedido activo
                  if (pedidosActivos.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Card(
                        color: Colors.orange.shade50,
                        elevation: 3,
                        child: ListTile(
                          leading: const Icon(
                            Icons.delivery_dining,
                            color: Colors.deepOrange,
                          ),
                          title: const Text("Pedido en curso"),
                          subtitle: Text(
                            "Estado: ${pedidosActivos.first.estado}",
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: () {
                            context.push(
                              "/cliente/seguimiento/${pedidosActivos.first.id}",
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  // 🏪 Sección negocios
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "🏪 Tiendas y restaurantes",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/cliente/buscar'),
                          child: const Text("Ver todas"),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

            ),

            // Lista de negocios
            negociosAsync.when(
              data: (negocios) {
                if (negocios.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyState(
                      message: "No hay negocios disponibles",
                      icon: Icons.store_outlined,
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final NegocioModel n = negocios[index];
                      return NegocioCard(negocio: n);
                    }, childCount: negocios.length),
                  ),
                );
              },
              loading:
                  () => const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              error:
                  (err, _) => const SliverToBoxAdapter(
                    child: ErrorState(message: "Error cargando negocios"),
                  ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  AutoDisposeStreamProvider<List<NegocioModel>> negociosPorCategoriaProvider(String categoriaSeleccionada) {
    return StreamProvider.autoDispose<List<NegocioModel>>((ref) {
      return ref.watch(negocioServiceProvider).getNegociosPorCategoria(categoriaSeleccionada);
    });
  }
}

 
