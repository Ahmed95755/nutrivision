import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/service/recipe_matcher_service.dart';

import 'features/onboarbing/onboarding_page.dart';
import 'features/home/presentation/pages/home_page.dart';

import 'feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'feature/recipe_substitutes/presentation/ui/recipe_substitutes_screen.dart';

class NutriVisionApp extends StatelessWidget {
  final bool useGoogleFonts;

  const NutriVisionApp({super.key, this.useGoogleFonts = true});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ScanCubit>(
          create: (_) => ScanCubit(ScanRepo(RecipeMatcherService())),
        ),
      ],

      child: MaterialApp(
        title: 'NutriVision',

        debugShowCheckedModeBanner: false,

        theme: AppTheme.buildLightTheme(useGoogleFonts: useGoogleFonts),

        home: const OnboardingPage(),

        routes: {
          '/home': (context) => const HomePage(),

          '/recipe-substitutes': (context) => const RecipeSubstituteScreen(),
        },
      ),
    );
  }
}

class Nutrivision extends NutriVisionApp {
  const Nutrivision({super.key});
}
