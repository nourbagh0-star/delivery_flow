import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/refund/data/models/order_incident.dart';
import 'package:delivery_flow/features/refund/presentation/controllers/refund_controller.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';
import 'package:delivery_flow/features/refund/presentation/screens/wallet_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/help_center_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_help_sheet.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  group('Week 12: Instant Self-Service Help & Refund Portal Tests', () {
    setUp(() {
      NotificationController.instance.dismissHeadsUp();
      RefundController.instance.resetForTesting();
    });

    tearDown(() {
      NotificationController.instance.dismissHeadsUp();
      RefundController.instance.resetForTesting();
    });

    test(
      'RefundController calculates instant credit with 10% bonus and tracks wallet',
      () {
        final controller = RefundController.instance;

        expect(controller.walletBalance, equals(15.00));
        expect(controller.transactions.length, equals(1));

        // Submit incident with Instant Wallet Credit
        final incident = controller.submitIncident(
          orderId: '#DF-8924',
          restaurantName: 'Artisan Burger Co.',
          type: IncidentType.missingItems,
          affectedItems: const [
            IncidentAffectedItem(
              name: 'Truffle & Bacon Wagyu Burger',
              quantity: 2,
              unitPrice: 16.50,
            ),
          ],
          notes: 'Burger was missing from the bag',
          hasPhotoAttached: true,
          photoName: 'bag_receipt.jpg',
          resolution: ResolutionOption.walletCredit,
        );

        // Raw items: 2 * 16.50 = 33.00
        expect(incident.itemsRefundAmount, equals(33.00));
        // 10% bonus: 3.30
        expect(incident.bonusCreditAmount, equals(3.30));
        // Total: 36.30
        expect(incident.totalCompensationAmount, equals(36.30));
        expect(incident.status, equals(IncidentStatus.resolved));

        // Wallet balance updated: 15.00 + 36.30 = 51.30
        expect(controller.walletBalance, equals(51.30));
        expect(controller.transactions.length, equals(2));
        expect(controller.transactions.first.amount, equals(36.30));
        expect(
          controller.transactions.first.relatedCaseId,
          equals(incident.id),
        );

        // Test spending wallet balance
        final spendSuccess = controller.spendWalletBalance(
          20.00,
          description: 'Order #DF-9901',
        );
        expect(spendSuccess, isTrue);
        expect(controller.walletBalance, equals(31.30));

        // Test spending more than balance
        final spendFail = controller.spendWalletBalance(
          100.00,
          description: 'Expensive order',
        );
        expect(spendFail, isFalse);
        expect(controller.walletBalance, equals(31.30));
      },
    );

    test(
      'RefundController handles Original Payment and Priority Redelivery',
      () {
        final controller = RefundController.instance;

        // Card refund
        final cardIncident = controller.submitIncident(
          orderId: '#DF-7812',
          restaurantName: 'Green Bowl Salad Co.',
          type: IncidentType.damagedPackaging,
          affectedItems: const [
            IncidentAffectedItem(
              name: 'Avocado Green Goddess Bowl',
              quantity: 1,
              unitPrice: 13.00,
            ),
          ],
          notes: 'Dressing leaked all over bag',
          hasPhotoAttached: true,
          resolution: ResolutionOption.originalPayment,
        );

        expect(cardIncident.itemsRefundAmount, equals(13.00));
        expect(cardIncident.bonusCreditAmount, equals(0.0));
        // Wallet balance should NOT change for original payment method
        expect(controller.walletBalance, equals(15.00));

        // Priority Redelivery
        final redeliveryIncident = controller.submitIncident(
          orderId: '#DF-6651',
          restaurantName: 'Pizzeria Napoli',
          type: IncidentType.wrongItems,
          affectedItems: const [
            IncidentAffectedItem(
              name: 'Woodfired Margherita DOC',
              quantity: 1,
              unitPrice: 16.00,
            ),
          ],
          notes: 'Received mushroom pizza instead',
          hasPhotoAttached: false,
          resolution: ResolutionOption.priorityRedelivery,
        );

        expect(
          redeliveryIncident.status,
          equals(IncidentStatus.redeliveryDispatched),
        );
        expect(controller.walletBalance, equals(15.00));
      },
    );

    testWidgets('WalletScreen renders balance card and transaction history', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const WalletScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('DeliveryFlow Wallet'), findsOneWidget);
      expect(find.text('TOTAL WALLET BALANCE'), findsOneWidget);
      expect(find.text(r'$15.00'), findsOneWidget);
      expect(find.text('VIP Welcome Credit'), findsOneWidget);

      // Tap info icon
      await tester.tap(find.byTooltip('Wallet Info'));
      await tester.pumpAndSettle();
      expect(find.text('About Wallet Credits'), findsOneWidget);
      await tester.tap(find.text('Got It'));
      await tester.pumpAndSettle();

      NotificationController.instance.dismissHeadsUp();
    });

    testWidgets(
      'RefundPortalScreen completes 4-step incident report with instant credit',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const RefundPortalScreen(orderId: '#DF-8924'),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: Issue Type
        expect(find.text('Self-Service Help & Refunds'), findsOneWidget);
        expect(find.text('Step 1 of 4'), findsOneWidget);
        expect(find.text('What went wrong with your order?'), findsOneWidget);
        expect(find.text('Damaged or Spilled'), findsOneWidget);

        // Select Damaged or Spilled
        await tester.tap(find.text('Damaged or Spilled'));
        await tester.pumpAndSettle();

        // Proceed to Step 2
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 2: Item Picker
        expect(find.text('Step 2 of 4'), findsOneWidget);
        expect(find.text('Which items were affected?'), findsOneWidget);
        expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);

        // Proceed to Step 3
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 3: Proof & Notes
        expect(find.text('Step 3 of 4'), findsOneWidget);
        expect(find.text('Add Proof & Context'), findsOneWidget);

        // Attach simulated photo proof
        await tester.tap(find.text('Attach Photo Proof'));
        await tester.pumpAndSettle();
        expect(find.textContaining('spilled_meal_proof'), findsOneWidget);

        // Dismiss floating snackbar so it does not block the bottom button
        ScaffoldMessenger.of(
          tester.element(find.byType(RefundPortalScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        // Proceed to Step 4
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 4: Resolution Choice
        expect(find.text('Step 4 of 4'), findsOneWidget);
        expect(find.text('Choose Your Resolution'), findsOneWidget);
        expect(find.text('Instant Wallet Credit'), findsOneWidget);
        expect(find.text('Original Payment Method'), findsOneWidget);
        expect(find.text('Priority Courier Redelivery'), findsOneWidget);

        // Submit Claim
        final claimFinder = find.textContaining('Claim');
        expect(claimFinder, findsOneWidget);
        await tester.tap(claimFinder);
        await tester.pumpAndSettle();

        // Verify Success Dialog
        expect(find.text('Incident Resolved!'), findsOneWidget);
        expect(find.textContaining('Case CASE-'), findsOneWidget);
        expect(find.text('Open Wallet'), findsOneWidget);

        // Tap Done
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'OrderReceiptScreen Report Issue button opens RefundPortalScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderReceiptScreen(orderId: '#DF-8924'),
          ),
        );
        await tester.pumpAndSettle();

        final reportButton = find.text('Report Issue or Request Refund');
        expect(reportButton, findsOneWidget);

        await tester.tap(reportButton);
        await tester.pumpAndSettle();

        expect(find.byType(RefundPortalScreen), findsOneWidget);
        expect(find.text('What went wrong with your order?'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets('HelpCenterScreen has Self-Service Refund Portal quick card', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const HelpCenterScreen()),
      );
      await tester.pumpAndSettle();

      final helpCenterRefundCard = find.text(
        'Self-Service Issue & Refund Portal',
      );
      expect(helpCenterRefundCard, findsOneWidget);

      await tester.tap(helpCenterRefundCard);
      await tester.pumpAndSettle();
      expect(find.byType(RefundPortalScreen), findsOneWidget);

      NotificationController.instance.dismissHeadsUp();
    });

    testWidgets(
      'ProfileScreen renders DeliveryFlow Wallet tile and navigates to WalletScreen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const ProfileScreen()),
        );
        await tester.pumpAndSettle();

        final walletTile = find.text('DeliveryFlow Wallet');
        expect(walletTile, findsOneWidget);

        await tester.tap(walletTile);
        await tester.pumpAndSettle();
        expect(find.byType(WalletScreen), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets('OrderHelpSheet has Report Issue & Instant Refund option', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final order = DeliveryOrder.sampleActiveOrder;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: OrderHelpSheet(order: order)),
        ),
      );
      await tester.pumpAndSettle();

      final refundOption = find.text('Report Issue & Instant Refund');
      expect(refundOption, findsOneWidget);

      await tester.tap(refundOption);
      await tester.pumpAndSettle();

      expect(find.byType(RefundPortalScreen), findsOneWidget);

      NotificationController.instance.dismissHeadsUp();
    });
  });
}
