import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/service/recipe_matcher_service.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/data/repo/recpie_repo.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/recipe_substitutes_screen.dart';
import 'package:nutrivision/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidDebugProvider(),
    );
  } catch (e) {
    debugPrint('Firebase App Check activation failed: $e');
  }

  runApp(const Nutrivision());
}

class Nutrivision extends StatelessWidget {
  const Nutrivision({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ScanCubit>(
          create: (_) => ScanCubit(ScanRepo(RecipeMatcherService())),
        ),
        // تقدر تضيف هنا باقي الـ Cubits بتاعة التيم (AuthCubit, HomeCubit, ChatCubit)
      ],
      child: MaterialApp(
        title: 'NutriVision',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryDark,
            surface: AppColors.surface,
          ),
        ),
        home: const RecipeSubstituteScreen(),
      ),
    );
  }
}
