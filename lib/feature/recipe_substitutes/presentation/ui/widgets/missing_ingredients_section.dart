import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/ingredient_model.dart';

import 'missing_ingredient_card.dart';

class MissingIngredientsSection extends StatelessWidget {
  final List<MissingIngredientDetail> missingIngredients;

  const MissingIngredientsSection({
    super.key,
    required this.missingIngredients,
  });

  @override
  Widget build(BuildContext context) {
    if (missingIngredients.isEmpty) {
      return const _AllIngredientsReadyBanner();
    }

    return Column(
      children: missingIngredients
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MissingIngredientCard(item: item),
            ),
          )
          .toList(),
    );
  }
}

class _AllIngredientsReadyBanner extends StatelessWidget {
  const _AllIngredientsReadyBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.badgeBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.celebration_rounded, color: AppColors.primaryDark),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Excellent! You already have all the ingredients for this healthy meal.',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
