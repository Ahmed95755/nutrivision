import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/themes/app_colors.dart';

class AvailableIngredientsWrap extends StatelessWidget {
  final List<String> ingredients;

  const AvailableIngredientsWrap({super.key, required this.ingredients});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ingredients
          .map((name) => _AvailableIngredientChip(name: name))
          .toList(),
    );
  }
}

class _AvailableIngredientChip extends StatelessWidget {
  final String name;

  const _AvailableIngredientChip({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.primaryAccent,
          ),
          const SizedBox(width: 6),
          Text(
            name,
            style: const TextStyle(
              color: AppColors.textBody,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
