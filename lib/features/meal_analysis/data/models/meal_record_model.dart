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
