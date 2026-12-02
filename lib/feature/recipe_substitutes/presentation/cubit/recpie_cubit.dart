import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';
import 'package:nutrivision/features/meal_analysis/data/models/meal_record_model.dart';
import 'package:nutrivision/features/meal_analysis/data/services/meal_save_service.dart';
import '../../data/models/healthy_recipe_model.dart';

class ScanCubit extends Cubit<ScanState> {
  final ScanRepo scanRepo;
  final MealSaveService mealSaveService;

  ScanCubit(this.scanRepo, {this.mealSaveService = const MealSaveService()})
    : super(ScanInitial());

  int _requestId = 0;

  final Map<String, MealSaveTarget> _recipeSaveTargets = {};

  final Set<String> _loggedRecipeIds = {};

  bool _isSavingRecipe = false;

  bool get isSavingRecipe => _isSavingRecipe;

  bool isRecipeLogged(String recipeId) {
    return _loggedRecipeIds.contains(recipeId);
  }

  Future<void> analyzeScannedIngredients(List<String> scannedIngredientIds) {
    return _analyze(
      () => scanRepo.matchRecipesFromScannedIds(scannedIngredientIds),
    );
  }

  Future<void> analyzeIngredientNames(List<String> ingredientNames) {
    return _analyze(
      () => scanRepo.matchRecipesFromIngredientNames(ingredientNames),
    );
  }

  Future<void> _analyze(
    Future<List<RecipeMatchResult>> Function() loader,
  ) async {
    if (isClosed) return;

    final requestId = ++_requestId;

    _recipeSaveTargets.clear();
    _loggedRecipeIds.clear();

    emit(ScanLoading());

    try {
      final results = await loader();

      if (isClosed || requestId != _requestId) {
        return;
      }

      if (results.isEmpty) {
        emit(
          ScanEmpty(
'We could not find any recipes that match the available ingredients. Try analyzing another meal.'          ),
        );

        return;
      }

      emit(ScanSuccess(matchedRecipes: results, selectedRecipe: results.first));
    } catch (e) {
      if (isClosed || requestId != _requestId) {
        return;
      }

      emit(ScanFailure('Unable to load the recipe database or match the ingredients.'));
    }
  }

  void selectRecipe(RecipeMatchResult recipe) {
    if (isClosed) return;

    final current = state;

    if (current is ScanSuccess && current.matchedRecipes.contains(recipe)) {
      emit(
        ScanSuccess(
          matchedRecipes: current.matchedRecipes,
          selectedRecipe: recipe,
        ),
      );
    }
  }

  void _refreshRecipeState() {
    final current = state;

    if (!isClosed && current is ScanSuccess) {
      emit(
        ScanSuccess(
          matchedRecipes: current.matchedRecipes,
          selectedRecipe: current.selectedRecipe,
        ),
      );
    }
  }

  Future<void> logRecipe(RecipeMatchResult result, String mealType) async {
    final current = state;
    final recipe = result.recipe;

    if (isClosed ||
        current is! ScanSuccess ||
        !current.matchedRecipes.contains(result)) {
      throw const MealSaveException('Please select a valid recipe.');
    }

    if (_isSavingRecipe) {
      throw const MealSaveException('A recipe is already being saved.');
    }

    if (isRecipeLogged(recipe.id)) {
      throw const MealSaveException('This recipe has already been logged.');
    }

    final requestId = _requestId;

    _isSavingRecipe = true;

    _refreshRecipeState();

    try {
      final target = _recipeSaveTargets.putIfAbsent(
        recipe.id,
        mealSaveService.createTarget,
      );

      final record = RecipeMealRecordModel(
        userId: target.userId,
        foodName: recipe.name,
        mealType: mealType,
        calories: recipe.calories,
        protein: recipe.protein,
        carbs: recipe.carbs,
        fat: recipe.fats,
      );

      await mealSaveService.saveRecipe(target: target, record: record);

      if (!isClosed && requestId == _requestId) {
        _loggedRecipeIds.add(recipe.id);
      }
    } finally {
      _isSavingRecipe = false;

      if (!isClosed) {
        _refreshRecipeState();
      }
    }
  }
}
