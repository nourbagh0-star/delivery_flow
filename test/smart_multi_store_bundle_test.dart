import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/bundle/presentation/widgets/dual_merchant_hub_sheet.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/order_tracking_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    BundleController.instance.reset();
    NotificationController.instance.clearAll();
  });

  tearDown(() {
    BundleController.instance.reset();
    NotificationController.instance.clearAll();
  });

  group('Week 14: Smart Multi-Store Add-On Engine ("DoubleDash")', () {
    test(
      'BundleController manages session lifecycle, multi-store items, and confirmation',
      () {
        final controller = BundleController.instance;

        // Start session
        controller.startBundleSession(
          primaryOrderId: '#DF-8924',
          primaryStoreName: 'Artisan Burger Co.',
          durationSeconds: 600,
        );

        expect(controller.isBundleAvailable, isTrue);
        expect(controller.isBundleAdded, isFalse);
        expect(controller.session, isNotNull);
        expect(controller.session!.primaryOrderId, equals('#DF-8924'));
        expect(
          controller.session!.primaryStoreName,
          equals('Artisan Burger Co.'),
        );

        // Check default store
        final defaultStore = controller.session!.secondaryStore;
        expect(defaultStore, isNotNull);
        expect(defaultStore!.id, equals('store-quickmart'));

        // Add items
        final coke = defaultStore.curatedItems.firstWhere(
          (i) => i.id == 'item-coke-zero',
        );
        final chips = defaultStore.curatedItems.firstWhere(
          (i) => i.id == 'item-chips-salt-vinegar',
        );

        controller.addItem(coke);
        controller.addItem(coke);
        controller.addItem(chips);

        expect(controller.getItemQuantity(coke.id), equals(2));
        expect(controller.getItemQuantity(chips.id), equals(1));
        expect(controller.session!.totalItemsCount, equals(3));
        // 2 * 2.25 + 1 * 3.50 = 4.50 + 3.50 = 8.00
        expect(controller.session!.subtotal, equals(8.00));
        expect(controller.session!.savedDeliveryFee, equals(3.49));

        // Remove an item
        controller.removeItem(coke);
        expect(controller.getItemQuantity(coke.id), equals(1));
        expect(controller.session!.subtotal, equals(5.75));

        // Test switching stores clears items to ensure single courier detour
        final bakery = controller.stores.firstWhere(
          (s) => s.id == 'store-bakery',
        );
        controller.selectStore(bakery);
        expect(controller.session!.secondaryStore!.id, equals('store-bakery'));
        expect(controller.session!.totalItemsCount, equals(0));

        // Add bakery item
        final croissant = bakery.curatedItems.firstWhere(
          (i) => i.id == 'item-croissant',
        );
        controller.addItem(croissant);
        expect(controller.session!.totalItemsCount, equals(1));
        expect(controller.session!.subtotal, equals(3.80));

        // Formatted remaining time check
        expect(controller.formattedRemainingTime, isNotEmpty);
        expect(controller.formattedRemainingTime.contains(':'), isTrue);

        // Confirm bundle
        final success = controller.confirmBundle();
        expect(success, isTrue);
        expect(controller.isBundleAdded, isTrue);
        expect(controller.session!.isLocked, isTrue);
        expect(controller.session!.isAddedToRoute, isTrue);

        // Notification check
        expect(
          NotificationController.instance.notifications.isNotEmpty,
          isTrue,
        );
        expect(
          NotificationController.instance.notifications.first.title,
          contains('Multi-Store Add-On Confirmed'),
        );

        // Cancel bundle
        controller.cancelBundle();
        expect(controller.isBundleAdded, isFalse);
        expect(controller.session!.totalItemsCount, equals(0));
      },
    );

    testWidgets(
      'DualMerchantHubSheet renders store tabs, adds items, and confirms bundle',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = BundleController.instance;
        controller.startBundleSession(
          primaryOrderId: '#DF-8924',
          primaryStoreName: 'Artisan Burger Co.',
          autoTick: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: DualMerchantHubSheet()),
          ),
        );
        await tester.pumpAndSettle();

        // Verify Header and Badges
        expect(find.text('DoubleDash™ Add-On'), findsOneWidget);
        expect(find.textContaining('Order closes in'), findsOneWidget);
        expect(find.text('Save \$3.49'), findsOneWidget);
        expect(find.text('Single Courier Detour Route'), findsOneWidget);

        // Verify Stores
        expect(find.text('Corner QuickMart'), findsWidgets);
        expect(find.text('Sugar & Crumb Bakery'), findsOneWidget);
        expect(find.text('Boba Bliss Tea Bar'), findsOneWidget);

        // Initially 0 items, tapping Add to Delivery does not confirm
        final addButtonFinder = find.text('Add to Delivery');
        expect(addButtonFinder, findsOneWidget);
        await tester.tap(addButtonFinder);
        await tester.pumpAndSettle();
        expect(controller.isBundleAdded, isFalse);

        // Add Coca-Cola Zero
        expect(find.text('Coca-Cola Zero (330ml Can)'), findsOneWidget);
        final addCokeButtons = find.text('Add');
        expect(addCokeButtons, findsWidgets);
        await tester.tap(addCokeButtons.first);
        await tester.pumpAndSettle();

        // Verify item quantity is 1 and subtotal is updated
        expect(controller.session!.totalItemsCount, equals(1));
        expect(find.text('1 Add-on items'), findsOneWidget);
        expect(find.text('FREE DELIVERY'), findsOneWidget);

        // Tap Add to Delivery
        await tester.tap(addButtonFinder);
        await tester.pumpAndSettle();

        expect(controller.isBundleAdded, isTrue);
        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'OrderTrackingScreen displays MultiStoreAddOnCard and updates on bundle confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = BundleController.instance;
        controller.startBundleSession(
          primaryOrderId: '#DF-8924',
          primaryStoreName: 'Artisan Burger Co.',
          autoTick: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderTrackingScreen(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Check Opportunity Banner is present
        expect(find.text('DoubleDash™ Multi-Store Add-On'), findsOneWidget);
        expect(
          find.text('Explore Nearby Stores • \$0 Delivery Fee'),
          findsOneWidget,
        );

        // Tap to open sheet
        await tester.tap(find.text('Explore Nearby Stores • \$0 Delivery Fee'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(DualMerchantHubSheet), findsOneWidget);

        // Add first item
        final addButtons = find.text('Add');
        await tester.tap(addButtons.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Confirm
        await tester.tap(find.text('Add to Delivery'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Sheet dismissed, tracking screen should now show Active Detour Card
        expect(find.text('Multi-Store Detour Active'), findsOneWidget);
        expect(find.text('Bundled • \$0 Fee'), findsOneWidget);
        expect(find.text('Edit Items'), findsOneWidget);
        expect(find.text('Remove Bundle'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'OrderReceiptScreen itemizes bundled add-on items with waived delivery fee',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Prepare active bundle for #DF-8924
        final controller = BundleController.instance;
        controller.startBundleSession(
          primaryOrderId: '#DF-8924',
          primaryStoreName: 'Artisan Burger Co.',
          autoTick: false,
        );
        final store = controller.stores.first;
        controller.addItem(store.curatedItems.first);
        controller.confirmBundle();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderReceiptScreen(orderId: '#DF-8924'),
          ),
        );
        await tester.pumpAndSettle();

        // Check receipt itemized bundled add-on
        expect(find.textContaining('BUNDLED ADD-ON'), findsOneWidget);
        expect(find.text('\$0.00 Delivery'), findsWidgets);
        expect(find.text('Add-On Delivery Fee'), findsOneWidget);
        expect(find.text('FREE (\$0.00)'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );
  });
}
