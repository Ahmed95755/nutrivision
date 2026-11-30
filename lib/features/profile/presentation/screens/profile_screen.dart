
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_colors.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSigningOut = false;

  late Future<Map<String, dynamic>?> profileFuture;

  @override
  void initState() {
    super.initState();
    profileFuture = loadProfile();
  }

  // Load user health information from Firestore
  Future<Map<String, dynamic>?> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return document.data();
  }

  // Open edit screen and refresh data after saving
  Future<void> editProfile() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        profileFuture = loadProfile();
      });
    }
  }

  Future<void> signOut() async {
    if (isSigningOut) return;

    setState(() {
      isSigningOut = true;
    });

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/',
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to sign out. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName?.trim();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const SizedBox(height: 24),

              const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.lightGreen,
                child: Icon(
                  Icons.person_outline,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                displayName == null || displayName.isEmpty
                    ? 'NutriVision User'
                    : displayName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                user?.email ?? 'Not signed in',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              // Personal Information
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),

                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: AppColors.primary,
                      ),
                      title: const Text('Name'),
                      subtitle: Text(
                        displayName == null || displayName.isEmpty
                            ? 'Not provided'
                            : displayName,
                      ),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(
                        Icons.email_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text('Email'),
                      subtitle: Text(
                        user?.email ?? 'Not available',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Health Information
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Health Information',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              FutureBuilder<Map<String, dynamic>?>(
                future: profileFuture,

                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Text(
                      'Unable to load health information.',
                      style: TextStyle(color: AppColors.muted),
                    );
                  }

                  final data = snapshot.data;

                  final height = data?['heightCm'];
                  final weight = data?['weightKg'];
                  final goal = data?['goal'];

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),

                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.height,
                            color: AppColors.primary,
                          ),
                          title: const Text('Height'),
                          subtitle: Text(
                            height == null
                                ? 'Not provided'
                                : '$height cm',
                          ),
                        ),

                        const Divider(height: 1),

                        ListTile(
                          leading: const Icon(
                            Icons.monitor_weight_outlined,
                            color: AppColors.primary,
                          ),
                          title: const Text('Weight'),
                          subtitle: Text(
                            weight == null
                                ? 'Not provided'
                                : '$weight kg',
                          ),
                        ),

                        const Divider(height: 1),

                        ListTile(
                          leading: const Icon(
                            Icons.flag_outlined,
                            color: AppColors.primary,
                          ),
                          title: const Text('Nutrition Goal'),
                          subtitle: Text(
                            goal == null
                                ? 'Not provided'
                                : goal.toString(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Edit Profile Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: editProfile,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Sign Out Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: isSigningOut ? null : signOut,

                  icon: isSigningOut
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.logout),

                  label: Text(
                    isSigningOut ? 'Signing out...' : 'Sign Out',
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

