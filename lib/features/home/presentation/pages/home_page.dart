import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(children: [
              const CircleAvatar(backgroundColor: AppColors.lightGreen, child: Icon(Icons.eco_outlined, color: AppColors.primary)),
              const SizedBox(width: 10),
              const Expanded(child: Text('NutriVision AI', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary))),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
            ]),
            const SizedBox(height: AppSpacing.lg),
            Text('Good morning!', style: AppTextStyles.heading),
            const SizedBox(height: 4),
            const Text('Let’s make today a healthy one.', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.lightGreen, Color(0xFFF1F5E9)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Eat well.\nFeel better.', style: TextStyle(fontSize: 21, height: 1.2, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  SizedBox(height: 8),
                  Text('Small choices make a difference.', style: TextStyle(fontSize: 12, color: AppColors.text)),
                ])),
                CircleAvatar(radius: 44, backgroundColor: Colors.white70, child: Icon(Icons.ramen_dining_outlined, size: 48, color: AppColors.secondary)),
              ]),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Daily nutrition', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 14),
                const Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('0', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  SizedBox(width: 6),
                  Padding(padding: EdgeInsets.only(bottom: 5), child: Text('/ 2,000 kcal', style: TextStyle(color: AppColors.muted))),
                  Spacer(),
                  Text('2,000 left', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600, fontSize: 12)),
                ]),
                const SizedBox(height: 10),
                const ClipRRect(borderRadius: BorderRadius.all(Radius.circular(20)), child: LinearProgressIndicator(value: 0, minHeight: 9, backgroundColor: AppColors.lightGreen)),
                const SizedBox(height: 14),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _Macro(label: 'Protein', value: '0 g'), _Macro(label: 'Carbs', value: '0 g'), _Macro(label: 'Fat', value: '0 g'),
                ]),
              ]),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Today’s meals', style: AppTextStyles.sectionTitle),
              TextButton(onPressed: () {}, child: const Text('See all')),
            ]),
            const _MealTile(icon: Icons.breakfast_dining_outlined, title: 'Breakfast', subtitle: 'Add your breakfast'),
            const SizedBox(height: 8),
            const _MealTile(icon: Icons.lunch_dining_outlined, title: 'Lunch', subtitle: 'Add your lunch'),
            const SizedBox(height: 8),
            const _MealTile(icon: Icons.dinner_dining_outlined, title: 'Dinner', subtitle: 'Add your dinner'),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () {  },
              icon: const Icon(Icons.add), label: const Text('Add meal'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {  },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.center_focus_weak), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'AI Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text)),
    const SizedBox(height: 3),
    Text(label, style: AppTextStyles.caption),
  ]);
}

class _MealTile extends StatelessWidget {
  const _MealTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      CircleAvatar(backgroundColor: AppColors.lightGreen, child: Icon(icon, color: AppColors.primary)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.text)),
        const SizedBox(height: 3),
        Text(subtitle, style: AppTextStyles.caption),
      ])),
      const Text('— kcal', style: TextStyle(fontSize: 12, color: AppColors.muted)),
    ]),
  );
}
