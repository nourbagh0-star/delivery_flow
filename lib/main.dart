import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/core/theme/theme_controller.dart';
import 'package:delivery_flow/features/shell/presentation/screens/main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DeliveryFlowApp());
}

class DeliveryFlowApp extends StatelessWidget {
  const DeliveryFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController();

    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'DeliveryFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,
          home: const MainNavigationShell(),
        );
      },
    );
  }
}
