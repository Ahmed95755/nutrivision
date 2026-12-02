import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nutrivision/core/service/recipe_matcher_service.dart';

import '../models/healthy_recipe_model.dart';
import '../models/ingredient_model.dart';

class ScanRepo {
  final RecipeMatcherService _matcherService;
  final AssetBundle _assetBundle;

  ScanRepo(this._matcherService, {AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  Map<String, IngredientModel> _ingredientsCache = {};
  List<HealthyRecipeModel> _recipesCache = [];
  Map<String, Set<String>> _nameIndex = {};

  bool _isLoaded = false;

  String normalizeName(String name) {
    return name.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), ' ');
  }

  Future<void> _loadLocalDatabase() async {
    if (_isLoaded) return;

    final ingString = await _assetBundle.loadString(
      'assets/data/ingredients_db.json',
    );

    final recString = await _assetBundle.loadString(
      'assets/data/healthy_recipes.json',
    );

    final ingJson = jsonDecode(ingString) as List<dynamic>;
    final recJson = jsonDecode(recString) as List<dynamic>;

    final ingredients = <String, IngredientModel>{};
    final nameIndex = <String, Set<String>>{};

    void registerName(String name, String id) {
      final normalized = normalizeName(name);

      if (normalized.isEmpty) return;

      nameIndex.putIfAbsent(normalized, () => <String>{}).add(id);
    }

    for (final item in ingJson) {
      final data = Map<String, dynamic>.from(item as Map);

      final ingredient = IngredientModel.fromJson(data);

      ingredients[ingredient.id] = ingredient;

      registerName(ingredient.id, ingredient.id);
      registerName(ingredient.name, ingredient.id);

      final aliases = data['aliases'];

      if (aliases is List) {
        for (final alias in aliases) {
          if (alias is String) {
            registerName(alias, ingredient.id);
          }
        }
      }
    }

    final recipes = recJson.map((item) {
      return HealthyRecipeModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();

    _ingredientsCache = ingredients;
    _recipesCache = recipes;
    _nameIndex = nameIndex;

    _isLoaded = true;
  }

  Future<List<String>> resolveIngredientIds(
    List<String> ingredientNames,
  ) async {
    await _loadLocalDatabase();

    final matchedIds = <String>{};

    for (final name in ingredientNames) {
      final normalized = normalizeName(name);

      final candidates = _nameIndex[normalized];

      if (candidates != null && candidates.length == 1) {
        matchedIds.add(candidates.first);
      }
    }

    return matchedIds.toList();
  }

  Future<List<RecipeMatchResult>> matchRecipesFromIngredientNames(
    List<String> ingredientNames,
  ) async {
    final scannedIds = await resolveIngredientIds(ingredientNames);

    return matchRecipesFromScannedIds(scannedIds);
  }

  Future<List<RecipeMatchResult>> matchRecipesFromScannedIds(
    List<String> scannedIds,
  ) async {
    await _loadLocalDatabase();

    if (scannedIds.isEmpty) {
      return [];
    }

    return _matcherService.findBestRecipes(
      scannedIds: scannedIds,
      allRecipes: _recipesCache,
      ingredientsMap: _ingredientsCache,
    );
  }
}
