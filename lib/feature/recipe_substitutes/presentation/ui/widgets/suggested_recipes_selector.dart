import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/healthy_recipe_model.dart';

class SuggestedRecipesSelector extends StatelessWidget {
  final List<RecipeMatchResult> recipes;
  final RecipeMatchResult selectedRecipe;
  final ValueChanged<RecipeMatchResult> onRecipeSelected;

  const SuggestedRecipesSelector({
    super.key,
    required this.recipes,
    required this.selectedRecipe,
    required this.onRecipeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recipes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = recipes[index];
          final isSelected = item.recipe.id == selectedRecipe.recipe.id;

          return _RecipeChip(
            result: item,
            isSelected: isSelected,
            onTap: () => onRecipeSelected(item),
          );
        },
      ),
    );
  }
}

class _RecipeChip extends StatelessWidget {
  final RecipeMatchResult result;
  final bool isSelected;
  final VoidCallback onTap;

  const _RecipeChip({
    required this.result,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryDark : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          '${result.recipe.name} (${result.matchPercentage.toInt()}%)',
          style: TextStyle(
            color: isSelected ? AppColors.surface : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
