import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:nutrivision/features/meal_analysis/data/models/food_item_model.dart';
import 'package:nutrivision/features/meal_analysis/data/models/meal_analysis_model.dart';
import 'package:nutrivision/features/meal_analysis/data/services/meal_analysis_service.dart';
import 'package:nutrivision/features/meal_analysis/presentation/widgets/nutrition_result_card.dart';

const chicken = FoodItemModel(
  name: 'Grilled Chicken',
  weightGrams: 200,
  calories: 330,
  protein: 62,
  carbs: 0,
  fat: 7,
);

const rice = FoodItemModel(
  name: 'White Rice',
  weightGrams: 150,
  calories: 195,
  protein: 4,
  carbs: 42,
  fat: 0.5,
);

MealAnalysisModel createMeal() {
  return MealAnalysisModel(
    mealName: 'Chicken and Rice',
    mealDescription: 'Chicken and rice',
    ingredients: [chicken, rice],
    insights: 'High protein meal.',
    uncertaintyNotes: 'Portion sizes are estimated.',
  );
}

Map<String, dynamic> fakeResponse() {
  return {
    'success': true,
    'data': {
      'meal_name': 'Chicken and Rice',
      'ingredients': [
        {
          'name': 'Grilled Chicken',
          'weight_grams': 200,
          'calories': 330,
          'protein': 62,
          'carbs': 0,
          'fat': 7,
        },
        {
          'name': 'White Rice',
          'weight_grams': 150,
          'calories': 195,
          'protein': 4,
          'carbs': 42,
          'fat': 0.5,
        },
      ],
      'insights': 'High protein meal.',
      'uncertainty_notes': 'Estimated portions.',
      'is_estimated': true,
    },
  };
}

