import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/theme/app_colors.dart';
import '../models/home_data.dart';
import '../services/home_service.dart';
import '../widgets/food_banner.dart';
import '../widgets/home_header.dart';
import '../widgets/greeting_section.dart';
import '../widgets/section_title.dart';
import '../widgets/calorie_card.dart';
import '../widgets/nutrition_progress_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/meal_card.dart';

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
              HomeHeader(
           onNotificationsTap: () {
          _showMessage(context, 'Notifications coming soon');
          },
           ),

              const SizedBox(height: 28),

           GreetingSection(userName: data.userName),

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

// Calories card


// Nutrition progre
// Quick action card


// Meal card
