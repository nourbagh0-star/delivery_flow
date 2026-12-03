import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/group_order/data/models/group_order_session.dart';
import 'package:delivery_flow/features/group_order/presentation/controllers/group_order_controller.dart';
import 'package:delivery_flow/features/group_order/presentation/screens/group_order_screen.dart';
import 'package:delivery_flow/features/cart/presentation/screens/cart_screen.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  group('Week 10: Collaborative Group Ordering Hub & Bill Splitting Tests', () {
    setUp(() {
      NotificationController.instance.dismissHeadsUp();
      GroupOrderController.instance.cancelGroupOrder();
    });

    tearDown(() {
      NotificationController.instance.dismissHeadsUp();
      GroupOrderController.instance.cancelGroupOrder();
    });

    test('GroupOrderController session lifecycle and math verification', () {
      final controller = GroupOrderController.instance;

      expect(controller.isGroupOrderActive, isFalse);

      // Start group order
      controller.startGroupOrder(restaurantName: 'Artisan Burger Co.');
      expect(controller.isGroupOrderActive, isTrue);

      final session = controller.session!;
      expect(session.restaurantName, equals('Artisan Burger Co.'));
      expect(session.members.length, equals(2)); // Host + Sarah
      expect(session.groupCode.startsWith('DF-'), isTrue);

      // Test payment policy switching
      controller.setPaymentPolicy(PaymentPolicy.splitEvenly);
      expect(session.paymentPolicy, equals(PaymentPolicy.splitEvenly));

      // Test spending limits
      controller.setSpendingLimit(30.0);
      expect(session.spendingLimitPerPerson, equals(30.0));

      // Test guest join simulation
      controller.simulateGuestJoin('David Kim');
      expect(session.members.length, equals(3));
      expect(session.members.last.name, equals('David Kim'));

      // Test guest adding dish
      final initialItemCount = session.totalItemsCount;
      controller.simulateGuestAddingDish();
      expect(session.totalItemsCount, greaterThan(initialItemCount));

      // Test ready status toggle
      final sarah = session.members.firstWhere((m) => m.name == 'Sarah Chen');
      final initialReady = sarah.isReady;
      controller.toggleMemberReady(sarah.id);
      expect(sarah.isReady, equals(!initialReady));

      // Test locking cart
      controller.lockGroupCart();
      expect(session.isLocked, isTrue);

      // Cancel
      controller.cancelGroupOrder();
      expect(controller.isGroupOrderActive, isFalse);
    });

    testWidgets(
      'GroupOrderScreen renders code, policy toggles, and member list',
      (tester) async {
        final controller = GroupOrderController.instance;
        controller.startGroupOrder(restaurantName: 'Artisan Burger Co.');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const GroupOrderScreen(restaurantName: 'Artisan Burger Co.'),
          ),
        );
        await tester.pumpAndSettle();

        // Check Group Code and Header
        expect(find.text('Group Order'), findsOneWidget);
        expect(find.text('GROUP ORDER CODE'), findsOneWidget);
        expect(find.text(controller.session!.groupCode), findsOneWidget);

        // Check Policies
        expect(find.text('Host Pays All'), findsOneWidget);
        expect(find.text('Split Evenly'), findsOneWidget);
        expect(find.text('Pay for Yourself'), findsOneWidget);

        // Switch to Split Evenly
        await tester.tap(find.text('Split Evenly'));
        await tester.pumpAndSettle();
        expect(
          controller.session!.paymentPolicy,
          equals(PaymentPolicy.splitEvenly),
        );

        // Check Members
        expect(find.text('You (Host)'), findsOneWidget);
        expect(find.text('Sarah Chen'), findsOneWidget);

        // Check Checkout button
        expect(find.text('Lock & Checkout'), findsOneWidget);
        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'CartScreen and CheckoutScreen display Group Order banners and summary',
      (tester) async {
        final controller = GroupOrderController.instance;
        controller.startGroupOrder(restaurantName: 'Artisan Burger Co.');

        // Test CartScreen shows active group
        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CartScreen()),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Group Order: ${controller.session!.groupCode}'),
          findsOneWidget,
        );
        expect(find.text('Manage'), findsOneWidget);

        // Test CheckoutScreen displays Group Order Summary
        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Group Order: ${controller.session!.groupCode}'),
          findsOneWidget,
        );
        expect(find.textContaining('members'), findsWidgets);
        NotificationController.instance.dismissHeadsUp();
      },
    );
  });
}
