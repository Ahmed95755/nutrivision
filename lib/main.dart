import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'core/service/recipe_matcher_service.dart';

import 'features/onboarbing/onboarding_page.dart';

import 'feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'feature/recipe_substitutes/presentation/ui/recipe_substitutes_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      kDebugMode) {
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
      );
    } catch (e) {
      debugPrint('Firebase App Check activation failed: $e');
    }
  }

  runApp(const NutriVisionApp());
}

class NutriVisionApp extends StatelessWidget {
  const NutriVisionApp({super.key});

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
        theme: AppTheme.lightTheme,

        home: const OnboardingPage(),

        routes: {
          '/recipe-substitutes': (context) => const RecipeSubstituteScreen(),
        },
      ),
    );
  }
}

class Nutrivision extends NutriVisionApp {
  const Nutrivision({super.key});
}
