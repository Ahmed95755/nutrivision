import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/core/service/recipe_matcher_service.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/recipe_substitutes_screen.dart';

import 'recipe_integration_test.dart'
    show TestRecipeBundle, FakeRecipeSaveService;

void main() {
  testWidgets('Recipes shows guidance and scan button', (tester) async {
    bool scanRequested = false;

    final cubit = ScanCubit(
      ScanRepo(RecipeMatcherService(), assetBundle: TestRecipeBundle()),
    );

    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: RecipeSubstituteScreen(
            onScanRequested: () {
              scanRequested = true;
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('اكتشف بدائل صحية لوجبتك'), findsOneWidget);

    expect(find.text('تحليل وجبة'), findsOneWidget);

    await tester.tap(find.text('تحليل وجبة'));

    await tester.pumpAndSettle();

    expect(scanRequested, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alternatives receives ingredients and logs recipe', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = FakeRecipeSaveService();

    final cubit = ScanCubit(
      ScanRepo(RecipeMatcherService(), assetBundle: TestRecipeBundle()),
      mealSaveService: service,
    );

    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const RecipeAlternativesEntry(
            ingredientNames: ['Chicken', 'Rice'],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(cubit.state, isA<ScanSuccess>());

    final logButton = find.textContaining('إضافة لسجل اليوم');

    expect(logButton, findsOneWidget);

    await tester.tap(logButton);

    await tester.pumpAndSettle();

    expect(find.text('اختر نوع الوجبة'), findsOneWidget);

    await tester.tap(find.text('غداء'));

    await tester.pumpAndSettle();

    expect(service.savedIds, hasLength(1));

    expect(cubit.isRecipeLogged('test_recipe'), isTrue);

    expect(find.text('تمت الإضافة لسجل اليوم'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
