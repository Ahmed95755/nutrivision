import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../data/models/meal_analysis_model.dart';
import '../../data/models/food_item_model.dart';

import 'food_item_card.dart';

class NutritionResultCard extends StatefulWidget {
  final MealAnalysisModel analysis;
  final ValueChanged<MealAnalysisModel>? onChanged;

  const NutritionResultCard({
    super.key,
    required this.analysis,
    this.onChanged,
  });

  @override
  State<NutritionResultCard> createState() => _NutritionResultCardState();
}

class _NutritionResultCardState extends State<NutritionResultCard> {
  late MealAnalysisModel currentAnalysis;

  bool isEdited = false;

  @override
  void initState() {
    super.initState();
    currentAnalysis = widget.analysis;
  }

  @override
  void didUpdateWidget(covariant NutritionResultCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.analysis != widget.analysis) {
      currentAnalysis = widget.analysis;
      isEdited = false;
    }
  }

  // Update the meal without calling the AI again.
  void updateIngredients(List<FoodItemModel> items) {
    setState(() {
      currentAnalysis = currentAnalysis.withIngredients(items);
      isEdited = true;
    });

    widget.onChanged?.call(currentAnalysis);
  }

  // Edit ingredient weight.
  Future<void> editIngredient(int index) async {
    final item = currentAnalysis.ingredients[index];

    final newWeight = await showDialog<double>(
      context: context,
      builder: (context) {
        final formKey = GlobalKey<FormState>();

        double weight = item.weightGrams;

        return AlertDialog(
          title: Text('Edit ${item.name}'),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: item.weightGrams.toStringAsFixed(1),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Weight',
                suffixText: 'g',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final number = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );

                if (number == null ||
                    !number.isFinite ||
                    number <= 0 ||
                    number > 10000) {
                  return 'Enter a valid weight (1-10000 g)';
                }

                return null;
              },
              onSaved: (value) {
                weight = double.parse(value!.replaceAll(',', '.'));
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  Navigator.pop(context, weight);
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    if (!mounted || newWeight == null) return;

    final items = List<FoodItemModel>.from(currentAnalysis.ingredients);

    items[index] = item.updateWeight(newWeight);

    updateIngredients(items);
  }

  // Remove an ingredient.
  Future<void> removeIngredient(int index) async {
    final item = currentAnalysis.ingredients[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remove Ingredient'),
          content: Text('Remove ${item.name} from this meal?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final items = List<FoodItemModel>.from(currentAnalysis.ingredients);

    items.removeAt(index);

    updateIngredients(items);
  }

  // Add an ingredient manually.
  Future<void> addIngredient() async {
    final item = await showDialog<FoodItemModel>(
      context: context,
      builder: (context) => const AddIngredientDialog(),
    );

    if (!mounted || item == null) return;

    final items = List<FoodItemModel>.from(currentAnalysis.ingredients);

    items.add(item);

    updateIngredients(items);
  }

  // Restore the original AI response.
  void resetIngredients() {
    setState(() {
      currentAnalysis = widget.analysis;
      isEdited = false;
    });
    widget.onChanged?.call(currentAnalysis);
  }

  @override
  Widget build(BuildContext context) {
    final analysis = currentAnalysis;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Nutrition Results', style: AppTextStyles.sectionTitle),

        const SizedBox(height: AppSpacing.md),

        Text(analysis.mealName, style: AppTextStyles.heading),

        const SizedBox(height: AppSpacing.sm),

        Text(
          'Estimated meal weight: '
          '${analysis.totalWeightGrams.toStringAsFixed(1)} g',
          style: AppTextStyles.body,
        ),

        const SizedBox(height: AppSpacing.md),

        buildCaloriesCard(),

        const SizedBox(height: AppSpacing.md),

        buildMacronutrients(),

        const SizedBox(height: AppSpacing.lg),

        const Text('Energy Distribution', style: AppTextStyles.sectionTitle),

        const SizedBox(height: AppSpacing.md),

        buildNutritionBar(),

        const SizedBox(height: AppSpacing.lg),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Meal Ingredients',
                style: AppTextStyles.sectionTitle,
              ),
            ),
            Text(
              '${analysis.ingredients.length} items',
              style: AppTextStyles.caption,
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        const Text(
          'Edit portion sizes to improve your estimates.',
          style: AppTextStyles.caption,
        ),

        const SizedBox(height: AppSpacing.md),

        if (analysis.ingredients.isEmpty)
          infoCard(
            'No ingredients',
            'Add an ingredient to calculate nutrition.',
            Icons.info_outline,
          ),

        // Editable ingredient cards.
        for (int index = 0; index < analysis.ingredients.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              children: [
                FoodItemCard(item: analysis.ingredients[index]),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => editIngredient(index),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Weight'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                    ),

                    IconButton(
                      onPressed: () => removeIngredient(index),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'Remove ingredient',
                    ),
                  ],
                ),
              ],
            ),
          ),

        const SizedBox(height: AppSpacing.sm),

        // Add new ingredient.
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: addIngredient,
            icon: const Icon(Icons.add),
            label: const Text('Add Ingredient'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        if (isEdited) ...[
          infoCard(
            'Meal Updated',
            'Nutrition totals have been recalculated. '
                'The meal name is from the original analysis. '
                'Original AI insights may no longer apply.',
            Icons.check_circle_outline,
          ),

          const SizedBox(height: AppSpacing.sm),

          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: resetIngredients,
              icon: const Icon(Icons.restore),
              label: const Text('Restore Original AI Results'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ),

          const SizedBox(height: AppSpacing.md),
        ],

        if (!isEdited && analysis.insights.isNotEmpty) ...[
          infoCard(
            'AI Nutrition Insights',
            analysis.insights,
            Icons.auto_awesome,
          ),

          const SizedBox(height: AppSpacing.md),
        ],

        if (!isEdited && analysis.uncertaintyNotes.isNotEmpty) ...[
          infoCard(
            'Estimation Notes',
            analysis.uncertaintyNotes,
            Icons.info_outline,
          ),

          const SizedBox(height: AppSpacing.md),
        ],

        const Text(
          'Nutritional values and portion sizes '
          'are estimates, not exact measurements.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget buildCaloriesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estimated Total Calories',
            style: TextStyle(color: AppColors.lightGreen, fontSize: 14),
          ),

          const SizedBox(height: AppSpacing.sm),

          Row(
            children: [
              Expanded(
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${currentAnalysis.calories.toStringAsFixed(0)} kcal',
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              const Icon(
                Icons.local_fire_department,
                color: AppColors.accent,
                size: 44,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildMacronutrients() {
    return Row(
      children: [
        Expanded(
          child: nutrientCard(
            'Protein',
            currentAnalysis.protein,
            Icons.fitness_center,
            AppColors.primary,
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: nutrientCard(
            'Carbs',
            currentAnalysis.carbs,
            Icons.grain,
            AppColors.secondary,
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: nutrientCard(
            'Fat',
            currentAnalysis.fat,
            Icons.water_drop_outlined,
            AppColors.accent,
          ),
        ),
      ],
    );
  }

  Widget nutrientCard(String title, double value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),

          const SizedBox(height: AppSpacing.sm),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${value.toStringAsFixed(1)}g',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xs),

          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget buildNutritionBar() {
    final energies = [
      currentAnalysis.protein * 4,
      currentAnalysis.carbs * 4,
      currentAnalysis.fat * 9,
    ];

    final colors = [AppColors.primary, AppColors.secondary, AppColors.accent];

    final total = energies.fold<double>(0, (sum, value) => sum + value);

    if (total <= 0) {
      return Container(
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: List.generate(3, (index) {
              if (energies[index] <= 0) {
                return const SizedBox.shrink();
              }

              final flex = (energies[index] / total * 1000)
                  .round()
                  .clamp(1, 1000)
                  .toInt();

              return Expanded(
                flex: flex,
                child: Container(height: 12, color: colors[index]),
              );
            }),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            legend('Protein', colors[0]),
            legend('Carbs', colors[1]),
            legend('Fat', colors[2]),
          ],
        ),
      ],
    );
  }

  Widget legend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: AppSpacing.xs),

        Text(label, style: AppTextStyles.caption),
      ],
    );
  }

  Widget infoCard(String title, String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),

              const SizedBox(width: AppSpacing.sm),

              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(message, style: AppTextStyles.body),
        ],
      ),
    );
  }
}

