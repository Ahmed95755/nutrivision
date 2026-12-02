

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback onNotificationsTap;

  const HomeHeader({
    super.key,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.eco_rounded,
          color: AppColors.primary,
          size: 30,
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NutriVision AI',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'Your healthy lifestyle companion',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onNotificationsTap,
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }
}
