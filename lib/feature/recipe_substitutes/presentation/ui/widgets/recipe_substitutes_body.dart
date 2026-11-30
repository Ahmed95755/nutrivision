import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/healthy_recipe_model.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';

import 'available_ingredients_wrap.dart';
import 'bottom_log_button.dart';
import 'healthy_steps_card.dart';
import 'meal_summary_card.dart';
import 'missing_ingredients_section.dart';
import 'section_header.dart';
import 'suggested_recipes_selector.dart';

class RecipeSubstitutesBody extends StatelessWidget {
  final ScanSuccess state;

  const RecipeSubstitutesBody({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final currentResult = state.selectedRecipe;

    final cubit = context.read<ScanCubit>();

    final isLogged = cubit.isRecipeLogged(currentResult.recipe.id);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.matchedRecipes.length > 1) ...[
                  SuggestedRecipesSelector(
                    recipes: state.matchedRecipes,
                    selectedRecipe: currentResult,
                    onRecipeSelected: (recipe) =>
                        context.read<ScanCubit>().selectRecipe(recipe),
                  ),
                  const SizedBox(height: 16),
                ],
                MealSummaryCard(result: currentResult),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Available Ingredients',
                  subtitle:
                      '${currentResult.availableIngredients.length} ingredients',
                ),
                const SizedBox(height: 10),
                AvailableIngredientsWrap(
                  ingredients: currentResult.availableIngredients,
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Missing Ingredients and Substitutes',
                  subtitle: _buildMissingSubtitle(currentResult),
                ),
                const SizedBox(height: 10),
                MissingIngredientsSection(
                  missingIngredients: currentResult.missingIngredients,
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Healthy Preparation Method',
                  subtitle: 'Step by Step',
                ),
                const SizedBox(height: 10),
                HealthyStepsCard(steps: currentResult.recipe.healthySteps),
              ],
            ),
          ),
        ),
        BottomLogButton(
          calories: currentResult.recipe.calories,
          label: isLogged
              ? 'Successfully added to your daily log'
              : cubit.isSavingRecipe
              ? 'Saving...'
              : null,
          onPressed: isLogged || cubit.isSavingRecipe
              ? null
              : () => _handleLogMeal(context, currentResult),
        ),
      ],
    );
  }

  String _buildMissingSubtitle(RecipeMatchResult result) {
    if (result.missingIngredients.isEmpty) {
      return 'All ingredients are available!';
    }
    return '${result.missingIngredients.length} Missing Items';
  }

  Future<void> _handleLogMeal(
    BuildContext context,
    RecipeMatchResult result,
  ) async {
    final cubit = context.read<ScanCubit>();

    final mealType = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('Select the meal type'),
            content: const Text(
              'Select the meal type for this recipe. Make sure it represents the portion you consumed.'
              'Ensure that it represents the amount you consumed.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'breakfast'),
                child: const Text('Breakfast'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'lunch'),
                child: const Text('Lunch'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'dinner'),
                child: const Text('Dinner'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, 'snack'),
                child: const Text('Snack'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );

    if (mealType == null || !context.mounted || cubit.isClosed) {
      return;
    }

    try {
      await cubit.logRecipe(result, mealType);

      if (!context.mounted ||
          cubit.isClosed ||
          !cubit.isRecipeLogged(result.recipe.id)) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primaryDark,
          content: Text(
            'Successfully added "${result.recipe.name}" to your daily log',
            style: const TextStyle(color: AppColors.surface),
          ),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save the recipe. Check your connection and try again.'),
        ),
      );
    }
  }
}
