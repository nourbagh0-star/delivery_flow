import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';

void main() {
  group('Week 9: Notification System & Scheduled Delivery Tests', () {
    test('NotificationController state management and simulation', () {
      final controller = NotificationController.instance;

      expect(controller.notifications.isNotEmpty, isTrue);
      final initialCount = controller.notifications.length;

      // Push a new alert
      controller.pushNotification(
        title: 'Special VIP Gift 🎁',
        message: 'Claim your mystery reward voucher.',
        category: NotificationCategory.loyalty,
        showHeadsUp: true,
      );

      expect(controller.notifications.length, equals(initialCount + 1));
      expect(controller.latestHeadsUp?.title, equals('Special VIP Gift 🎁'));

      // Dismiss heads-up
      controller.dismissHeadsUp();
      expect(controller.latestHeadsUp, isNull);

      // Mark as read
      final firstNotif = controller.notifications.first;
      controller.markAsRead(firstNotif.id);
      expect(firstNotif.isRead, isTrue);

      // Mark all as read
      controller.markAllAsRead();
      expect(controller.unreadCount, equals(0));

      // Test simulation helper
      controller.simulateCourierAlert();
      expect(
        controller.notifications.first.title.contains('Alex Vance'),
        isTrue,
      );
    });

    testWidgets(
      'NotificationsScreen renders tabs and applies promo code to CartController',
      (tester) async {
        final cart = CartController();
        final controller = NotificationController.instance;

        // Add a promo notification
        controller.pushNotification(
          title: 'Flash Sale: 20% OFF 🍔',
          message:
              'Save 20% on any burger craving today. Use promo code TASTY20.',
          category: NotificationCategory.promo,
          promoCode: 'TASTY20',
          showHeadsUp: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const NotificationsScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Check AppBar and Tabs
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Orders'), findsOneWidget);
        expect(find.text('Offers'), findsOneWidget);
        expect(find.text('Account'), findsOneWidget);

        // Check Promo Card & Apply button
        expect(find.text('CODE: TASTY20'), findsWidgets);
        final applyButton = find.text('Apply to Cart').first;
        expect(applyButton, findsOneWidget);

        // Tap Apply to Cart
        await tester.tap(applyButton);
        await tester.pumpAndSettle();

        expect(cart.appliedPromo, equals('TASTY20'));
        expect(cart.promoDiscount, equals(6.00));

        // Tap Offers tab
        await tester.tap(find.text('Offers'));
        await tester.pumpAndSettle();
        expect(find.text('CODE: TASTY20'), findsWidgets);
      },
    );

    testWidgets(
      'CheckoutScreen supports Scheduled Delivery timing and window selection',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
        );
        await tester.pumpAndSettle();

        // Verify Delivery Timing header and cards
        expect(find.text('Delivery Timing'), findsOneWidget);
        expect(find.text('Now (ASAP)'), findsOneWidget);
        expect(find.text('Schedule Ahead'), findsOneWidget);

        // Initially in ASAP mode, so Standard & Priority cards exist
        expect(find.text('Standard'), findsOneWidget);
        expect(find.text('Priority ⚡'), findsOneWidget);

        // Switch to Schedule Ahead
        await tester.tap(find.text('Schedule Ahead'));
        await tester.pumpAndSettle();

        // Standard and Priority speed cards should be hidden
        expect(find.text('Standard'), findsNothing);

        // Date and window selectors should appear
        expect(find.text('Select Delivery Date'), findsOneWidget);
        expect(find.text('Select Delivery Window'), findsOneWidget);
        expect(find.text('Tomorrow'), findsOneWidget);
        expect(find.text('6:00 PM - 6:30 PM'), findsOneWidget);

        // Select Tomorrow
        await tester.tap(find.text('Tomorrow'));
        await tester.pumpAndSettle();

        // Select 6:00 PM - 6:30 PM
        await tester.tap(find.text('6:00 PM - 6:30 PM'), warnIfMissed: false);
        await tester.pumpAndSettle();

        // Switch back to Now (ASAP)
        await tester.tap(find.text('Now (ASAP)'));
        await tester.pumpAndSettle();

        expect(find.text('Standard'), findsOneWidget);
        expect(find.text('Priority ⚡'), findsOneWidget);
      },
    );
  });
}
