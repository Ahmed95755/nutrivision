
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class GreetingSection extends StatelessWidget {
  final String userName;

  const GreetingSection({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, $userName! 👋',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ready to make today a healthy one?',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

