import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nutrivision/core/service/recipe_matcher_service.dart';

import '../models/healthy_recipe_model.dart';
import '../models/ingredient_model.dart';

class ScanRepo {
  final RecipeMatcherService _matcherService;

  ScanRepo(this._matcherService);

  Map<String, IngredientModel> _ingredientsCache = {};
  List<HealthyRecipeModel> _recipesCache = [];

  /// تحميل ملفات الـ JSON مرة واحدة وتخزينها في الذاكرة للسرعة
  Future<void> _loadLocalDatabase() async {
    if (_ingredientsCache.isNotEmpty && _recipesCache.isNotEmpty) return;

    final ingString = await rootBundle.loadString(
      'assets/data/ingredients_db.json',
    );
    final List<dynamic> ingJson = jsonDecode(ingString);
    _ingredientsCache = {
      for (var item in ingJson)
        item['id'] as String: IngredientModel.fromJson(item),
    };

    final recString = await rootBundle.loadString(
      'assets/data/healthy_recipes.json',
    );
    final List<dynamic> recJson = jsonDecode(recString);
    _recipesCache = recJson.map((e) => HealthyRecipeModel.fromJson(e)).toList();
  }

  /// مقارنة المكونات اللي لقطتها الكاميرا بالوصفات الصحية
  Future<List<RecipeMatchResult>> matchRecipesFromScannedIds(
    List<String> scannedIds,
  ) async {
    await _loadLocalDatabase();

    return _matcherService.findBestRecipes(
      scannedIds: scannedIds,
      allRecipes: _recipesCache,
      ingredientsMap: _ingredientsCache,
    );
  }
}
