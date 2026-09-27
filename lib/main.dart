import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/presentation/screens/main_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DeliveryFlowApp());
}

class DeliveryFlowApp extends StatelessWidget {
  const DeliveryFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DeliveryFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigationShell(),
    );
  }
}
