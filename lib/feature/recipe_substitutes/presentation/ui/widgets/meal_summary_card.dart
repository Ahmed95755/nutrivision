import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/healthy_recipe_model.dart';

class MealSummaryCard extends StatelessWidget {
  final RecipeMatchResult result;

  const MealSummaryCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final recipe = result.recipe;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopBadgesRow(
            matchPercentage: result.matchPercentage.toInt(),
            calories: recipe.calories,
          ),
          const SizedBox(height: 12),
          Text(
            recipe.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          _MacrosRow(
            protein: recipe.protein,
            carbs: recipe.carbs,
            fats: recipe.fats,
          ),
        ],
      ),
    );
  }
}

class _TopBadgesRow extends StatelessWidget {
  final int matchPercentage;
  final int calories;

  const _TopBadgesRow({
    required this.matchPercentage,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Badge(
          backgroundColor: AppColors.badgeBackground,
          icon: Icons.verified_rounded,
          label: 'تطابق $matchPercentage%',
        ),
        const Spacer(),
        _Badge(
          backgroundColor: AppColors.userBubble,
          label: '$calories سعرة',
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final Color backgroundColor;
  final IconData? icon;
  final String label;

  const _Badge({
    required this.backgroundColor,
    this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.primaryDark),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacrosRow extends StatelessWidget {
  final int protein;
  final int carbs;
  final int fats;

  const _MacrosRow({
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MacroItem(label: 'بروتين', value: '${protein}g'),
          const _VerticalDivider(),
          _MacroItem(label: 'كارب', value: '${carbs}g'),
          const _VerticalDivider(),
          _MacroItem(label: 'دهون', value: '${fats}g'),
        ],
      ),
    );
  }
}

class _MacroItem extends StatelessWidget {
  final String label;
  final String value;

  const _MacroItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 26, width: 1, color: AppColors.borderSubtle);
  }
}