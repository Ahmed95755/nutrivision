import 'package:nutrivision/features/meal_analysis/data/models/meal_record_model.dart';
import 'package:nutrivision/features/meal_analysis/data/services/meal_save_service.dart';

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/core/service/recipe_matcher_service.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';

class TestRecipeBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final String content;

    if (key == 'assets/data/ingredients_db.json') {
      content = '''
      [
        {
          "id": "chicken_breast",
          "name": "Chicken Breast",
          "is_essential": true,
          "aliases": ["Chicken", "Poultry"]
        },
        {
          "id": "rice",
          "name": "Rice",
          "is_essential": true
        },
        {
          "id": "turkey",
          "name": "Turkey",
          "is_essential": true,
          "aliases": ["Poultry"]
        }
      ]
      ''';
    } else if (key == 'assets/data/healthy_recipes.json') {
      content = '''
      [
        {
          "id": "test_recipe",
          "name": "Test Chicken Rice Recipe",
          "calories": 400,
          "protein": 35,
          "carbs": 47,
          "fats": 8,
          "required_ingredients": [
            "chicken_breast",
            "rice"
          ],
          "healthy_steps": ["Test cooking step"]
        }
      ]
      ''';
    } else {
      throw StateError('Unknown test asset: $key');
    }

    return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
  }
}

void main() {
  late ScanRepo repo;

  setUp(() {
    repo = ScanRepo(RecipeMatcherService(), assetBundle: TestRecipeBundle());
  });

  test('Maps ingredient names to IDs', () async {
    final ids = await repo.resolveIngredientIds(['Chicken Breast', 'Rice']);

    expect(ids, ['chicken_breast', 'rice']);
  });

  test('Normalizes ingredient names', () async {
    final ids = await repo.resolveIngredientIds([' CHICKEN_BREAST ', 'RICE']);

    expect(ids, ['chicken_breast', 'rice']);
  });

  test('Supports aliases and removes duplicate IDs', () async {
    final ids = await repo.resolveIngredientIds([
      'Chicken',
      'Chicken Breast',
      'chicken_breast',
    ]);

    expect(ids, ['chicken_breast']);
  });

  test('Ignores unknown and ambiguous ingredient names', () async {
    final ids = await repo.resolveIngredientIds([
      'Unknown Ingredient',
      'Poultry',
    ]);

    expect(ids, isEmpty);
  });

  test('Matches recipes using ingredient names', () async {
    final results = await repo.matchRecipesFromIngredientNames([
      'Chicken',
      'Rice',
    ]);

    expect(results, hasLength(1));
    expect(results.first.matchPercentage, 100);
    expect(results.first.missingIngredients, isEmpty);
  });

  test('Cubit emits success for matching ingredients', () async {
    final cubit = ScanCubit(repo);
    addTearDown(cubit.close);

    await cubit.analyzeIngredientNames(['Chicken', 'Rice']);

    expect(cubit.state, isA<ScanSuccess>());
  });

  test('Cubit emits empty for unmatched ingredients', () async {
    final cubit = ScanCubit(repo);
    addTearDown(cubit.close);

    await cubit.analyzeIngredientNames(['Unknown Ingredient']);

    expect(cubit.state, isA<ScanEmpty>());
  });

  test('Recipe record uses correct Firestore fields', () {
    const record = RecipeMealRecordModel(
      userId: 'test-user',
      foodName: 'Test Recipe',
      mealType: 'lunch',
      calories: 400,
      protein: 35,
      carbs: 47,
      fat: 8,
    );

    final data = record.toMap();

    expect(data['userId'], 'test-user');
    expect(data['quantity'], 1);
    expect(data['unit'], 'serving');
    expect(data['source'], 'recipe');
    expect(data['mealType'], 'lunch');
    expect(data['calories'], 400);
    expect(data['fat'], 8);
  });

  test('Recipe record rejects negative nutrition', () {
    const record = RecipeMealRecordModel(
      userId: 'test-user',
      foodName: 'Test Recipe',
      mealType: 'lunch',
      calories: -1,
      protein: 35,
      carbs: 47,
      fat: 8,
    );

    expect(record.toMap, throwsArgumentError);
  });

  test('Recipe record rejects invalid meal type', () {
    const record = RecipeMealRecordModel(
      userId: 'test-user',
      foodName: 'Test Recipe',
      mealType: 'invalid',
      calories: 400,
      protein: 35,
      carbs: 47,
      fat: 8,
    );

    expect(record.toMap, throwsArgumentError);
  });

  test('Successful recipe save prevents duplicates', () async {
    final service = FakeRecipeSaveService();

    final cubit = ScanCubit(repo, mealSaveService: service);

    addTearDown(cubit.close);

    await cubit.analyzeIngredientNames(['Chicken', 'Rice']);

    final result = (cubit.state as ScanSuccess).selectedRecipe;

    await cubit.logRecipe(result, 'lunch');

    expect(cubit.isRecipeLogged(result.recipe.id), isTrue);
    expect(cubit.isSavingRecipe, isFalse);
    expect(service.savedIds, hasLength(1));

    await expectLater(
      cubit.logRecipe(result, 'lunch'),
      throwsA(isA<MealSaveException>()),
    );

    expect(service.savedIds, hasLength(1));
  });

  test('Failed recipe save retries with same document ID', () async {
    final service = FakeRecipeSaveService()..failNext = true;

    final cubit = ScanCubit(repo, mealSaveService: service);

    addTearDown(cubit.close);

    await cubit.analyzeIngredientNames(['Chicken', 'Rice']);

    final result = (cubit.state as ScanSuccess).selectedRecipe;

    await expectLater(
      cubit.logRecipe(result, 'lunch'),
      throwsA(isA<MealSaveException>()),
    );

    expect(cubit.isRecipeLogged(result.recipe.id), isFalse);
    expect(cubit.isSavingRecipe, isFalse);

    await cubit.logRecipe(result, 'lunch');

    expect(service.savedIds, hasLength(2));
    expect(service.savedIds.first, service.savedIds.last);
    expect(service.createdTargets, 1);
    expect(cubit.isRecipeLogged(result.recipe.id), isTrue);
  });
}

class FakeRecipeSaveService extends MealSaveService {
  bool failNext = false;

  int createdTargets = 0;

  final List<String> savedIds = [];

  @override
  MealSaveTarget createTarget() {
    createdTargets++;

    return MealSaveTarget(
      userId: 'test-user',
      mealId: 'recipe-$createdTargets',
    );
  }

  @override
  Future<void> saveRecipe({
    required MealSaveTarget target,
    required RecipeMealRecordModel record,
  }) async {
    record.toMap();

    savedIds.add(target.mealId);

    if (failNext) {
      failNext = false;

      throw const MealSaveException('Test connection error');
    }
  }
}
