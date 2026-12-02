import 'ingredient_model.dart';

class HealthyRecipeModel {
  final String id;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final List<String> requiredIngredientIds;
  final List<String> healthySteps;

  const HealthyRecipeModel({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.requiredIngredientIds,
    required this.healthySteps,
  });

  factory HealthyRecipeModel.fromJson(Map<String, dynamic> json) {
    return HealthyRecipeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      calories: json['calories'] as int,
      protein: json['protein'] as int,
      carbs: json['carbs'] as int,
      fats: json['fats'] as int,
      requiredIngredientIds: List<String>.from(json['required_ingredients']),
      healthySteps: List<String>.from(json['healthy_steps']),
    );
  }
}

/// النتيجة النهائية الجاهزة للعرض في شاشة الوصفة والبدائل
class RecipeMatchResult {
  final HealthyRecipeModel recipe;
  final List<String> availableIngredients;
  final List<MissingIngredientDetail> missingIngredients;
  final double matchPercentage;

  const RecipeMatchResult({
    required this.recipe,
    required this.availableIngredients,
    required this.missingIngredients,
    required this.matchPercentage,
  });
}