// Dialog for manually adding an ingredient.
class AddIngredientDialog extends StatefulWidget {
  const AddIngredientDialog({super.key});

  @override
  State<AddIngredientDialog> createState() => _AddIngredientDialogState();
}

class _AddIngredientDialogState extends State<AddIngredientDialog> {
  final formKey = GlobalKey<FormState>();

  String name = '';

  final Map<String, double> values = {
    'weight': 0,
    'calories': 0,
    'protein': 0,
    'carbs': 0,
    'fat': 0,
  };

  void saveIngredient() {
    if (!formKey.currentState!.validate()) return;

    formKey.currentState!.save();

    final weight = values['weight']!;

    final totalMacros = values['protein']! + values['carbs']! + values['fat']!;

    if (totalMacros > weight + 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Total macronutrient weight cannot '
            'exceed ingredient weight.',
          ),
        ),
      );
      return;
    }

    final item = FoodItemModel(
      name: name,
      weightGrams: weight,
      calories: values['calories']!,
      protein: values['protein']!,
      carbs: values['carbs']!,
      fat: values['fat']!,
    );

    Navigator.pop(context, item);
  }

  Widget numberField(
    String label,
    String key,
    String unit, {
    bool positive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final number = double.tryParse((value ?? '').replaceAll(',', '.'));

          if (number == null ||
              !number.isFinite ||
              number < 0 ||
              number > 100000) {
            return 'Enter a valid number';
          }

          if (positive && (number <= 0 || number > 10000)) {
            return 'Weight must be 1-10000 g';
          }

          return null;
        },
        onSaved: (value) {
          values[key] = double.parse(value!.replaceAll(',', '.'));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Ingredient'),

      content: SizedBox(
        width: 380,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter nutritional values for the '
                  'entire ingredient portion.',
                  style: AppTextStyles.caption,
                ),

                const SizedBox(height: AppSpacing.md),

                TextFormField(
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter ingredient name';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    name = value!.trim();
                  },
                ),

                const SizedBox(height: AppSpacing.sm),

                numberField('Weight', 'weight', 'g', positive: true),

                numberField('Calories', 'calories', 'kcal'),

                numberField('Protein', 'protein', 'g'),

                numberField('Carbohydrates', 'carbs', 'g'),

                numberField('Fat', 'fat', 'g'),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        FilledButton.icon(
          onPressed: saveIngredient,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ],
    );
  }
}
