import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/theme_controller.dart';
import 'package:delivery_flow/features/history/presentation/screens/order_history_screen.dart';

void main() {
  group('ThemeController and OrderHistory Tests', () {
    test('ThemeController toggles between light and dark modes', () {
      final controller = ThemeController();

      controller.toggleTheme(true);
      expect(controller.isDarkMode, isTrue);
      expect(controller.themeMode, ThemeMode.dark);

      controller.toggleTheme(false);
      expect(controller.isDarkMode, isFalse);
      expect(controller.themeMode, ThemeMode.light);
    });

    testWidgets('OrderHistoryScreen renders filter chips and active order card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: OrderHistoryScreen(),
        ),
      );

      expect(find.text('All Orders'), findsOneWidget);
      expect(find.text('Active (1)'), findsOneWidget);
      expect(find.text('Artisan Burger Co.'), findsOneWidget);
      expect(find.text('Track Live'), findsOneWidget);
    });
  });
}
