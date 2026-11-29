import 'package:nutrivision/feature/recipe_substitutes/data/models/healthy_recipe_model.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/ingredient_model.dart';

class RecipeMatcherService {
  /// بتاخد قائمة الـ IDs اللي الكاميرا لقطتها وتدور في الوصفات المحلية
  List<RecipeMatchResult> findBestRecipes({
    required List<String> scannedIds,
    required List<HealthyRecipeModel> allRecipes,
    required Map<String, IngredientModel> ingredientsMap,
  }) {
    final List<RecipeMatchResult> results = [];

    for (final recipe in allRecipes) {
      final List<String> available = [];
      final List<MissingIngredientDetail> missing = [];

      for (final reqId in recipe.requiredIngredientIds) {
        final info = ingredientsMap[reqId];
        if (info == null) continue;

        if (scannedIds.contains(reqId)) {
          available.add(info.name);
        } else {
          missing.add(
            MissingIngredientDetail(
              name: info.name,
              canSubstitute: !info.isEssential && info.substituteName != null,
              substituteName: info.substituteName,
              note: info.substituteNote,
            ),
          );
        }
      }

      final double percentage =
          (available.length / recipe.requiredIngredientIds.length) * 100;

      if (percentage >= 30) {
        results.add(
          RecipeMatchResult(
            recipe: recipe,
            availableIngredients: available,
            missingIngredients: missing,
            matchPercentage: percentage,
          ),
        );
      }
    }

    results.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return results;
  }
}
