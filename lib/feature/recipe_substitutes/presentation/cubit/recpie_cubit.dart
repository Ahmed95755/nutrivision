import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';
import '../../data/models/healthy_recipe_model.dart';

class ScanCubit extends Cubit<ScanState> {
  final ScanRepo scanRepo;

  ScanCubit(this.scanRepo) : super(ScanInitial());

  /// بتتنادى بعد ما الكاميرا/ML Kit تطلع الـ IDs بتاعة المكونات
  Future<void> analyzeScannedIngredients(List<String> scannedIngredientIds) async {
    emit(ScanLoading());

    try {
      final results = await scanRepo.matchRecipesFromScannedIds(scannedIngredientIds);

      if (results.isEmpty) {
        emit(ScanEmpty('لم نجد وصفة صحية مطابقة للمكونات المصورة، جرب تصوير مكونات أوضح.'));
        return;
      }

      // بنعرض أعلى وصفة متطابقة كخيار أول، مع إتاحة باقي الوصفات لو حب يبدل بينهم
      emit(ScanSuccess(
        matchedRecipes: results,
        selectedRecipe: results.first,
      ));
    } catch (e) {
      emit(ScanFailure('حدث خطأ أثناء تحليل المكونات: ${e.toString()}'));
    }
  }

  /// لو المستخدم حب يختار وصفة تانية من الوصفات المقترحة لنفس المكونات
  void selectRecipe(RecipeMatchResult recipe) {
    if (state is ScanSuccess) {
      final currentState = state as ScanSuccess;
      emit(ScanSuccess(
        matchedRecipes: currentState.matchedRecipes,
        selectedRecipe: recipe,
      ));
    }
  }
}