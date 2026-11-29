class FoodItemModel {
  final String name;
  final double weightGrams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const FoodItemModel({
    required this.name,
    required this.weightGrams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory FoodItemModel.fromJson(Map<String, dynamic> json) {
    return FoodItemModel(
      name: json['name'] as String,
      weightGrams: (json['weight_grams'] as num).toDouble(),
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
    );
  }

  FoodItemModel updateWeight(double newWeight) {
    if (!newWeight.isFinite || newWeight <= 0) {
      throw ArgumentError('Weight must be positive.');
    }

    if (weightGrams <= 0) {
      throw StateError('Invalid original weight.');
    }

    final ratio = newWeight / weightGrams;

    return FoodItemModel(
      name: name,
      weightGrams: newWeight,
      calories: calories * ratio,
      protein: protein * ratio,
      carbs: carbs * ratio,
      fat: fat * ratio,
    );
  }
}
