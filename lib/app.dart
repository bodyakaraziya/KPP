import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/profile/providers/settings_provider.dart';

class FishLogApp extends StatelessWidget {
  const FishLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return MaterialApp(
      title: 'FishLog — Щоденник риболовлі',
      debugShowCheckedModeBanner: false,
      theme: settings.isDarkTheme ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