void main() {
  group('Food Item Model', () {
    test('1. Reducing weight recalculates nutrition', () {
      final updated = chicken.updateWeight(100);

      expect(updated.weightGrams, 100);
      expect(updated.calories, 165);
      expect(updated.protein, 31);
      expect(updated.fat, 3.5);
    });

    test('2. Increasing weight recalculates nutrition', () {
      final updated = chicken.updateWeight(400);

      expect(updated.calories, 660);
      expect(updated.protein, 124);
      expect(updated.fat, 14);
    });

    test('3. Zero weight is rejected', () {
      expect(() => chicken.updateWeight(0), throwsArgumentError);
    });

    test('4. Negative weight is rejected', () {
      expect(() => chicken.updateWeight(-100), throwsArgumentError);
    });

    test('5. Invalid numeric weight is rejected', () {
      expect(() => chicken.updateWeight(double.nan), throwsArgumentError);

      expect(() => chicken.updateWeight(double.infinity), throwsArgumentError);
    });
  });

  group('Meal Analysis Model', () {
    test('6. Meal totals are calculated correctly', () {
      final meal = createMeal();

      expect(meal.totalWeightGrams, 350);
      expect(meal.calories, 525);
      expect(meal.protein, 66);
      expect(meal.carbs, 42);
      expect(meal.fat, 7.5);
    });

    test('7. Removing ingredient updates totals', () {
      final meal = createMeal();

      final updated = meal.withIngredients([chicken]);

      expect(updated.ingredients.length, 1);
      expect(updated.calories, 330);
      expect(updated.totalWeightGrams, 200);
    });

    test('8. Adding ingredient updates totals', () {
      final meal = createMeal();

      final updated = meal.withIngredients([...meal.ingredients, rice]);

      expect(updated.ingredients.length, 3);
      expect(updated.calories, 720);
      expect(updated.totalWeightGrams, 500);
    });

    test('9. Empty meal returns zero totals', () {
      final meal = createMeal().withIngredients([]);

      expect(meal.calories, 0);
      expect(meal.protein, 0);
      expect(meal.carbs, 0);
      expect(meal.fat, 0);
      expect(meal.totalWeightGrams, 0);
    });

    test('10. Editing does not change original meal', () {
      final original = createMeal();

      final updated = original.withIngredients([
        chicken.updateWeight(100),
        rice,
      ]);

      expect(original.calories, 525);
      expect(updated.calories, 360);
      expect(updated.insights, isEmpty);
      expect(updated.isEstimated, isTrue);
    });

    test('11. JSON response is parsed correctly', () {
      final json = fakeResponse();

      final meal = MealAnalysisModel.fromJson(
        json['data'] as Map<String, dynamic>,
      );

      expect(meal.mealName, 'Chicken and Rice');
      expect(meal.ingredients.length, 2);
      expect(meal.calories, 525);
      expect(meal.isEstimated, isTrue);
    });
  });

  group('Meal Analysis API Service', () {
    test('12. Text analysis request succeeds', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/analyze-meal');
        expect(request.body, contains('description'));
        expect(request.body, contains('Chicken and rice'));

        return http.Response(jsonEncode(fakeResponse()), 200);
      });

      final result = await http.runWithClient(
        () => MealAnalysisService().analyzeMeal('Chicken and rice'),
        () => mockClient,
      );

      expect(result.mealName, 'Chicken and Rice');
      expect(result.calories, 525);
    });

    test('13. Image analysis request succeeds', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.body, contains('name="image"'));

        return http.Response(jsonEncode(fakeResponse()), 200);
      });

      final result = await http.runWithClient(
        () => MealAnalysisService().analyzeMeal(
          '',
          imageBytes: Uint8List.fromList([1, 2, 3]),
        ),
        () => mockClient,
      );

      expect(result.ingredients.length, 2);
    });

    test('14. Image and text request succeeds', () async {
      final mockClient = MockClient((request) async {
        expect(request.body, contains('name="image"'));
        expect(request.body, contains('description'));
        expect(request.body, contains('Chicken'));

        return http.Response(jsonEncode(fakeResponse()), 200);
      });

      final result = await http.runWithClient(
        () => MealAnalysisService().analyzeMeal(
          'Chicken',
          imageBytes: Uint8List.fromList([1, 2, 3]),
        ),
        () => mockClient,
      );

      expect(result.calories, 525);
    });

    test('15. Empty input is rejected', () async {
      await expectLater(
        MealAnalysisService().analyzeMeal(''),
        throwsA(isA<MealAnalysisException>()),
      );
    });

    test('16. API quota error is handled', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'success': false, 'error': 'AI usage limit reached.'}),
          429,
        );
      });

      await expectLater(
        http.runWithClient(
          () => MealAnalysisService().analyzeMeal('Chicken'),
          () => mockClient,
        ),
        throwsA(
          isA<MealAnalysisException>().having(
            (error) => error.message,
            'message',
            'AI usage limit reached.',
          ),
        ),
      );
    });

    test('17. Invalid JSON response is handled', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Invalid JSON', 200);
      });

      await expectLater(
        http.runWithClient(
          () => MealAnalysisService().analyzeMeal('Chicken'),
          () => mockClient,
        ),
        throwsA(isA<MealAnalysisException>()),
      );
    });

    test('18. Connection failure is handled', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Connection failed');
      });

      await expectLater(
        http.runWithClient(
          () => MealAnalysisService().analyzeMeal('Chicken'),
          () => mockClient,
        ),
        throwsA(isA<MealAnalysisException>()),
      );
    });
  });

  group('Nutrition Result Widget', () {
    testWidgets('19. Displays meal results', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: NutritionResultCard(analysis: createMeal()),
            ),
          ),
        ),
      );

      expect(find.text('Chicken and Rice'), findsOneWidget);
      expect(find.text('525 kcal'), findsOneWidget);
      expect(find.text('Grilled Chicken'), findsOneWidget);
      expect(find.text('White Rice'), findsOneWidget);
    });

    testWidgets('20. Editing weight updates the UI', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: NutritionResultCard(analysis: createMeal()),
            ),
          ),
        ),
      );

      final editButton = find.text('Edit Weight').first;

      await tester.ensureVisible(editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), '100');

      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(find.text('360 kcal'), findsOneWidget);
      expect(find.text('Meal Updated'), findsOneWidget);
    });
  });
}
