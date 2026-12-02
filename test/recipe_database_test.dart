import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/core/service/recipe_matcher_service.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ScanRepo repo;

  setUp(() {
    repo = ScanRepo(RecipeMatcherService());
  });

  test('Real database supports Arabic and English names', () async {
    final ids = await repo.resolveIngredientIds([
      'Chicken Breast',
      'Rice',
      'طماطم',
      'خيار',
      'موز',
    ]);

    expect(ids, ['chicken_breast', 'rice', 'tomato', 'cucumber', 'banana']);
  });

  test('Real database contains 12 valid matching recipes', () async {
    final results = await repo.matchRecipesFromScannedIds([
      'chicken_breast',
      'rice',
      'brown_rice',
      'egg',
      'tuna',
      'oats',
      'yogurt',
      'banana',
      'apple',
      'tomato',
      'cucumber',
      'carrot',
      'potato',
      'broccoli',
      'lentils',
      'chickpeas',
      'whole_wheat_bread',
      'olive_oil',
      'onion',
      'lemon',
    ]);

    expect(results, hasLength(12));

    for (final result in results) {
      expect(result.matchPercentage, 100);
      expect(result.missingIngredients, isEmpty);
      expect(result.recipe.calories, greaterThan(0));
      expect(result.recipe.protein, greaterThanOrEqualTo(0));
      expect(result.recipe.carbs, greaterThanOrEqualTo(0));
      expect(result.recipe.fats, greaterThanOrEqualTo(0));
      expect(result.recipe.healthySteps, isNotEmpty);
    }

    expect(results.map((result) => result.recipe.id).toSet(), hasLength(12));
  });
}
