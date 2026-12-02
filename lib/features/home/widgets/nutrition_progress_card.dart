
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../models/home_data.dart';

class NutritionProgressCard extends StatelessWidget {
  final HomeData data;

  const NutritionProgressCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          NutrientProgress(
            name: 'Protein',
            amount: data.proteinConsumed,
            goal: data.proteinGoal,
            color: AppColors.primary,
          ),
          const SizedBox(height: 20),
          NutrientProgress(
            name: 'Carbs',
            amount: data.carbsConsumed,
            goal: data.carbsGoal,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 20),
          NutrientProgress(
            name: 'Fat',
            amount: data.fatConsumed,
            goal: data.fatGoal,
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }
}

class NutrientProgress extends StatelessWidget {
  final String name;
  final double amount;
  final double goal;
  final Color color;

  const NutrientProgress({
    super.key,
    required this.name,
    required this.amount,
    required this.goal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal <= 0 ? 0.0 : (amount / goal).clamp(0.0, 1.0);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
            Text(
              '${amount.toStringAsFixed(1)} g',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            Text(
              ' / ${goal.toStringAsFixed(0)} g',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.lightGreen,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

