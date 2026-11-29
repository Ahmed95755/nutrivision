import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/widgets/recipe_substitutes_body.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/widgets/scan_empty_state.dart';

class RecipeSubstituteScreen extends StatelessWidget {
  const RecipeSubstituteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(context),
        body: BlocBuilder<ScanCubit, ScanState>(
          builder: (context, state) {
            return switch (state) {
              ScanLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              ),
              ScanEmpty(:final message) => ScanEmptyState(message: message),
              ScanFailure(:final errorMessage) => ScanEmptyState(
                message: errorMessage,
              ),
              ScanSuccess() => RecipeSubstitutesBody(state: state),
              _ => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: AppColors.primaryDark,
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'تحليل الوجبة والبدائل',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
