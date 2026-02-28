import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'config/routes.dart';

class MfgApp extends StatelessWidget {
  const MfgApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MFG Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
