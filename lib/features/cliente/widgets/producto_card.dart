import 'package:appdelivery/models/carrito_model.dart';
import 'package:appdelivery/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/providers/carrito_provider.dart';
import 'package:appdelivery/providers/auth_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductoCard extends ConsumerStatefulWidget {
  final ProductoModel producto;

  const ProductoCard({super.key, required this.producto});

  @override
  ConsumerState<ProductoCard> createState() => _ProductoCardState();
}

class _ProductoCardState extends ConsumerState<ProductoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _rotationAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: 8.0,
      end: 16.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.05,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getTipoColor(String tipo) {
    final colors = {
      'bebida': const Color(0xFF4ECDC4),
      'comida': const Color(0xFFFF6B6B),
      'postre': const Color(0xFFFFD93D),
      'entrada': const Color(0xFF6BCF7F),
      'plato principal': const Color(0xFFFF7043),
      'snack': const Color(0xFF9C27B0),
      'otro': const Color(0xFF607D8B),
    };
    return colors[tipo.toLowerCase()] ?? const Color(0xFF42A5F5);
  }

  IconData _getTipoIcon(String tipo) {
    final icons = {
      'bebida': Icons.local_drink,
      'comida': Icons.restaurant,
      'postre': Icons.cake,
      'entrada': Icons.restaurant_menu,
      'plato principal': Icons.dinner_dining,
      'snack': Icons.fastfood,
      'otro': Icons.food_bank,
    };
    return icons[tipo.toLowerCase()] ?? Icons.restaurant;
  }

  void _agregarAlCarrito() {
    final carritoNotifier = ref.read(carritoProvider.notifier);

    final carritoItem = CarritoItem(
      productoId: widget.producto.id,
      nombre: widget.producto.nombre,
      precio: widget.producto.precioPromocional ?? widget.producto.precio,
      cantidad: 1,
      imagenUrl: widget.producto.imagenUrl,
      negocioId: widget.producto.negocioId,
    );

    carritoNotifier.agregarProducto(carritoItem);

    // Haptic feedback
    HapticFeedback.mediumImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${widget.producto.nombre} agregado al carrito'),
            ),
          ],
        ),
        backgroundColor: _getTipoColor(widget.producto.tipo),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: Colors.white,
          onPressed: () {
            carritoNotifier.removerProducto(widget.producto.id);
          },
        ),
      ),
    );
  }

  void _mostrarOpcionesCantidad() {
    final carrito = ref.read(carritoProvider);
    final carritoNotifier = ref.read(carritoProvider.notifier);
    final tipoColor = _getTipoColor(widget.producto.tipo);

    final itemEnCarrito = carrito.items.firstWhere(
      (item) => item.productoId == widget.producto.id,
      orElse: () => CarritoItem(
        productoId: widget.producto.id,
        nombre: widget.producto.nombre,
        precio: widget.producto.precio,
        cantidad: 0,
        negocioId: widget.producto.negocioId,
      ),
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _BottomSheetContent(
        producto: widget.producto,
        itemEnCarrito: itemEnCarrito,
        carritoNotifier: carritoNotifier,
        tipoColor: tipoColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = ref.watch(carritoProvider);
    ref.watch(authStateProvider);
    final theme = Theme.of(context);
    final tipoColor = _getTipoColor(widget.producto.tipo);
    final isDark = theme.brightness == Brightness.dark;

    final itemEnCarrito = carrito.items.where(
      (item) => item.productoId == widget.producto.id,
    ).isNotEmpty 
        ? carrito.items.firstWhere((item) => item.productoId == widget.producto.id)
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 400;
        final isSmall = constraints.maxWidth < 300;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value,
                child: Container(
                  margin: EdgeInsets.symmetric(
                    vertical: isCompact ? 6 : 8,
                    horizontal: isCompact ? 8 : 16,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
                    boxShadow: [
                      BoxShadow(
                        color: tipoColor.withAlpha(32),
                        spreadRadius: 0,
                        blurRadius: _elevationAnimation.value,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: isDark 
                            ? Colors.black.withAlpha(75)
                            : Colors.grey.withAlpha(25),
                        spreadRadius: 0,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
                      splashColor: tipoColor.withAlpha(25),
                      highlightColor: tipoColor.withAlpha(13),
                      onTap: () {
                        // Navegar al detalle del producto si existe la ruta
                        // context.push('/cliente/producto/${widget.producto.id}');
                      },
                      onTapDown: (_) {
                        setState(() => _isPressed = true);
                        _controller.forward();
                      },
                      onTapUp: (_) {
                        setState(() => _isPressed = false);
                        _controller.reverse();
                      },
                      onTapCancel: () {
                        setState(() => _isPressed = false);
                        _controller.reverse();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    const Color(0xFF2C2C2E),
                                    const Color(0xFF1C1C1E),
                                  ]
                                : [
                                    Colors.white,
                                    Colors.grey.shade50,
                                  ],
                          ),
                          border: Border.all(
                            color: isDark
                                ? tipoColor.withAlpha(51)
                                : tipoColor.withAlpha(26),
                            width: 1,
                          ),
                        ),
                        child: _buildCardContent(tipoColor, isCompact, isSmall, isDark, itemEnCarrito),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardContent(Color tipoColor, bool isCompact, bool isSmall, bool isDark, CarritoItem? itemEnCarrito) {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSection(tipoColor, isCompact, isSmall, ref), // Pasamos ref para usar el ConsumerWidget
          SizedBox(width: isCompact ? 12 : 16),
          Expanded(
            child: _buildInfoSection(tipoColor, isCompact, isSmall, isDark),
          ),
          _buildActionSection(tipoColor, isCompact, itemEnCarrito),
        ],
      ),
    );
  }

  Widget _buildImageSection(
    Color tipoColor,
    bool isCompact,
    bool isSmall,
    WidgetRef ref,
  ) {
    final size = isSmall ? 70.0 : (isCompact ? 80.0 : 90.0);

    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final userService = ref.read(userServiceProvider);

    return Hero(
      tag: 'producto-${widget.producto.id}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isCompact ? 12 : 16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tipoColor.withOpacity(0.8), tipoColor],
          ),
          boxShadow: [
            BoxShadow(
              color: tipoColor.withOpacity(0.3),
              spreadRadius: 0,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isCompact ? 12 : 16),
          child:
              widget.producto.imagenUrl != null
                  ? Stack(
                    fit: StackFit.expand,
                    children: [
                      // Imagen
                      CachedNetworkImage(
                        imageUrl: widget.producto.imagenUrl!,
                        fit: BoxFit.cover,
                        placeholder:
                            (context, url) =>
                                _buildImagePlaceholder(tipoColor, isCompact),
                        errorWidget:
                            (context, url, error) =>
                                _buildImagePlaceholder(tipoColor, isCompact),
                      ),

                      // Degradado
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              tipoColor.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),

                      // Botón de favorito
                      if (user != null)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: StreamBuilder<UserModel>(
                            stream: userService.streamUserProfile(user.uid),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const SizedBox();
                              }

                              final userModel = snapshot.data!;
                              final isFav = userModel.favoritosProductos
                                  .contains(widget.producto.id);

                              return GestureDetector(
                                onTap: () async {
                                  await userService.toggleProductoFavorito(
                                    user.uid,
                                    widget.producto.id,
                                  );
                                },
                                child: CircleAvatar(
                                  radius: isSmall ? 12 : 14,
                                  backgroundColor: Colors.black54,
                                  child: Icon(
                                    isFav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color:
                                        isFav ? Colors.redAccent : Colors.white,
                                    size: isSmall ? 16 : 18,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  )
                  : _buildImagePlaceholder(tipoColor, isCompact),
        ),
      ),
    );
  }



  Widget _buildImagePlaceholder(Color tipoColor, bool isCompact) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tipoColor.withOpacity(0.8),
            tipoColor,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _getTipoIcon(widget.producto.tipo),
          color: Colors.white,
          size: isCompact ? 28 : 32,
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    Color tipoColor,
    bool isCompact,
    bool isSmall,
    bool isDark,
  ) {
    final theme = Theme.of(context);

    final hasPromotionalPrice =
        widget.producto.precioPromocional != null &&
        widget.producto.precioPromocional! < widget.producto.precio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Nombre del producto
        Text(
          widget.producto.nombre,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: isSmall ? 14 : (isCompact ? 15 : 16),
            color: isDark ? Colors.white : Colors.grey[800],
            letterSpacing: 0.2,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        SizedBox(height: isCompact ? 4 : 6),

        // Descripción
        Text(
          widget.producto.descripcion,
          style: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.grey[600],
            fontSize: isSmall ? 11 : (isCompact ? 12 : 13),
            height: 1.3,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        SizedBox(height: isCompact ? 6 : 8),

        // Fila principal: Chip de tipo y precios
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Chip de tipo (sin cambios)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 8 : 10,
                vertical: isCompact ? 3 : 4,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tipoColor.withOpacity(0.15),
                    tipoColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: tipoColor.withOpacity(0.3),
                  width: 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    // Asume que tienes esta función
                    // _getTipoIcon(widget.producto.tipo),
                    Icons.restaurant_menu, // Reemplazar con la función real
                    size: isCompact ? 10 : 12,
                    color: tipoColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.producto.tipo.toUpperCase(),
                    style: TextStyle(
                      fontSize: isSmall ? 9 : (isCompact ? 10 : 11),
                      color: tipoColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            // 💡 Columna para los precios
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Precio normal (tachado si hay oferta)
                if (hasPromotionalPrice)
                  Text(
                    'Bs. ${widget.producto.precio.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: isSmall ? 11 : (isCompact ? 12 : 13),
                      color: Colors.grey[500],
                      decoration: TextDecoration.lineThrough,
                      decorationThickness: 2,
                      decorationColor: Colors.grey[500],
                    ),
                  ),

                // Precio actual (promocional o normal)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 8 : 10,
                    vertical: isCompact ? 4 : 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.green.withOpacity(0.15),
                        Colors.green.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    'Bs. ${(hasPromotionalPrice ? widget.producto.precioPromocional! : widget.producto.precio).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isSmall ? 13 : (isCompact ? 14 : 15),
                      color: Colors.green[700],
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

   

  Widget _buildActionSection(Color tipoColor, bool isCompact, CarritoItem? itemEnCarrito) {
    final isEnCarrito = itemEnCarrito != null;

    return Column(
      children: [
        if (isEnCarrito) ...[
          // Contador de cantidad
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tipoColor.withOpacity(0.15),
                  tipoColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: tipoColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Botón incrementar
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ref.read(carritoProvider.notifier).incrementarCantidad(widget.producto.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.add,
                      size: isCompact ? 16 : 18,
                      color: tipoColor,
                    ),
                  ),
                ),
                
                // Cantidad
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Text(
                    '${itemEnCarrito.cantidad}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isCompact ? 14 : 16,
                      color: tipoColor,
                    ),
                  ),
                ),
                
                // Botón decrementar
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (itemEnCarrito.cantidad > 1) {
                      ref.read(carritoProvider.notifier).decrementarCantidad(widget.producto.id);
                    } else {
                      ref.read(carritoProvider.notifier).removerProducto(widget.producto.id);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      itemEnCarrito.cantidad > 1 ? Icons.remove : Icons.delete_outline,
                      size: isCompact ? 16 : 18,
                      color: itemEnCarrito.cantidad > 1 ? tipoColor : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Botón de opciones
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              _mostrarOpcionesCantidad();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey.withOpacity(0.15),
                    Colors.grey.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.more_vert,
                size: isCompact ? 16 : 18,
                color: Colors.grey[600],
              ),
            ),
          ),
        ] else ...[
          // Botón agregar al carrito
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              _agregarAlCarrito();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(isCompact ? 10 : 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isPressed
                      ? [
                          tipoColor.withOpacity(0.8),
                          tipoColor.withOpacity(0.6),
                        ]
                      : [
                          tipoColor.withOpacity(0.15),
                          tipoColor.withOpacity(0.1),
                        ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: tipoColor.withOpacity(_isPressed ? 0.6 : 0.3),
                  width: 1,
                ),
                boxShadow: _isPressed
                    ? []
                    : [
                        BoxShadow(
                          color: tipoColor.withOpacity(0.2),
                          spreadRadius: 0,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Icon(
                Icons.add_shopping_cart,
                size: isCompact ? 18 : 20,
                color: _isPressed ? Colors.white : tipoColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BottomSheetContent extends ConsumerStatefulWidget {
  final ProductoModel producto;
  final CarritoItem itemEnCarrito;
  final dynamic carritoNotifier;
  final Color tipoColor;

  const _BottomSheetContent({
    required this.producto,
    required this.itemEnCarrito,
    required this.carritoNotifier,
    required this.tipoColor,
  });

  @override
  ConsumerState<_BottomSheetContent> createState() => _BottomSheetContentState();
}

// ... (código anterior se mantiene igual)

class _BottomSheetContentState extends ConsumerState<_BottomSheetContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final carrito = ref.watch(carritoProvider);
    final currentItem = carrito.items.firstWhere(
      (item) => item.productoId == widget.producto.id,
      orElse: () => widget.itemEnCarrito,
    );

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            _slideAnimation.value * MediaQuery.of(context).size.height * 0.5,
          ),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Imagen del producto
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            widget.tipoColor.withOpacity(0.8),
                            widget.tipoColor,
                          ],
                        ),
                      ),
                      child:
                          widget.producto.imagenUrl != null
                              ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: widget.producto.imagenUrl!,
                                  fit: BoxFit.cover,
                                  placeholder:
                                      (context, url) => Center(
                                        child: Icon(
                                          Icons.fastfood,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                      ),
                                  errorWidget:
                                      (context, url, error) => Center(
                                        child: Icon(
                                          Icons.fastfood,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                      ),
                                ),
                              )
                              : Center(
                                child: Icon(
                                  Icons.fastfood,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                    ),

                    const SizedBox(height: 16),

                    // Nombre del producto
                    Text(
                      widget.producto.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Precio
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.withOpacity(0.15),
                            Colors.green.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Bs. ${widget.producto.precio.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Controles de cantidad
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            widget.tipoColor.withOpacity(0.1),
                            widget.tipoColor.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: widget.tipoColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          GestureDetector(
                            onTap:
                                currentItem.cantidad > 1
                                    ? () {
                                      HapticFeedback.lightImpact();
                                      widget.carritoNotifier
                                          .decrementarCantidad(
                                            widget.producto.id,
                                          );
                                    }
                                    : null,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    currentItem.cantidad > 1
                                        ? widget.tipoColor.withOpacity(0.1)
                                        : Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.remove,
                                color:
                                    currentItem.cantidad > 1
                                        ? widget.tipoColor
                                        : Colors.grey,
                                size: 24,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: widget.tipoColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${currentItem.cantidad}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: widget.tipoColor,
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              widget.carritoNotifier.incrementarCantidad(
                                widget.producto.id,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: widget.tipoColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.add,
                                color: widget.tipoColor,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Subtotal
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Bs. ${(widget.producto.precio * currentItem.cantidad).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Botones de acción
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              widget.carritoNotifier.removerProducto(
                                widget.producto.id,
                              );
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(
                                color: Colors.red.withOpacity(0.5),
                              ),
                            ),
                            child: const Text(
                              'Eliminar',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.tipoColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Listo'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Asegúrate de que el modelo ProductoModel tenga el campo 'tipo'
// Si no lo tiene, puedes agregarlo o modificar las funciones _getTipoColor y _getTipoIcon
