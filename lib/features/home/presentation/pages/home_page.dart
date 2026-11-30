import 'package:material_ui/material_ui.dart';

import 'package:nutrivision/core/theme/app_colors.dart';

import 'package:nutrivision/features/home/screens/home_screen.dart';

import 'package:nutrivision/features/meal_analysis/presentation/screens/meal_analysis_screen.dart';

import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/recipe_substitutes_screen.dart';

import 'package:nutrivision/features/profile/presentation/screens/profile_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<Widget?> pages = List<Widget?>.filled(4, null);

  @override
  void initState() {
    super.initState();

    pages[0] = createHomeScreen();
  }

  Widget createHomeScreen() {
    return HomeScreen(
      key: UniqueKey(),
      onScanRequested: () {
        selectPage(1);
      },
    );
  }

  Widget createPage(int index) {
    switch (index) {
      case 0:
        return createHomeScreen();

      case 1:
        return const MealAnalysisScreen();

      case 2:
        return const RecipeSubstituteScreen();

      case 3:
        return const ProfileScreen();

      default:
        return createHomeScreen();
    }
  }

  void selectPage(int index) {
    if (index == selectedIndex) return;

    setState(() {
      if (index == 0) {
        // Reload daily nutrition data when returning home.
        pages[0] = createHomeScreen();
      } else {
        // Keep the existing page state.
        pages[index] ??= createPage(index);
      }

      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: IndexedStack(
        index: selectedIndex,
        children: pages.map((page) {
          return page ?? const SizedBox.shrink();
        }).toList(),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: selectPage,

        backgroundColor: AppColors.white,

        indicatorColor: AppColors.lightGreen,

        elevation: 2,

        height: 72,

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.center_focus_weak),
            selectedIcon: Icon(
              Icons.center_focus_strong,
              color: AppColors.primary,
            ),
            label: 'Scan',
          ),

          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu, color: AppColors.primary),
            label: 'Recipes',
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
