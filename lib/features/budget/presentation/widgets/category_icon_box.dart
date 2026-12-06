import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/budget.dart';
import '../budget_format.dart';

/// `kategori.icon_name` -> nama file di assets/icons (ml_NAMA.svg).
/// Sama dengan pemetaan di Manual Logging.
const _figmaIcons = {
  'restaurant': 'cup_soda',
  'directions_bus': 'car',
  'shopping_basket': 'basket',
  'lightbulb': 'lightbulb',
  'pets': 'pet',
  'family': 'family',
};

/// Kotak berwarna dengan ikon kategori, seperti di Figma.
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({super.key, required this.category});

  final BudgetCategory category;

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(category.colorHex, const Color(0xFF667085));
    final asset = _figmaIcons[category.iconName];
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: asset != null
          ? Center(child: SvgPicture.asset('assets/icons/ml_$asset.svg'))
          : Icon(
              iconForCategory(category.iconName),
              size: 18,
              color: Colors.white,
            ),
    );
  }
}
