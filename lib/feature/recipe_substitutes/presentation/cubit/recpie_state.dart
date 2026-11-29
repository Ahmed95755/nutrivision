import '../../data/models/healthy_recipe_model.dart';

abstract class ScanState {}

class ScanInitial extends ScanState {}

class ScanLoading extends ScanState {}

class ScanSuccess extends ScanState {
  final List<RecipeMatchResult> matchedRecipes;
  final RecipeMatchResult selectedRecipe; // الوصفة المعروضة حالياً

  ScanSuccess({
    required this.matchedRecipes,
    required this.selectedRecipe,
  });
}

class ScanEmpty extends ScanState {
  final String message;
  ScanEmpty(this.message);
}

class ScanFailure extends ScanState {
  final String errorMessage;
  ScanFailure(this.errorMessage);
}