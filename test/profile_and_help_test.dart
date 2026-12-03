import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/help_center_screen.dart';

void main() {
  group('EditProfileScreen and HelpCenterScreen Tests', () {
    testWidgets('EditProfileScreen renders form fields and dietary chips', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: EditProfileScreen(
            currentName: 'Nour Developer',
            currentEmail: 'nour@example.com',
            currentPhone: '+1 555-0199',
          ),
        ),
      );

      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Dietary Preferences & Allergens'), findsOneWidget);
      expect(find.text('Halal 🥩'), findsOneWidget);
      expect(find.text('Vegan 🌱'), findsOneWidget);
      expect(find.text('Save Changes', skipOffstage: false), findsOneWidget);

      // Tap Vegan chip
      await tester.tap(find.text('Vegan 🌱'), warnIfMissed: false);
      await tester.pumpAndSettle();
    });

    testWidgets('HelpCenterScreen renders FAQs and live chat dialog', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HelpCenterScreen()));

      expect(find.text('Help & Support Center'), findsOneWidget);
      expect(find.text('Live Chat'), findsOneWidget);
      expect(find.text('Call Support'), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(
        find.text('How do I track my delivery in real time?'),
        findsOneWidget,
      );

      // Open live chat dialog
      await tester.tap(find.text('Live Chat'));
      await tester.pumpAndSettle();

      expect(find.text('24/7 Priority Support'), findsOneWidget);
      expect(find.text('Reply in Chat'), findsOneWidget);
    });
  });
}
