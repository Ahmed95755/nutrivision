import 'meal_analysis_model.dart';

class MealRecordModel {
  final String userId;
  final MealAnalysisModel analysis;
  final String mealType;

  const MealRecordModel({
    required this.userId,
    required this.analysis,
    required this.mealType,
  });

  Map<String, dynamic> toMap() {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User must be logged in.');
    }

    if (!['breakfast', 'lunch', 'dinner', 'snack'].contains(mealType)) {
      throw ArgumentError('Invalid meal type.');
    }

    if (analysis.ingredients.isEmpty ||
        !analysis.totalWeightGrams.isFinite ||
        analysis.totalWeightGrams <= 0) {
      throw ArgumentError('Meal cannot be empty.');
    }

    return {
      'userId': userId,
      'foodName': analysis.mealName,
      'quantity': analysis.totalWeightGrams,
      'unit': 'g',
      'calories': analysis.calories,
      'protein': analysis.protein,
      'carbs': analysis.carbs,
      'fat': analysis.fat,
      'mealType': mealType,
      'source': 'scanner',
    };
  }
}

class RecipeMealRecordModel {
  final String userId;
  final String foodName;
  final String mealType;
  final num calories;
  final num protein;
  final num carbs;
  final num fat;

  const RecipeMealRecordModel({
    required this.userId,
    required this.foodName,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Map<String, dynamic> toMap() {
    if (userId.trim().isEmpty) {
      throw ArgumentError('User must be logged in.');
    }

    if (foodName.trim().isEmpty) {
      throw ArgumentError('Recipe name is missing.');
    }

    if (!['breakfast', 'lunch', 'dinner', 'snack'].contains(mealType)) {
      throw ArgumentError('Invalid meal type.');
    }

    for (final value in [calories, protein, carbs, fat]) {
      if (!value.isFinite || value < 0) {
        throw ArgumentError('Invalid nutrition values.');
      }
    }

    return {
      'userId': userId,
      'foodName': foodName,
      'quantity': 1,
      'unit': 'serving',
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'mealType': mealType,
      'source': 'recipe',
    };
  }
}
