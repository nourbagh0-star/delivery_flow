import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/order_tracking_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_flow/features/eco_dispatch/data/models/eco_delivery_tier.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/delivery_speed_tier_selector.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/eco_courier_badge.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/sustainability_impact_sheet.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    EcoDispatchController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  tearDown(() {
    EcoDispatchController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  group(
    'Week 19: Eco-Saver Batching & Direct Rush Priority ("Carbon Neutral Dispatch Hub")',
    () {
      test(
        'EcoDispatchController manages speed tiers, pricing adjustments, and vehicle state',
        () {
          final controller = EcoDispatchController.instance;

          expect(controller.selectedTier, equals(DeliverySpeedTier.standard));
          expect(controller.currentTierAdjustment, equals(0.00));
          expect(controller.isEcoSaver, isFalse);
          expect(controller.isRush, isFalse);
          expect(controller.courierVehicle, equals(CourierVehicleType.eBike));
          expect(controller.batchNeighborCount, equals(2));

          // 1. Select Rush Priority
          controller.selectTier(DeliverySpeedTier.rush);
          expect(controller.selectedTier, equals(DeliverySpeedTier.rush));
          expect(controller.currentTierAdjustment, equals(2.49));
          expect(controller.isRush, isTrue);
          expect(controller.isEcoSaver, isFalse);
          expect(controller.co2SavedOnCurrentOrder, equals(0.0));

          // 2. Select Eco-Saver
          controller.selectTier(DeliverySpeedTier.ecoSaver);
          expect(controller.selectedTier, equals(DeliverySpeedTier.ecoSaver));
          expect(controller.currentTierAdjustment, equals(-1.50));
          expect(controller.isEcoSaver, isTrue);
          expect(controller.isRush, isFalse);
          expect(controller.co2SavedOnCurrentOrder, equals(380.0));

          // 3. Change courier vehicle
          controller.setCourierVehicle(CourierVehicleType.electricVehicle);
          expect(
            controller.courierVehicle,
            equals(CourierVehicleType.electricVehicle),
          );
          expect(controller.courierVehicle.isZeroEmission, isTrue);

          controller.setCourierVehicle(CourierVehicleType.hybrid);
          expect(controller.courierVehicle.isZeroEmission, isFalse);

          // 4. Reset
          controller.reset();
          expect(controller.selectedTier, equals(DeliverySpeedTier.standard));
          expect(controller.courierVehicle, equals(CourierVehicleType.eBike));
        },
      );

      test(
        'EcoDispatchController records order completion and increments carbon savings profile',
        () {
          final controller = EcoDispatchController.instance;
          final initialOrders = controller.ecoProfile.totalOrdersCount;
          final initialEcoOrders = controller.ecoProfile.ecoOrdersCount;
          final initialCo2 = controller.ecoProfile.totalCo2SavedGrams;

          // Complete an Eco-Saver delivery
          controller.recordCompletedOrder(DeliverySpeedTier.ecoSaver);
          expect(
            controller.ecoProfile.totalOrdersCount,
            equals(initialOrders + 1),
          );
          expect(
            controller.ecoProfile.ecoOrdersCount,
            equals(initialEcoOrders + 1),
          );
          expect(
            controller.ecoProfile.totalCo2SavedGrams,
            equals(initialCo2 + 380.0),
          );

          // Complete a Standard delivery
          controller.recordCompletedOrder(DeliverySpeedTier.standard);
          expect(
            controller.ecoProfile.totalOrdersCount,
            equals(initialOrders + 2),
          );
          expect(
            controller.ecoProfile.ecoOrdersCount,
            equals(initialEcoOrders + 1),
          );
          expect(
            controller.ecoProfile.totalCo2SavedGrams,
            equals(initialCo2 + 380.0 + 120.0),
          );
        },
      );

      test(
        'UserEcoProfile calculates badge ranks and tree milestones accurately',
        () {
          const seedProfile = UserEcoProfile(totalCo2SavedGrams: 500.0);
          expect(seedProfile.badgeRank, contains('Seedling'));

          const sproutProfile = UserEcoProfile(totalCo2SavedGrams: 2000.0);
          expect(sproutProfile.badgeRank, contains('Sprout'));

          const championProfile = UserEcoProfile(totalCo2SavedGrams: 5000.0);
          expect(championProfile.badgeRank, contains('Champion'));

          const guardianProfile = UserEcoProfile(totalCo2SavedGrams: 12000.0);
          expect(guardianProfile.badgeRank, contains('Guardian'));
        },
      );

      testWidgets(
        'DeliverySpeedTierSelector renders 3 tiers and switches selections with context banners',
        (tester) async {
          DeliverySpeedTier? updatedTier;

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: DeliverySpeedTierSelector(
                  onTierChanged: (t) => updatedTier = t,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Delivery Priority & Speed'), findsOneWidget);
          expect(find.text('Priority ⚡'), findsOneWidget);
          expect(find.text('Standard'), findsOneWidget);
          expect(find.text('Eco-Saver'), findsOneWidget);

          // Select Eco-Saver
          await tester.tap(find.text('Eco-Saver'));
          await tester.pumpAndSettle();

          expect(updatedTier, equals(DeliverySpeedTier.ecoSaver));
          expect(find.text('Eco Active'), findsOneWidget);
          expect(
            find.textContaining(
              'Neighbor Batching: Your order pairs with nearby deliveries',
            ),
            findsOneWidget,
          );

          // Select Priority ⚡
          await tester.tap(find.text('Priority ⚡'));
          await tester.pumpAndSettle();

          expect(updatedTier, equals(DeliverySpeedTier.rush));
          expect(
            find.textContaining(
              'Rush Priority: Dedicated courier routed straight',
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'EcoCourierBadge displays vehicle info and opens SustainabilityImpactSheet on tap',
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
              home: const Scaffold(body: EcoCourierBadge()),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Eco-Smart Dispatch'), findsOneWidget);
          expect(find.text('Zero Emission E-Bike 🚲'), findsOneWidget);

          // Tap badge to open sheet
          await tester.tap(find.byType(EcoCourierBadge));
          await tester.pumpAndSettle();

          expect(find.byType(SustainabilityImpactSheet), findsOneWidget);
          expect(find.text('Sustainability Impact'), findsOneWidget);
          expect(find.text('Total CO2 Emissions Prevented'), findsOneWidget);
          expect(find.text('Zero-Emission E-Bike Fleet'), findsOneWidget);

          // Tap Done to close
          await tester.tap(find.text('Done'));
          await tester.pumpAndSettle();

          expect(find.byType(SustainabilityImpactSheet), findsNothing);
        },
      );

      testWidgets(
        'CheckoutScreen mounts DeliverySpeedTierSelector and adjusts order total dynamically',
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
              home: const CheckoutScreen(),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(DeliverySpeedTierSelector), findsOneWidget);

          // Tap Eco-Saver
          await tester.tap(find.text('Eco-Saver'));
          await tester.pumpAndSettle();

          expect(
            EcoDispatchController.instance.selectedTier,
            equals(DeliverySpeedTier.ecoSaver),
          );
          expect(find.text('Eco-Saver Green Discount'), findsOneWidget);
          expect(find.text('-\$1.50'), findsWidgets);

          // Tap Priority ⚡
          await tester.tap(find.text('Priority ⚡'));
          await tester.pumpAndSettle();

          expect(
            EcoDispatchController.instance.selectedTier,
            equals(DeliverySpeedTier.rush),
          );
          expect(find.text('Direct Rush Priority'), findsOneWidget);
          expect(find.text('+\$2.49'), findsWidgets);
        },
      );

      testWidgets('OrderTrackingScreen mounts EcoCourierBadge', (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderTrackingScreen(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(EcoCourierBadge), findsOneWidget);
      });

      testWidgets(
        'OrderReceiptScreen displays Dispatch Priority and Eco-Saver Discount row',
        (tester) async {
          tester.view.physicalSize = const Size(800, 1600);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          // Set to Eco-Saver tier
          EcoDispatchController.instance.selectTier(DeliverySpeedTier.ecoSaver);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: const OrderReceiptScreen(orderId: '#DF-8924'),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Dispatch Priority'), findsOneWidget);
          expect(find.text('Eco-Saver 🌿'), findsOneWidget);
          expect(find.text('Eco Carbon Impact'), findsOneWidget);
          expect(find.text('380g CO2 Prevented 🌱'), findsOneWidget);
          expect(find.text('Eco-Saver Neighbor Discount 🌱'), findsOneWidget);
        },
      );

      testWidgets(
        'ProfileScreen renders Sustainability & Carbon Impact tile and opens modal sheet',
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
              home: const ProfileScreen(),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Sustainability & Carbon Impact'), findsOneWidget);

          // Tap setting tile
          await tester.tap(find.text('Sustainability & Carbon Impact'));
          await tester.pumpAndSettle();

          expect(find.byType(SustainabilityImpactSheet), findsOneWidget);
          expect(find.text('Sustainability Impact'), findsOneWidget);
        },
      );
    },
  );
}
