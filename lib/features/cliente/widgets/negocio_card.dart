import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:appdelivery/models/negocio_model.dart';

class NegocioCard extends StatefulWidget {
  final NegocioModel negocio;

  const NegocioCard({super.key, required this.negocio});

  @override
  State<NegocioCard> createState() => _NegocioCardState();
}

class _NegocioCardState extends State<NegocioCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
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
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _elevationAnimation = Tween<double>(
      begin: 8.0,
      end: 16.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String categoria) {
    final colors = {
      'restaurante': const Color(0xFFFF6B6B),
      'comida': const Color(0xFF4ECDC4),
      'tienda': const Color(0xFF45B7D1),
      'farmacia': const Color(0xFF96CEB4),
      'servicio': const Color(0xFFFECA57),
      'belleza': const Color(0xFFFF9FF3),
      'tecnología': const Color(0xFF54A0FF),
      'pizzería': const Color(0xFFFF6B6B),
      'hamburguesería': const Color(0xFFFF6B6B),
      'sushi': const Color(0xFFFF6B6B),
      'mexicana': const Color(0xFFFF6B6B),
      'china': const Color(0xFFFF6B6B),
      'italiana': const Color(0xFFFF6B6B),
      'comida rápida': const Color(0xFFFF6B6B),
      'cafetería': const Color(0xFFFF6B6B),
      'panadería': const Color(0xFFFF6B6B),
      'pastelería': const Color(0xFFFF6B6B),
      'mariscos': const Color(0xFFFF6B6B),
      'carnes': const Color(0xFFFF6B6B),
      'vegetariano': const Color(0xFFFF6B6B),
      'postres': const Color(0xFFFF6B6B),
      'bebidas': const Color(0xFFFF6B6B),
      'supermercado': const Color(0xFFFF6B6B),
      'tienda de conveniencia': const Color(0xFFFF6B6B),
      'floristería': const Color(0xFFFF6B6B),
      'librería': const Color(0xFFFF6B6B),
      'otros': const Color(0xFFFF6B6B),
    };
    return colors[categoria.toLowerCase()] ?? const Color(0xFFFF7043);
  }

  IconData _getCategoryIcon(String categoria) {
    final icons = {
      'restaurante': Icons.restaurant,
      'comida': Icons.fastfood,
      'tienda': Icons.store,
      'farmacia': Icons.local_pharmacy,
      'servicio': Icons.build,
      'belleza': Icons.face_retouching_natural,
      'tecnología': Icons.devices, 
      'pizzería': Icons.local_pizza,
      'hamburguesería': Icons.fastfood,
      'sushi': Icons.rice_bowl,
      'mexicana': Icons.flag,
      'china': Icons.flag,
      'italiana': Icons.flag,
      'comida rápida': Icons.fastfood,
      'cafetería': Icons.local_cafe,
      'panadería': Icons.bakery_dining,
      'pastelería': Icons.cake,
      'mariscos': Icons.set_meal,
      'carnes': Icons.restaurant_menu,
      'vegetariano': Icons.eco,
      'postres': Icons.cake,
      'bebidas': Icons.local_drink,
      'supermercado': Icons.local_grocery_store,
       'tienda de conveniencia': Icons.store,
      'floristería': Icons.local_florist,
      'librería': Icons.local_library,
      'otros': Icons.business,
    };
    return icons[categoria.toLowerCase()] ?? Icons.business;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = _getCategoryColor(widget.negocio.categoria);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive breakpoints
        final isCompact = constraints.maxWidth < 400;
        final isSmall = constraints.maxWidth < 300;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                margin: EdgeInsets.only(
                  bottom: isCompact ? 8 : 16,
                  left: 4,
                  right: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
                  boxShadow: [
                    BoxShadow(
                      color: categoryColor.withOpacity(0.15),
                      spreadRadius: 0,
                      blurRadius: _elevationAnimation.value,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color:
                          isDark
                              ? Colors.black.withOpacity(0.3)
                              : Colors.grey.withOpacity(0.1),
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
                    splashColor: categoryColor.withOpacity(0.1),
                    highlightColor: categoryColor.withOpacity(0.05),
                    onTap:
                        () => context.push(
                          '/cliente/negocio/${widget.negocio.id}',
                        ),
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
                        borderRadius: BorderRadius.circular(
                          isCompact ? 16 : 20,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors:
                              isDark
                                  ? [
                                    const Color(0xFF2C2C2E),
                                    const Color(0xFF1C1C1E),
                                  ]
                                  : [Colors.white, Colors.grey.shade50],
                        ),
                        border: Border.all(
                          color:
                              isDark
                                  ? categoryColor.withOpacity(0.2)
                                  : categoryColor.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: _buildCardContent(
                        context,
                        categoryColor,
                        isCompact,
                        isSmall,
                        isDark,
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

  Widget _buildCardContent(
    BuildContext context,
    Color categoryColor,
    bool isCompact,
    bool isSmall,
    bool isDark,
  ) {
    return Padding(
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSection(categoryColor, isCompact, isSmall),
          SizedBox(width: isCompact ? 12 : 16),
          Expanded(
            child: _buildInfoSection(
              context,
              categoryColor,
              isCompact,
              isSmall,
              isDark,
            ),
          ),
          _buildActionButton(categoryColor, isCompact),
        ],
      ),
    );
  }

  Widget _buildImageSection(Color categoryColor, bool isCompact, bool isSmall) {
    final size = isSmall ? 60.0 : (isCompact ? 70.0 : 80.0);

    return Hero(
      tag: 'negocio-${widget.negocio.id}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isCompact ? 12 : 16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [categoryColor.withOpacity(0.8), categoryColor],
          ),
          boxShadow: [
            BoxShadow(
              color: categoryColor.withOpacity(0.3),
              spreadRadius: 0,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isCompact ? 12 : 16),
          child:
              widget.negocio.fotoUrl != null
                  ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.negocio.fotoUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return _buildImagePlaceholder(
                            categoryColor,
                            isCompact,
                          );
                        },
                        errorBuilder:
                            (context, error, stackTrace) =>
                                _buildImagePlaceholder(
                                  categoryColor,
                                  isCompact,
                                ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              categoryColor.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                  : _buildImagePlaceholder(categoryColor, isCompact),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(Color categoryColor, bool isCompact) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [categoryColor.withOpacity(0.8), categoryColor],
        ),
      ),
      child: Center(
        child: Icon(
          _getCategoryIcon(widget.negocio.categoria),
          color: Colors.white,
          size: isCompact ? 24 : 28,
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context,
    Color categoryColor,
    bool isCompact,
    bool isSmall,
    bool isDark,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Nombre del negocio
        Text(
          widget.negocio.nombreNegocio,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: isSmall ? 14 : (isCompact ? 15 : 16),
            color: isDark ? Colors.white : Colors.grey[800],
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        SizedBox(height: isCompact ? 4 : 6),

        // Chip de categoría con animación
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 8 : 10,
            vertical: isCompact ? 3 : 4,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                categoryColor.withOpacity(0.15),
                categoryColor.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: categoryColor.withOpacity(0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(widget.negocio.categoria),
                size: isCompact ? 10 : 12,
                color: categoryColor,
              ),
              const SizedBox(width: 4),
              Text(
                widget.negocio.categoria.toUpperCase(),
                style: TextStyle(
                  fontSize: isSmall ? 9 : (isCompact ? 10 : 11),
                  color: categoryColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: isCompact ? 6 : 8),

        // Información de contacto con iconos mejorados
        _buildContactInfo(categoryColor, isCompact, isSmall, isDark),
      ],
    );
  }

  Widget _buildContactInfo(
    Color categoryColor,
    bool isCompact,
    bool isSmall,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dirección
        _buildInfoRow(
          Icons.location_on_outlined,
          widget.negocio.direccion,
          categoryColor,
          isCompact,
          isSmall,
          isDark,
        ),

        if (widget.negocio.telefono != null &&
            widget.negocio.telefono!.isNotEmpty) ...[
          SizedBox(height: isCompact ? 2 : 3),
          _buildInfoRow(
            Icons.phone_outlined,
            widget.negocio.telefono!,
            categoryColor,
            isCompact,
            isSmall,
            isDark,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String text,
    Color categoryColor,
    bool isCompact,
    bool isSmall,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: categoryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, size: isCompact ? 12 : 14, color: categoryColor),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isSmall ? 10 : (isCompact ? 11 : 12),
              color: isDark ? Colors.grey[300] : Colors.grey[600],
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(Color categoryColor, bool isCompact) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(isCompact ? 8 : 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              _isPressed
                  ? [
                    categoryColor.withOpacity(0.3),
                    categoryColor.withOpacity(0.2),
                  ]
                  : [
                    categoryColor.withOpacity(0.15),
                    categoryColor.withOpacity(0.1),
                  ],
        ),
        borderRadius: BorderRadius.circular(isCompact ? 8 : 10),
        border: Border.all(
          color: categoryColor.withOpacity(_isPressed ? 0.4 : 0.2),
          width: 1,
        ),
        boxShadow:
            _isPressed
                ? []
                : [
                  BoxShadow(
                    color: categoryColor.withOpacity(0.2),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
      ),
      child: Icon(
        Icons.arrow_forward_ios_rounded,
        size: isCompact ? 14 : 16,
        color: categoryColor,
      ),
    );
  }
}
