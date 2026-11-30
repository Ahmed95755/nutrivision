import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/theme/app_colors.dart';
import '../models/home_data.dart';
import '../services/home_service.dart';
import '../widgets/food_banner.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onScanRequested;

  const HomeScreen({super.key, this.onScanRequested});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HomeData>(
      future: HomeService().getHomeData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          debugPrint("HOME ERROR: ${snapshot.error}");
          debugPrint("HOME ERROR: ${snapshot.error}");
          final isLoggedIn = FirebaseAuth.instance.currentUser != null;

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 55,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isLoggedIn
                          ? 'Could not load your data'
                          : 'Please log in to view your Home',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your nutrition information will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text('No data available')));
        }

        return _buildHomeContent(context, snapshot.data!);
      },
    );
  }

  Widget _buildHomeContent(BuildContext context, HomeData data) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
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
                    onPressed: () {
                      _showMessage(context, 'Notifications coming soon');
                    },
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Greeting from Firebase
              Text(
                'Hello, ${data.userName}! 👋',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ready to make today a healthy one?',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),

              const SizedBox(height: 24),

              const FoodBanner(),

              const SizedBox(height: 24),

              const SectionTitle(
                title: 'Daily Calories',
                subtitle: 'Your daily nutrition goal',
              ),
              const SizedBox(height: 12),

              CaloriesCard(
                consumed: data.caloriesConsumed,
                goal: data.dailyCalorieGoal,
              ),

              const SizedBox(height: 24),

              const SectionTitle(
                title: 'Nutrition Progress',
                subtitle: 'Track your daily nutrients',
              ),
              const SizedBox(height: 12),

              NutritionProgressCard(data: data),

              const SizedBox(height: 24),

              const SectionTitle(
                title: 'Quick Actions',
                subtitle: 'What would you like to do?',
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: QuickActionCard(
                      title: 'Food Scanner',
                      subtitle: 'Scan your meal',
                      icon: Icons.camera_alt_rounded,
                      color: AppColors.lightGreen,
                      onTap: () {
                        if (onScanRequested != null) {
                          onScanRequested!();
                        } else {
                          _showMessage(context, 'Food Scanner is unavailable');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: QuickActionCard(
                      title: 'AI Assistant',
                      subtitle: 'Ask nutrition questions',
                      icon: Icons.chat_rounded,
                      color: const Color(0xFFFFF1D9),
                      onTap: () {
                        _showMessage(
                          context,
                          'AI Assistant will be connected soon',
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const SectionTitle(
                title: "Today's Meals",
                subtitle: 'Your recent food intake',
              ),

              const SizedBox(height: 12),

              if (data.meals.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No meals added today yet.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ),
                )
              else
                ...data.meals.map(
                  (meal) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MealCard(
                      name: meal.foodName,
                      description: meal.mealType,
                      calories: meal.calories,
                      icon: _getMealIcon(meal.mealType),
                    ),
                  ),
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _getMealIcon(String mealType) {
  switch (mealType.toLowerCase()) {
    case 'breakfast':
      return Icons.breakfast_dining_rounded;
    case 'lunch':
      return Icons.lunch_dining_rounded;
    case 'dinner':
      return Icons.dinner_dining_rounded;
    default:
      return Icons.restaurant_rounded;
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

// Section title
class SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionTitle({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

// Calories card
class CaloriesCard extends StatelessWidget {
  final int consumed;
  final int goal;

  const CaloriesCard({super.key, required this.consumed, required this.goal});

  @override
  Widget build(BuildContext context) {
    final progress = goal <= 0 ? 0.0 : (consumed / goal).clamp(0.0, 1.0);

    final remaining = goal - consumed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: AppColors.accent,
                size: 28,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Calories consumed',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$consumed',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'kcal',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Goal $goal',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.lightGreen,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            remaining >= 0
                ? '$remaining kcal remaining today'
                : '${remaining.abs()} kcal over your daily goal',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// Nutrition progress
class NutritionProgressCard extends StatelessWidget {
  final HomeData data;

  const NutritionProgressCard({super.key, required this.data});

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
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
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

// Quick action card
class QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// Meal card
class MealCard extends StatelessWidget {
  final String name;
  final String description;
  final int calories;
  final IconData icon;

  const MealCard({
    super.key,
    required this.name,
    required this.description,
    required this.calories,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$calories',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const Text(
                'kcal',
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
