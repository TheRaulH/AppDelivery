import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/features/cliente/widgets/buscador_widget.dart';
import 'package:appdelivery/features/cliente/widgets/negocio_card.dart';
import 'package:appdelivery/features/cliente/widgets/producto_card.dart';
import 'package:appdelivery/models/negocio_model.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:appdelivery/providers/producto_provider.dart';
import 'package:appdelivery/core/constants.dart';

class BuscarScreen extends ConsumerStatefulWidget {
  const BuscarScreen({super.key});

  @override
  ConsumerState<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends ConsumerState<BuscarScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _categoryScrollController = ScrollController();

  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  int _selectedTab = 0; // 0: Negocios, 1: Productos

  late AnimationController _tabAnimationController;
  late AnimationController _categoryAnimationController;
  late Animation<double> _tabSlideAnimation;
  late Animation<double> _fadeAnimation;

  List<String> get _categories {
    if (_selectedTab == 0) {
      return ['Todos', ...kCategoriasNegocio];
    } else {
      return ['Todos', ...kProductTypes];
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _setupAnimations();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _setupAnimations() {
    _tabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _categoryAnimationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _tabSlideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _tabAnimationController, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _categoryAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _tabAnimationController.forward();
    _categoryAnimationController.forward();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _categoryScrollController.dispose();
    _tabAnimationController.dispose();
    _categoryAnimationController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase().trim();
    });
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });

    _categoryAnimationController.reset();
    _categoryAnimationController.forward();
  }

  void _onTabChanged(int index) {
    if (_selectedTab != index) {
      setState(() {
        _selectedTab = index;
        _selectedCategory = 'Todos';
      });

      _tabAnimationController.reset();
      _tabAnimationController.forward();
      _categoryAnimationController.reset();
      _categoryAnimationController.forward();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final negociosAsync = ref.watch(todosNegociosProvider);
    final productosAsync = ref.watch(productosDisponiblesProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        toolbarHeight: 90,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.primaryColor.withOpacity(0.1),
                theme.primaryColor.withOpacity(0.05),
              ],
            ),
          ),
        ),
        title: Hero(
          tag: 'search-hero',
          child: Material(
            color: Colors.transparent,
            child: BuscadorWidget(
              enabled: true,
              controller: _searchController,
              focusNode: _searchFocusNode,
              onClear: _clearSearch,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          _buildAnimatedTabs(theme),
          _buildCategorySelector(theme),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedBuilder(
              animation: _tabSlideAnimation,
              child: _buildSearchResults(negociosAsync, productosAsync),
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 20 * (1 - _tabSlideAnimation.value)),
                  child: Opacity(
                    opacity: _tabSlideAnimation.value,
                    child: child,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedTabs(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _onTabChanged(0),
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color:
                          _selectedTab == 0
                              ? theme.primaryColor
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow:
                          _selectedTab == 0
                              ? [
                                BoxShadow(
                                  color: theme.primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                              : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.store,
                          size: 18,
                          color:
                              _selectedTab == 0
                                  ? Colors.white
                                  : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Negocios',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color:
                                _selectedTab == 0
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _onTabChanged(1),
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color:
                          _selectedTab == 1
                              ? theme.primaryColor
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow:
                          _selectedTab == 1
                              ? [
                                BoxShadow(
                                  color: theme.primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                              : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 18,
                          color:
                              _selectedTab == 1
                                  ? Colors.white
                                  : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Productos',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color:
                                _selectedTab == 1
                                    ? Colors.white
                                    : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(ThemeData theme) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SizedBox(
        height: 50,
        child: ListView.builder(
          controller: _categoryScrollController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            final isSelected = _selectedCategory == category;

            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: FilterChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color:
                          isSelected
                              ? Colors.white
                              : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) => _selectCategory(category),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(
                    0.3,
                  ),
                  selectedColor: theme.primaryColor,
                  checkmarkColor: Colors.white,
                  elevation: isSelected ? 4 : 0,
                  shadowColor: theme.primaryColor.withOpacity(0.3),
                  side: BorderSide(
                    color:
                        isSelected
                            ? theme.primaryColor
                            : theme.colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchResults(
    AsyncValue<List<NegocioModel>> negociosAsync,
    AsyncValue<List<ProductoModel>> productosAsync,
  ) {
    // 💡 Lógica corregida: solo muestra el estado vacío si la búsqueda es nula
    if (_searchQuery.isEmpty &&
        _selectedCategory == 'Todos' &&
        _selectedTab == 0) {
      return negociosAsync.when(
        data: (negocios) => _buildNegociosResults(negocios),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(error.toString()),
      );
    } else if (_searchQuery.isEmpty &&
        _selectedCategory == 'Todos' &&
        _selectedTab == 1) {
      return productosAsync.when(
        data: (productos) => _buildProductosResults(productos),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(error.toString()),
      );
    }

    // Lógica original para mostrar los resultados filtrados
    if (_selectedTab == 0) {
      return negociosAsync.when(
        data: (negocios) => _buildNegociosResults(negocios),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(error.toString()),
      );
    } else {
      return productosAsync.when(
        data: (productos) => _buildProductosResults(productos),
        loading: () => _buildLoadingState(),
        error: (error, stackTrace) => _buildErrorState(error.toString()),
      );
    }
  }

  Widget _buildNegociosResults(List<NegocioModel> negocios) {
    final filteredNegocios =
        negocios.where((negocio) {
          final matchesSearch =
              _searchQuery.isEmpty ||
              negocio.nombreNegocio.toLowerCase().contains(_searchQuery) ||
              negocio.descripcion.toLowerCase().contains(_searchQuery) ||
              negocio.categoria.toLowerCase().contains(_searchQuery);

          final matchesCategory =
              _selectedCategory == 'Todos' ||
              negocio.categoria.toLowerCase() ==
                  _selectedCategory.toLowerCase();

          return matchesSearch && matchesCategory;
        }).toList();

    if (filteredNegocios.isEmpty) {
      return _buildEmptyState(
        'Sin negocios',
        'No encontramos negocios con estos criterios',
        Icons.store_mall_directory_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredNegocios.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NegocioCard(negocio: filteredNegocios[index]),
        );
      },
    );
  }

  Widget _buildProductosResults(List<ProductoModel> productos) {
    final filteredProductos =
        productos.where((producto) {
          final matchesSearch =
              _searchQuery.isEmpty ||
              producto.nombre.toLowerCase().contains(_searchQuery) ||
              producto.descripcion.toLowerCase().contains(_searchQuery) ||
              (producto.etiquetas?.any(
                    (tag) => tag.toLowerCase().contains(_searchQuery),
                  ) ??
                  false);

          final matchesCategory =
              _selectedCategory == 'Todos' ||
              producto.tipo.toLowerCase() == _selectedCategory.toLowerCase();

          return matchesSearch && matchesCategory && producto.disponible;
        }).toList();

    if (filteredProductos.isEmpty) {
      return _buildEmptyState(
        'Sin productos',
        'No encontramos productos con estos criterios',
        Icons.restaurant_menu_outlined,
      );
    }

    // 💡 Usar ListView.builder para ocupar todo el ancho
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      itemCount: filteredProductos.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ProductoCard(producto: filteredProductos[index]),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Buscando...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withOpacity(0.1), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ups, algo salió mal',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(todosNegociosProvider);
                ref.invalidate(productosDisponiblesProvider);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(
                icon,
                size: 64,
                color: theme.primaryColor.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
