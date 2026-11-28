

import 'features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';

class NutriVisionApp extends StatelessWidget {
  const NutriVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriVision',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      home: const HomeScreen(),
        
      );
    
  }
}

