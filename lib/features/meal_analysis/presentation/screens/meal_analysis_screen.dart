import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../data/models/meal_analysis_model.dart';
import '../../data/services/meal_analysis_service.dart';
import '../../data/services/meal_save_service.dart';

import '../widgets/meal_input.dart';
import '../widgets/meal_image_picker.dart';
import '../widgets/nutrition_result_card.dart';

enum _BackendStatus { checking, connected, offline }

class MealAnalysisScreen extends StatefulWidget {
  final Widget Function(BuildContext, MealAnalysisModel)?
  alternativesPageBuilder;

  const MealAnalysisScreen({super.key, this.alternativesPageBuilder});

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen> {
  final TextEditingController mealController = TextEditingController();

  final MealAnalysisService mealService = MealAnalysisService();

  final ImagePicker imagePicker = ImagePicker();

  Uint8List? imageBytes;

  MealAnalysisModel? result;
  MealAnalysisModel? editedResult;

  MealAnalysisModel? get finalMeal =>
      result == null ? null : editedResult ?? result;

  bool isLoading = false;
  bool isPicking = false;
  bool isSaving = false;
  bool isSaved = false;
  String? mealType;
  MealSaveTarget? saveTarget;
  String? saveMessage;
  final mealSaveService = const MealSaveService();

  bool get isBusy => isLoading || isPicking || isSaving;

  void clearSaveState() {
    isSaved = false;
    mealType = null;
    saveTarget = null;
    saveMessage = null;
  }

  Future<void> saveMeal() async {
    final meal = finalMeal;
    final type = mealType;
    if (isBusy ||
        isSaved ||
        meal == null ||
        meal.ingredients.isEmpty ||
        type == null) {
      return;
    }

    setState(() {
      isSaving = true;
      saveMessage = null;
    });
    try {
      final target = saveTarget ??= mealSaveService.createTarget();
      await mealSaveService.saveMeal(
        target: target,
        analysis: meal,
        mealType: type,
      );
      if (!mounted) return;
      setState(() {
        isSaved = true;
        saveMessage = 'Meal saved successfully.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        saveMessage = error is MealSaveException
            ? error.message
            : 'Unable to save meal. Please try again.';
      });
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  void openAlternatives() {
    final meal = finalMeal;
    final builder = widget.alternativesPageBuilder;
    if (isBusy || meal == null || meal.ingredients.isEmpty || builder == null) {
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (context) => builder(context, meal)),
    );
  }

  String? errorMessage;

  _BackendStatus backendStatus = _BackendStatus.checking;

  @override
  void initState() {
    super.initState();
    checkBackend();
  }

  Future<void> checkBackend() async {
    if (!mounted) return;

    setState(() {
      backendStatus = _BackendStatus.checking;
    });

    final client = http.Client();
    var status = _BackendStatus.offline;

    try {
      final response = await client
          .get(
            Uri.parse('${MealAnalysisService.baseUrl}/api/health'),
            headers: {'ngrok-skip-browser-warning': '1'},
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map && data['status'] == 'online') {
          status = _BackendStatus.connected;
        }
      }
    } catch (_) {
      status = _BackendStatus.offline;
    } finally {
      client.close();
    }

    if (!mounted) return;

    setState(() {
      backendStatus = status;
    });
  }

  Future<void> pickImage(ImageSource source) async {
    if (isBusy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isPicking = true;
      errorMessage = null;
    });

    try {
      final XFile? image = await imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null || !mounted) return;

      final size = await image.length();

      if (size > 10 * 1024 * 1024) {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Please select an image smaller than 10 MB.';
        });

        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty) {
        setState(() {
          errorMessage = 'The selected image is empty.';
        });
        return;
      }

      setState(() {
        imageBytes = bytes;
        result = null;
        editedResult = null;
        clearSaveState();
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to open the camera or select an image.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isPicking = false;
        });
      }
    }
  }

  void removeImage() {
    if (isBusy) return;
    setState(() {
      imageBytes = null;
      result = null;
      editedResult = null;
      clearSaveState();
      errorMessage = null;
    });
  }

  Future<void> analyzeMeal() async {
    if (isBusy) return;

    final meal = mealController.text.trim();

    if (meal.isEmpty && imageBytes == null) {
      setState(() {
        errorMessage = 'Please select a photo or describe your meal.';
        result = null;
        editedResult = null;
        clearSaveState();
      });

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      result = null;
      editedResult = null;
      clearSaveState();
      errorMessage = null;
    });

    try {
      final analysis = await mealService.analyzeMeal(
        meal,
        imageBytes: imageBytes,
      );

      if (!mounted) return;

      setState(() {
        result = analysis;
        editedResult = null;
        clearSaveState();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e is MealAnalysisException
            ? e.message
            : 'Unable to analyze your meal. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void resetMeal() {
    if (isBusy) return;
    mealController.clear();

    setState(() {
      imageBytes = null;
      result = null;
      editedResult = null;
      clearSaveState();
      errorMessage = null;
    });
  }

  void onMealChanged(String value) {
    if (isBusy) return;
    if (result != null || errorMessage != null) {
      setState(() {
        result = null;
        editedResult = null;
        clearSaveState();
        errorMessage = null;
      });
    }
  }

  @override
  void dispose() {
    mealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        centerTitle: true,
        title: const Text('Meal Analysis', style: AppTextStyles.heading),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(),

                  const SizedBox(height: AppSpacing.md),

                  buildBackendStatus(),

                  const SizedBox(height: AppSpacing.lg),

                  MealImagePicker(
                    imageBytes: imageBytes,
                    isBusy: isBusy,

                    onCamera: () {
                      pickImage(ImageSource.camera);
                    },

                    onGallery: () {
                      pickImage(ImageSource.gallery);
                    },

                    onRemove: removeImage,
                  ),

                  if (isPicking) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Center(
                      child: Text(
                        'Opening image picker...',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),

                  const Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.border)),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: Text(
                          'OR / ADD DETAILS',
                          style: AppTextStyles.caption,
                        ),
                      ),

                      Expanded(child: Divider(color: AppColors.border)),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  MealInput(
                    controller: mealController,
                    isLoading: isBusy,
                    onChanged: onMealChanged,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  const Text(
                    'Description is optional when a photo is selected.',
                    style: AppTextStyles.caption,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  buildAnalyzeButton(),

                  if (isLoading) ...[
                    const SizedBox(height: AppSpacing.lg),

                    const Center(
                      child: Text(
                        'Analyzing your meal...',
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],

                  if (errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    buildErrorMessage(),
                  ],

                  if (finalMeal != null) ...[
                    const SizedBox(height: AppSpacing.lg),

                    AbsorbPointer(
                      absorbing: isSaving || isSaved,
                      child: NutritionResultCard(
                        analysis: result!,
                        onChanged: (updatedMeal) {
                          setState(() {
                            editedResult = updatedMeal;
                            saveMessage = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    buildMealActions(),

                    const SizedBox(height: AppSpacing.md),

                    buildResetButton(),
                  ],

                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMealActions() {
    final hasIngredients = finalMeal?.ingredients.isNotEmpty ?? false;
    final alternativesAvailable = widget.alternativesPageBuilder != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Meal Type', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: mealType,
              hint: const Text('Select meal type'),
              items: const [
                DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
                DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
                DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
                DropdownMenuItem(value: 'snack', child: Text('Snack')),
              ],
              onChanged: isBusy || isSaved
                  ? null
                  : (value) {
                      setState(() {
                        mealType = value;
                        saveMessage = null;
                      });
                    },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: isBusy || isSaved || !hasIngredients || mealType == null
                ? null
                : saveMeal,
            icon: isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isSaved ? Icons.check_circle_outline : Icons.save_outlined,
                  ),
            label: Text(
              isSaving
                  ? 'Saving...'
                  : isSaved
                  ? 'Meal Saved'
                  : 'Save Meal',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
            ),
          ),
        ),
        if (saveMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            saveMessage!,
            style: TextStyle(color: isSaved ? AppColors.primary : Colors.red),
          ),
        ],
        if (isSaved) ...[
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Saved meals cannot be edited here. Analyze another meal to start again.',
            style: AppTextStyles.caption,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: isBusy || !hasIngredients || !alternativesAvailable
                ? null
                : openAlternatives,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Suggest Healthy Alternatives'),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary),
          ),
        ),
        if (!alternativesAvailable)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              'Alternatives screen will be available after team integration.',
              style: AppTextStyles.caption,
            ),
          ),
      ],
    );
  }

  Widget buildBackendStatus() {
    final isChecking = backendStatus == _BackendStatus.checking;

    final (label, color, icon) = switch (backendStatus) {
      _BackendStatus.checking => (
        'Checking connection...',
        AppColors.muted,
        Icons.sync,
      ),
      _BackendStatus.connected => (
        'Backend Connected',
        AppColors.primary,
        Icons.wifi,
      ),
      _BackendStatus.offline => ('Backend Offline', Colors.red, Icons.wifi_off),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          if (isChecking)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  'Server connection only, not AI quota.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isChecking ? null : checkBackend,
            tooltip: 'Check backend connection',
            icon: const Icon(Icons.refresh),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),

      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(
              Icons.document_scanner_outlined,
              size: 28,
              color: AppColors.surface,
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          const Text('Scan Your Meal', style: AppTextStyles.heading),

          const SizedBox(height: AppSpacing.sm),

          const Text(
            'Take a photo or describe your meal to explore its nutrition.',
            style: AppTextStyles.body,
          ),

          const SizedBox(height: AppSpacing.md),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),

            child: const Text(
              'AI Nutrition Assistant',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,

      child: ElevatedButton.icon(
        onPressed: isBusy ? null : analyzeMeal,

        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.auto_awesome),

        label: Text(
          isLoading ? 'Analyzing...' : 'Analyze Meal',
          style: AppTextStyles.button,
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.secondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget buildErrorMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),

          const SizedBox(width: AppSpacing.sm),

          Expanded(
            child: Text(
              errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResetButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,

      child: OutlinedButton.icon(
        onPressed: isBusy ? null : resetMeal,

        icon: const Icon(Icons.refresh),

        label: const Text('Analyze Another Meal'),

        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
