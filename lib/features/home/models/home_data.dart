class HomeData {
  final String userName;

  // Calories
  final int caloriesConsumed;
  final int dailyCalorieGoal;

  // Protein
  final double proteinConsumed;
  final double proteinGoal;

  // Carbs
  final double carbsConsumed;
  final double carbsGoal;

  // Fat
  final double fatConsumed;
  final double fatGoal;

  // Today's meals
  final List<MealData> meals;

  const HomeData({
    required this.userName,
    required this.caloriesConsumed,
    required this.dailyCalorieGoal,
    required this.proteinConsumed,
    required this.proteinGoal,
    required this.carbsConsumed,
    required this.carbsGoal,
    required this.fatConsumed,
    required this.fatGoal,
    required this.meals,
  });

  int get remainingCalories {
    final remaining = dailyCalorieGoal - caloriesConsumed;
    return remaining > 0 ? remaining : 0;
  }

  double get calorieProgress {
    if (dailyCalorieGoal <= 0) return 0;

    return (caloriesConsumed / dailyCalorieGoal).clamp(0.0, 1.0);
  }
}

class MealData {
  final String foodName;
  final String mealType;
  final int calories;

  const MealData({
    required this.foodName,
    required this.mealType,
    required this.calories,
  });
}
