import 'package:appdelivery/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:appdelivery/providers/negocio_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Widget de categorías en formato Chips dinámicos
class CategoriasChips extends ConsumerWidget {
  final String categoriaSeleccionada;

  const CategoriasChips({super.key, required this.categoriaSeleccionada});

  /// Map opcional de iconos por categoría usando FontAwesome
  IconData _getIconForCategory(String categoria) {
    switch (categoria) {
      case 'Restaurante':
        return FontAwesomeIcons.utensils;
      case 'Pizzería':
        return FontAwesomeIcons.pizzaSlice;
      case 'Hamburguesería':
        return FontAwesomeIcons.burger;
      case 'Sushi':
        return FontAwesomeIcons.fish;
      case 'Mexicana':
        return FontAwesomeIcons.pepperHot;
      case 'China':
        return FontAwesomeIcons.bowlRice;
      case 'Italiana':
        return FontAwesomeIcons.pizzaSlice;
      case 'Comida Rápida':
        return FontAwesomeIcons.burger;
      case 'Cafetería':
        return FontAwesomeIcons.mugHot;
      case 'Panadería':
        return FontAwesomeIcons.breadSlice;
      case 'Pastelería':
        return FontAwesomeIcons.cakeCandles;
      case 'Mariscos':
        return FontAwesomeIcons.shrimp;
      case 'Carnes':
        return FontAwesomeIcons.drumstickBite;
      case 'Vegetariano':
        return FontAwesomeIcons.carrot;
      case 'Postres':
        return FontAwesomeIcons.iceCream;
      case 'Bebidas':
        return FontAwesomeIcons.glassWater;
      case 'Supermercado':
        return FontAwesomeIcons.cartShopping;
      case 'Farmacia':
        return FontAwesomeIcons.prescriptionBottleMedical;
      case 'Tienda de Conveniencia':
        return FontAwesomeIcons.store;
      case 'Floristería':
        return FontAwesomeIcons.seedling;
      case 'Librería':
        return FontAwesomeIcons.bookOpen;
      case 'Otros':
      default:
        return FontAwesomeIcons.ellipsis;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = ['Todos', ...kCategoriasNegocio];

    return Container(
      height: 55,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categorias.length,
        itemBuilder: (context, index) {
          final cat = categorias[index];
          final isSelected = categoriaSeleccionada == cat;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              avatar: FaIcon(
                _getIconForCategory(cat),
                size: 16,
                color: isSelected ? Colors.white : Colors.deepOrange,
              ),
              label: Text(
                cat,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.deepOrange,
                  fontWeight: FontWeight.w500,
                ),
              ),
              selected: isSelected,
              onSelected: (_) {
                ref
                    .read(negocioNotifierProvider.notifier)
                    .cambiarCategoriaFiltro(cat);
              },
              backgroundColor: Colors.white,
              selectedColor: Colors.deepOrange,
              elevation: isSelected ? 4 : 2,
              shadowColor: Colors.deepOrange.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
                  width: 1,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
