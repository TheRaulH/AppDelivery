import 'package:appdelivery/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:appdelivery/models/producto_model.dart';

class ProductosVendedor extends ConsumerStatefulWidget {
  const ProductosVendedor({super.key});

  @override
  ConsumerState<ProductosVendedor> createState() => _ProductosVendedorState();
}

class _ProductosVendedorState extends ConsumerState<ProductosVendedor> {
  bool _mostrarSoloDisponibles = false;
  final List<String> _tiposproducto = kProductTypes;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    // 🔹 Inicializamos cuando el widget esté montado
    Future.microtask(() {
      final authState = ref.read(authStateProvider);
      if (authState.user != null) {
        ref
            .read(negocioNotifierProvider.notifier)
            .obtenerNegocioPorOwnerID(authState.user!.uid);
      }
      setState(() => _hasInitialized = true);
    });
  }

  Future<void> _refreshData() async {
    final authState = ref.read(authStateProvider);
    if (authState.user != null) {
      await ref
          .read(negocioNotifierProvider.notifier)
          .obtenerNegocioPorOwnerID(authState.user!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final negocioState = ref.watch(negocioNotifierProvider);
    final authState = ref.watch(authStateProvider);

    // 🔹 Usuario no logueado
    if (authState.user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mis Productos'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_circle, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Debes iniciar sesión para continuar'),
            ],
          ),
        ),
      );
    }

    // 🔹 Cargando negocio
    if (!_hasInitialized || negocioState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mis Productos'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando productos...'),
            ],
          ),
        ),
      );
    }

    // 🔹 Usuario no tiene negocio
    if (negocioState.negocioSeleccionado == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mis Productos'),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.store_mall_directory,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'No tienes un negocio registrado',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'Debes crear un negocio antes de agregar productos',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _refreshData,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // 🔹 Productos filtrados - USAMOS productosDelNegocio del provider
    final productos =
        _mostrarSoloDisponibles
            ? negocioState.productosDelNegocio
                .where((p) => p.disponible)
                .toList()
            : negocioState.productosDelNegocio;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Productos'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'filtro') {
                setState(() {
                  _mostrarSoloDisponibles = !_mostrarSoloDisponibles;
                });
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'filtro',
                    child: Row(
                      children: [
                        Icon(
                          _mostrarSoloDisponibles
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _mostrarSoloDisponibles
                              ? 'Mostrar todos'
                              : 'Solo disponibles',
                        ),
                      ],
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Column(
          children: [
            // 🔹 Cabecera con datos del negocio del usuario
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.orange[50],
              child: Row(
                children: [
                  const Icon(Icons.store, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          negocioState.negocioSeleccionado!.nombreNegocio,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          negocioState.negocioSeleccionado!.direccion,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_mostrarSoloDisponibles)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.blue[50],
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 8),
                    const Text('Mostrando solo productos disponibles'),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _mostrarSoloDisponibles = false;
                        });
                      },
                      child: const Text('Ver todos'),
                    ),
                  ],
                ),
              ),

            Expanded(
              child:
                  productos.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _mostrarSoloDisponibles
                                  ? 'No hay productos disponibles'
                                  : 'No tienes productos registrados',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Agrega productos para comenzar a vender',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => _mostrarDialogoProducto(context),
                              icon: const Icon(Icons.add),
                              label: const Text('Agregar Producto'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: productos.length,
                        itemBuilder: (context, index) {
                          final producto = productos[index];
                          return _buildProductoCard(producto);
                        },
                      ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          productos.isNotEmpty
              ? FloatingActionButton(
                onPressed: () => _mostrarDialogoProducto(context),
                backgroundColor: Colors.orange,
                child: const Icon(Icons.add, color: Colors.white),
              )
              : null,
    );
  }

  Widget _buildProductoCard(ProductoModel producto) {
    final tienePromocion = producto.precioPromocional != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      producto.imagenUrl != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              producto.imagenUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.fastfood, size: 30);
                              },
                            ),
                          )
                          : const Icon(Icons.fastfood, size: 30),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (producto.descripcion.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          producto.descripcion,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),

                      // Precios
                      if (tienePromocion) ...[
                        Row(
                          children: [
                            Text(
                              'Bs. ${producto.precioPromocional!.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Bs. ${producto.precio.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${_calcularPorcentajeDescuento(producto.precio, producto.precioPromocional!)}% OFF',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ] else ...[
                        Text(
                          'Bs. ${producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],

                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              producto.tipo,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (tienePromocion) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'PROMO',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                Column(
                  children: [
                    Switch(
                      value: producto.disponible,
                      onChanged: (value) async {
                        try {
                          // 🔹 ACTUALIZAR usando el método del provider de negocio
                          final updatedProducto = producto.copyWith(
                            disponible: value,
                          );
                          await _actualizarProducto(updatedProducto);
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      activeColor: Colors.green,
                    ),
                    Text(
                      producto.disponible ? 'Disponible' : 'No disponible',
                      style: TextStyle(
                        fontSize: 12,
                        color: producto.disponible ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed:
                      () =>
                          _mostrarDialogoProducto(context, producto: producto),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Editar'),
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _eliminarProducto(producto),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Eliminar'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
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

  void _mostrarDialogoProducto(
    BuildContext context, {
    ProductoModel? producto,
  }) {
    final nombreController = TextEditingController(
      text: producto?.nombre ?? '',
    );
    final descripcionController = TextEditingController(
      text: producto?.descripcion ?? '',
    );
    final precioController = TextEditingController(
      text: producto?.precio.toString() ?? '',
    );
    final precioPromocionalController = TextEditingController(
      text: producto?.precioPromocional?.toString() ?? '',
    );
    String tipoSeleccionado = producto?.tipo ?? _tiposproducto[0];
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: Text(
                  producto == null ? 'Agregar Producto' : 'Editar Producto',
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nombreController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre del producto',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.fastfood),
                          ),
                          validator:
                              (value) =>
                                  value?.trim().isEmpty == true
                                      ? 'Ingresa el nombre'
                                      : null,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: descripcionController,
                          decoration: const InputDecoration(
                            labelText: 'Descripción (opcional)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.description),
                          ),
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: precioController,
                          decoration: const InputDecoration(
                            labelText: 'Precio regular',
                            border: OutlineInputBorder(),
                            prefixText: 'Bs. ',
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value?.trim().isEmpty == true) {
                              return 'Ingresa el precio';
                            }
                            final precio = double.tryParse(value!);
                            if (precio == null || precio <= 0) {
                              return 'Precio debe ser mayor a 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: precioPromocionalController,
                          decoration: const InputDecoration(
                            labelText: 'Precio promocional (opcional)',
                            border: OutlineInputBorder(),
                            prefixText: 'Bs. ',
                            prefixIcon: Icon(Icons.local_offer),
                            hintText: 'Dejar vacío si no hay promoción',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value?.trim().isNotEmpty == true) {
                              final precioPromo = double.tryParse(value!);
                              if (precioPromo == null || precioPromo <= 0) {
                                return 'Precio promocional debe ser mayor a 0';
                              }

                              final precioRegular = double.tryParse(
                                precioController.text,
                              );
                              if (precioRegular != null &&
                                  precioPromo >= precioRegular) {
                                return 'El precio promocional debe ser menor al regular';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          value: tipoSeleccionado,
                          decoration: const InputDecoration(
                            labelText: 'Tipo',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.category),
                          ),
                          items:
                              _tiposproducto.map((String tipo) {
                                return DropdownMenuItem<String>(
                                  value: tipo,
                                  child: Text(tipo),
                                );
                              }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              tipoSeleccionado = newValue!;
                            });
                          },
                          validator:
                              (value) =>
                                  value == null ? 'Selecciona un tipo' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed:
                        () => _guardarProducto(
                          context,
                          formKey,
                          nombreController.text.trim(),
                          descripcionController.text.trim(),
                          precioController.text.trim(),
                          precioPromocionalController.text.trim(),
                          tipoSeleccionado,
                          producto,
                        ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(producto == null ? 'Agregar' : 'Actualizar'),
                  ),
                ],
              );
            },
          ),
    );
  }

  Future<void> _actualizarProducto(ProductoModel producto) async {
    try {
      // 🔹 ACTUALIZAR usando el servicio de negocio
      final negocioService = ref.read(negocioServiceProvider);
      await negocioService.actualizarProducto(producto);

      // 🔹 Recargar los datos del negocio para actualizar la lista
      await _refreshData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Producto actualizado'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _guardarProducto(
    BuildContext context,
    GlobalKey<FormState> formKey,
    String nombre,
    String descripcion,
    String precio,
    String precioPromocional,
    String tipo,
    ProductoModel? productoExistente,
  ) async {
    if (!formKey.currentState!.validate()) return;

    final negocioState = ref.read(negocioNotifierProvider);
    if (negocioState.negocioSeleccionado == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debes configurar tu negocio primero'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final nuevoProducto = ProductoModel(
      id: productoExistente?.id ?? '',
      nombre: nombre,
      descripcion: descripcion,
      precio: double.parse(precio),
      tipo: tipo,
      negocioId: negocioState.negocioSeleccionado!.id,
      disponible: productoExistente?.disponible ?? true,
      creado: productoExistente?.creado ?? DateTime.now(),
      imagenUrl: productoExistente?.imagenUrl,
      stock: productoExistente?.stock,
      etiquetas: productoExistente?.etiquetas,
      precioPromocional:
          precioPromocional.isNotEmpty ? double.parse(precioPromocional) : null,
    );

    try {
      final negocioService = ref.read(negocioServiceProvider);

      if (productoExistente == null) {
        await negocioService.crearProducto(nuevoProducto);
      } else {
        await negocioService.actualizarProducto(nuevoProducto);
      }

      // 🔹 Recargar los datos del negocio
      await _refreshData();

      if (!context.mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            productoExistente == null
                ? '¡Producto agregado exitosamente!'
                : '¡Producto actualizado exitosamente!',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _eliminarProducto(ProductoModel producto) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Eliminar Producto'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '¿Estás seguro de que deseas eliminar este producto?',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.fastfood, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Bs. ${producto.precio.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Esta acción no se puede deshacer.',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  try {
                    final negocioService = ref.read(negocioServiceProvider);
                    await negocioService.eliminarProducto(producto.id);

                    // 🔹 Recargar los datos del negocio
                    await _refreshData();

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Producto eliminado exitosamente'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error al eliminar: $e'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Eliminar'),
              ),
            ],
          ),
    );
  }
}
