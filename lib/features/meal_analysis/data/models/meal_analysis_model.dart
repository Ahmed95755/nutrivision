import 'food_item_model.dart';

class MealAnalysisModel {
  final String mealName;
  final String mealDescription;
  final List<FoodItemModel> ingredients;
  final String insights;
  final String uncertaintyNotes;
  final bool isEstimated;

  MealAnalysisModel({
    required this.mealName,
    required this.mealDescription,
    required List<FoodItemModel> ingredients,
    required this.insights,
    required this.uncertaintyNotes,
    this.isEstimated = true,
  }) : ingredients = List.unmodifiable(ingredients);

  double get totalWeightGrams =>
      ingredients.fold<double>(0, (sum, item) => sum + item.weightGrams);

  double get calories =>
      ingredients.fold<double>(0, (sum, item) => sum + item.calories);

  double get protein =>
      ingredients.fold<double>(0, (sum, item) => sum + item.protein);

  double get carbs =>
      ingredients.fold<double>(0, (sum, item) => sum + item.carbs);

  double get fat => ingredients.fold<double>(0, (sum, item) => sum + item.fat);

  factory MealAnalysisModel.fromJson(
    Map<String, dynamic> json, {
    String description = '',
  }) {
    return MealAnalysisModel(
      mealName: json['meal_name'] as String,
      mealDescription: description,
      ingredients: (json['ingredients'] as List)
          .map(
            (item) =>
                FoodItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      insights: json['insights'] as String? ?? '',
      uncertaintyNotes: json['uncertainty_notes'] as String? ?? '',
      isEstimated: json['is_estimated'] as bool? ?? true,
    );
  }

  MealAnalysisModel withIngredients(List<FoodItemModel> newIngredients) {
    return MealAnalysisModel(
      mealName: mealName,
      mealDescription: mealDescription,
      ingredients: newIngredients,
      insights: '',
      uncertaintyNotes: uncertaintyNotes,
      isEstimated: true,
    );
  }
}
