import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:nutrivision/core/themes/app_colors.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_cubit.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/cubit/recpie_state.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/widgets/recipe_substitutes_body.dart';
import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/widgets/scan_empty_state.dart';

class RecipeSubstituteScreen extends StatelessWidget {
  final VoidCallback? onScanRequested;

  const RecipeSubstituteScreen({super.key, this.onScanRequested});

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
              _ => _buildInitialState(),
            };
          },
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 80,
              color: AppColors.primaryDark,
            ),
            const SizedBox(height: 24),
            const Text(
              'Discover healthy alternatives for your meal',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Analyze your meal first to get suitable healthy recipes for the available ingredients.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.6),
            ),
            if (onScanRequested != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onScanRequested,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Analyze Meal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ],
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
      automaticallyImplyLeading: false,
      leading: onScanRequested != null
          ? null
          : IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              color: AppColors.primaryDark,
              onPressed: () {
                Navigator.of(context).maybePop();
              },
            ),
      title: const Text(
        'Analyze Meal and Discover Alternatives',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class RecipeAlternativesEntry extends StatefulWidget {
  final List<String> ingredientNames;

  const RecipeAlternativesEntry({super.key, required this.ingredientNames});

  @override
  State<RecipeAlternativesEntry> createState() =>
      _RecipeAlternativesEntryState();
}

class _RecipeAlternativesEntryState extends State<RecipeAlternativesEntry> {
  bool _started = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ScanCubit>().analyzeIngredientNames(widget.ingredientNames);

      setState(() {
        _started = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryDark),
        ),
      );
    }

    return const RecipeSubstituteScreen();
  }
}
