import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/models/ingredient_model.dart';

class MissingIngredientCard extends StatelessWidget {
  final MissingIngredientDetail item;

  const MissingIngredientCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final canSubstitute = item.canSubstitute;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: canSubstitute
              ? AppColors.primaryAccent.withValues(alpha: 0.4)
              : AppColors.borderSubtle,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderRow(name: item.name, canSubstitute: canSubstitute),
          if (canSubstitute && item.substituteName != null) ...[
            const SizedBox(height: 10),
            _SubstituteBox(
              substituteName: item.substituteName!,
              note: item.note,
            ),
          ] else if (item.note != null && item.note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.note!,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final String name;
  final bool canSubstitute;

  const _HeaderRow({required this.name, required this.canSubstitute});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          canSubstitute
              ? Icons.swap_horiz_rounded
              : Icons.priority_high_rounded,
          size: 20,
          color: canSubstitute
              ? AppColors.primaryDark
              : AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _StatusTag(canSubstitute: canSubstitute),
      ],
    );
  }
}

class _StatusTag extends StatelessWidget {
  final bool canSubstitute;

  const _StatusTag({required this.canSubstitute});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: canSubstitute ? AppColors.badgeBackground : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: canSubstitute
            ? null
            : Border.all(color: AppColors.borderSubtle),
      ),
      child: Text(
        canSubstitute ? 'It can be replaced' : 'Essential ingredient',
        style: TextStyle(
          color: canSubstitute
              ? AppColors.primaryDark
              : AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SubstituteBox extends StatelessWidget {
  final String substituteName;
  final String? note;

  const _SubstituteBox({required this.substituteName, this.note});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.userBubble.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'The healthy alternative:',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Text(
                  substituteName,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note!,
              style: const TextStyle(color: AppColors.textBody, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
