import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/receipt/data/models/order_receipt.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/widgets/courier_tip_sheet.dart';
import 'package:delivery_flow/features/history/presentation/screens/order_history_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  group('Week 11: Digital Itemized Tax Receipts & Invoice Hub Tests', () {
    setUp(() {
      NotificationController.instance.dismissHeadsUp();
    });

    tearDown(() {
      NotificationController.instance.dismissHeadsUp();
    });

    test(
      'OrderReceipt and OrderReceiptItem data models and tax math verification',
      () {
        const item1 = OrderReceiptItem(
          name: 'Truffle & Bacon Wagyu Burger',
          quantity: 2,
          unitPrice: 16.50,
          modifiers: ['Extra Smoked Gouda', 'Well Done'],
        );
        const item2 = OrderReceiptItem(
          name: 'Parmesan Herb Truffle Fries',
          quantity: 1,
          unitPrice: 7.00,
        );

        expect(item1.totalPrice, equals(33.00));
        expect(item2.totalPrice, equals(7.00));

        final receipt = OrderReceipt(
          orderId: '#DF-TEST',
          restaurantName: 'Test Diner',
          storeAddress: '123 Market St',
          vatNumber: 'VAT-12345678',
          orderDate: DateTime(2026, 9, 30, 12, 0),
          deliveryAddress: '456 Elm St',
          courierName: 'Sam Rider',
          paymentMethod: 'Apple Pay (•••• 4242)',
          items: [item1, item2],
          subtotal: 40.00,
          deliveryFee: 2.99,
          serviceFee: 1.50,
          tip: 4.01,
          discount: 5.00,
        );

        // 5% standard VAT calculation
        expect(receipt.totalTax, equals(40.00 * 0.05));
        expect(receipt.totalTax, equals(2.00));

        // Grand total = subtotal + deliveryFee + serviceFee + tip + extraCourierTip - discount
        // 40.00 + 2.99 + 1.50 + 4.01 + 0 - 5.00 = 43.50
        expect(receipt.grandTotal, equals(43.50));

        // Add extra tip
        receipt.extraCourierTip = 3.00;
        expect(receipt.grandTotal, equals(46.50));
      },
    );

    test('ReceiptController manages default receipts and extra tipping', () {
      final controller = ReceiptController.instance;

      // Verify default receipts exist
      expect(controller.receipts.containsKey('#DF-8924'), isTrue);
      expect(controller.receipts.containsKey('#DF-7812'), isTrue);
      expect(controller.receipts.containsKey('#DF-6651'), isTrue);

      final receipt = controller.getReceipt('#DF-8924');
      expect(receipt.restaurantName, equals('Artisan Burger Co.'));
      expect(receipt.vatNumber, equals('VAT-94819402'));
      expect(receipt.items.length, equals(2));

      // Test fallback for unknown receipt ID
      final unknownReceipt = controller.getReceipt('#DF-9999');
      expect(unknownReceipt.orderId, equals('#DF-9999'));

      // Test adding extra tip and compliments
      final initialExtraTip = receipt.extraCourierTip;
      controller.addExtraTip('#DF-8924', 5.00, [
        '⚡ Super Fast Delivery',
        '🌟 Friendly & Polite',
      ]);

      final updatedReceipt = controller.getReceipt('#DF-8924');
      expect(updatedReceipt.extraCourierTip, equals(initialExtraTip + 5.00));
      expect(
        updatedReceipt.courierCompliments.contains('⚡ Super Fast Delivery'),
        isTrue,
      );
      expect(
        updatedReceipt.courierCompliments.contains('🌟 Friendly & Polite'),
        isTrue,
      );
    });

    testWidgets(
      'OrderReceiptScreen renders merchant header, VAT, items, and actions',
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

        // Verify Header & VAT Info
        expect(find.text('Receipt #DF-8924'), findsOneWidget);
        expect(find.text('Artisan Burger Co.'), findsOneWidget);
        expect(find.textContaining('VAT Reg: VAT-94819402'), findsOneWidget);
        expect(find.text('PAID IN FULL'), findsOneWidget);

        // Verify Order Meta
        expect(find.text('Order Reference'), findsOneWidget);
        expect(find.text('#DF-8924'), findsWidgets);
        expect(find.text('Payment Card'), findsOneWidget);
        expect(find.text('Apple Pay (•••• 4242)'), findsOneWidget);
        expect(find.text('Alex Vance 🛵'), findsOneWidget);

        // Verify Itemized List
        expect(find.text('ITEMIZED ORDER DETAILS'), findsOneWidget);
        expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);
        expect(find.text('Parmesan Herb Truffle Fries'), findsOneWidget);

        // Verify Financial Totals
        expect(find.text('Items Subtotal'), findsOneWidget);
        expect(find.text('Estimated Taxes (5% VAT)'), findsOneWidget);
        expect(find.text('Grand Total Paid'), findsOneWidget);

        // Verify Barcode footer
        expect(find.textContaining('TAX-VERIFIED'), findsOneWidget);

        // Test Email and PDF button interactions
        expect(find.text('Email Invoice'), findsOneWidget);
        await tester.tap(find.text('Email Invoice'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('sent to customer@example.com'),
          findsOneWidget,
        );

        // Clear current snackbar before triggering PDF snackbar
        ScaffoldMessenger.of(
          tester.element(find.byType(OrderReceiptScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.picture_as_pdf_outlined));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Downloading Tax Invoice PDF'),
          findsOneWidget,
        );

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'OrderReceiptScreen triggers CourierTipSheet and applies post-delivery tip',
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
            home: const OrderReceiptScreen(orderId: '#DF-7812'),
          ),
        );
        await tester.pumpAndSettle();

        // Check Courier Appreciation Card
        expect(find.text('Courier: Marcus Miller'), findsOneWidget);
        expect(find.text('Add Tip'), findsOneWidget);

        // Open Tip Sheet
        await tester.tap(find.text('Add Tip'));
        await tester.pumpAndSettle();

        // Verify CourierTipSheet elements
        expect(find.byType(CourierTipSheet), findsOneWidget);
        expect(find.text('Tip & Compliment Marcus Miller'), findsOneWidget);
        expect(find.text(r'+$1'), findsOneWidget);
        expect(find.text(r'+$2'), findsOneWidget);
        expect(find.text(r'+$3'), findsOneWidget);
        expect(find.text(r'+$5'), findsOneWidget);

        // Select +$2 tip
        await tester.tap(find.text(r'+$2'));
        await tester.pumpAndSettle();

        // Submit tip
        final submitFinder = find.textContaining(r'Send +$2.00 Tip');
        expect(submitFinder, findsOneWidget);
        await tester.tap(submitFinder);
        await tester.pumpAndSettle();

        // Verify sheet closed and tip registered on receipt screen
        expect(find.byType(CourierTipSheet), findsNothing);
        expect(
          find.textContaining('Post-Delivery Extra Tip ❤️'),
          findsOneWidget,
        );
        expect(find.text(r'+$2.00'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'OrderHistoryScreen receipt icon button navigates to OrderReceiptScreen',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderHistoryScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Find receipt icon button
        final receiptButton = find.byTooltip('View Receipt').first;
        expect(receiptButton, findsOneWidget);

        // Tap to navigate
        await tester.tap(receiptButton);
        await tester.pumpAndSettle();

        // Verify we arrived at OrderReceiptScreen
        expect(find.byType(OrderReceiptScreen), findsOneWidget);
        expect(find.text('PAID IN FULL'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );
  });
}
