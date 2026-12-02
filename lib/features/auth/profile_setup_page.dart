import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'auth_button.dart';
import 'auth_text_field.dart';
import 'data/models/user_model.dart';
import '../home/presentation/pages/home_page.dart';

class ProfileSetupPage extends StatefulWidget {
  final String? initialName;

  const ProfileSetupPage({super.key, this.initialName});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String _selectedGoal = 'Maintain Weight';
  bool _isSaving = false;

  final List<String> _goals = const [
    'Lose Weight',
    'Maintain Weight',
    'Gain Muscle',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text:
          widget.initialName ??
          FirebaseAuth.instance.currentUser?.displayName ??
          '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your name';
    }
    return null;
  }

  String? _validateNumber(
    String? value, {
    required String label,
    required double min,
    required double max,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your $label';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < min || parsed > max) {
      return 'Enter a valid $label ($min - $max)';
    }
    return null;
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No signed-in user found. Please log in first.',
            style: TextStyle(fontFamily: 'Inter', fontSize: 12),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final name = _nameController.text.trim();
      final heightCm = double.parse(_heightController.text.trim());
      final weightKg = double.parse(_weightController.text.trim());

      await currentUser.updateDisplayName(name);

      final updatedUser = UserModel(
        uid: currentUser.uid,
        name: name,
        email: currentUser.email ?? '',
        heightCm: heightCm,
        weightKg: weightKg,
        goal: _selectedGoal,
        createdAt: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .set(updatedUser.toMap(), SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile saved successfully!',
            style: TextStyle(fontFamily: 'Inter', fontSize: 12),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? 'Failed to save profile.',
            style: const TextStyle(fontFamily: 'Inter', fontSize: 12),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        title: const Text(
          'Profile Setup',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personalize NutriVision',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Add your basic measurements and nutrition goal so we can tailor your experience.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AuthTextField(
                  label: 'Full Name',
                  hintText: 'Enter your name',
                  controller: _nameController,
                  validator: _validateName,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.muted,
                    size: 20,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Height (cm)',
                  hintText: 'e.g. 175',
                  controller: _heightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (val) =>
                      _validateNumber(val, label: 'height', min: 50, max: 260),
                  prefixIcon: const Icon(
                    Icons.height,
                    color: AppColors.muted,
                    size: 20,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Weight (kg)',
                  hintText: 'e.g. 72',
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _saveProfile(),
                  validator: (val) =>
                      _validateNumber(val, label: 'weight', min: 20, max: 350),
                  prefixIcon: const Icon(
                    Icons.monitor_weight_outlined,
                    color: AppColors.muted,
                    size: 20,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Nutrition Goal',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: _goals.map((goal) {
                    final isSelected = _selectedGoal == goal;
                    return ChoiceChip(
                      label: Text(
                        goal,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppColors.surface
                              : AppColors.text,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedGoal = goal);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthButton(
                  text: 'Save Profile',
                  isLoading: _isSaving,
                  onPressed: _saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
