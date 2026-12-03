import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/schedule/data/models/scheduled_order.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';
import 'package:delivery_flow/features/schedule/presentation/screens/scheduled_deliveries_hub_screen.dart';
import 'package:delivery_flow/features/schedule/presentation/widgets/scheduled_order_card.dart';
import 'package:delivery_flow/features/schedule/presentation/widgets/recurring_plan_card.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    ScheduleController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
  });

  tearDown(() {
    ScheduleController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
  });

  group('Week 16: Scheduled Deliveries & Recurring Meal Subscription Hub', () {
    test(
      'ScheduleController manages scheduled orders, subscriptions, and actions',
      () {
        final controller = ScheduleController.instance;

        expect(controller.scheduledOrders.isNotEmpty, isTrue);
        expect(controller.subscriptions.isNotEmpty, isTrue);
        expect(controller.upcomingOrders.isNotEmpty, isTrue);
        expect(controller.recurringOrders.isNotEmpty, isTrue);

        final initialCount = controller.scheduledOrders.length;

        // 1. Schedule a new order
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        final newOrder = controller.scheduleOrder(
          restaurantName: 'Artisan Burger Co.',
          restaurantAddress: '742 Evergreen Terrace',
          destinationAddress: '1042 Market St, Apt 4B',
          scheduledDate: tomorrow,
          timeSlot: '6:30 PM - 7:00 PM',
          itemNames: ['Double Smash Cheeseburger', 'Coke Zero'],
          totalPrice: 20.00,
          isRecurring: true,
          recurringDays: ['Tue', 'Thu'],
          recurringDiscountPercent: 15,
        );

        expect(controller.scheduledOrders.length, equals(initialCount + 1));
        expect(newOrder.isRecurring, isTrue);
        // 15% discount on $20.00 = $17.00
        expect(newOrder.totalPrice, equals(17.00));
        expect(
          newOrder.fullScheduleSummary,
          contains('Every Tue, Thu at 6:30 PM - 7:00 PM'),
        );

        // 2. Reschedule order
        final nextWeek = DateTime.now().add(const Duration(days: 7));
        controller.rescheduleOrder(newOrder.id, nextWeek, '7:00 PM - 7:30 PM');
        final rescheduled = controller.scheduledOrders.firstWhere(
          (o) => o.id == newOrder.id,
        );
        expect(rescheduled.timeSlot, equals('7:00 PM - 7:30 PM'));

        // 3. Pause and Resume order
        controller.pauseOrder(newOrder.id);
        expect(
          controller.scheduledOrders
              .firstWhere((o) => o.id == newOrder.id)
              .status,
          equals(ScheduledOrderStatus.paused),
        );

        controller.resumeOrder(newOrder.id);
        expect(
          controller.scheduledOrders
              .firstWhere((o) => o.id == newOrder.id)
              .status,
          equals(ScheduledOrderStatus.active),
        );

        // 4. Skip next delivery
        controller.skipNextDelivery(newOrder.id);
        expect(
          controller.scheduledOrders
              .firstWhere((o) => o.id == newOrder.id)
              .status,
          equals(ScheduledOrderStatus.skipped),
        );

        // 5. Cancel order
        controller.cancelOrder(newOrder.id);
        expect(
          controller.scheduledOrders
              .firstWhere((o) => o.id == newOrder.id)
              .status,
          equals(ScheduledOrderStatus.cancelled),
        );

        // 6. Toggle meal subscription plan
        final sub = controller.subscriptions.first;
        final initialSubState = sub.isActive;
        controller.toggleSubscription(sub.id);
        expect(
          controller.subscriptions.firstWhere((s) => s.id == sub.id).isActive,
          equals(!initialSubState),
        );

        // 7. Verify notifications
        expect(
          NotificationController.instance.notifications.isNotEmpty,
          isTrue,
        );
        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'ScheduledDeliveriesHubScreen renders calendar, tabs, and reschedule dialog',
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
            home: const ScheduledDeliveriesHubScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Verify Header & Calendar Strip
        expect(find.text('Scheduled & Subscriptions'), findsOneWidget);
        expect(find.text('Delivery Calendar'), findsOneWidget);
        expect(find.textContaining('upcoming deliveries'), findsOneWidget);

        // Verify Filter Tabs
        expect(find.textContaining('Upcoming ('), findsOneWidget);
        expect(find.textContaining('Plans ('), findsOneWidget);
        expect(find.textContaining('All ('), findsOneWidget);

        // Verify ScheduledOrderCard is present
        expect(find.byType(ScheduledOrderCard), findsWidgets);
        expect(find.text('Artisan Burger Co.'), findsWidgets);
        expect(find.text('Reschedule'), findsWidgets);

        // Open Reschedule bottom sheet dialog
        await tester.tap(find.text('Reschedule').first);
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Reschedule Artisan Burger Co.'),
          findsOneWidget,
        );
        expect(find.text('Choose Date'), findsOneWidget);
        expect(find.text('Choose Time Slot'), findsOneWidget);
        expect(find.text('Confirm Reschedule'), findsOneWidget);

        // Tap Confirm Reschedule
        await tester.tap(find.text('Confirm Reschedule'));
        await tester.pumpAndSettle();

        // Switch to Recurring Plans tab
        await tester.tap(find.textContaining('Plans ('));
        await tester.pumpAndSettle();

        // Verify RecurringPlanCard is rendered
        expect(find.byType(RecurringPlanCard), findsWidgets);
        expect(find.text('Weekday Office Lunch Pass'), findsOneWidget);
        expect(find.text('Save 15%'), findsWidgets);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'CheckoutScreen enables Schedule Ahead and Repeat Weekly subscription',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Add item to cart
        final cart = CartController();
        cart.addItem(
          const CartItem(
            id: 'item-burger',
            name: 'Classic Truffle Burger',
            description: 'Aged beef patty with truffle mayo',
            basePrice: 16.50,
            imageUrl: 'assets/images/burger.png',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
        );
        await tester.pumpAndSettle();

        // Verify Delivery Timing options
        expect(find.text('Delivery Timing'), findsOneWidget);
        expect(find.text('Now (ASAP)'), findsOneWidget);
        expect(find.text('Schedule Ahead'), findsOneWidget);

        // Tap Schedule Ahead
        await tester.tap(find.text('Schedule Ahead'));
        await tester.pumpAndSettle();

        // Verify Schedule options
        expect(find.text('Select Delivery Date'), findsOneWidget);
        expect(find.text('Select Delivery Window'), findsOneWidget);
        expect(find.text('Repeat Weekly'), findsOneWidget);
        expect(find.text('Save 15% on recurring subscription'), findsOneWidget);

        // Toggle Repeat Weekly
        final switchFinder = find.byType(Switch).first;
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        // Recurring days chips should now appear
        expect(find.text('Recurring Delivery Days'), findsOneWidget);
        expect(find.text('Mon'), findsOneWidget);
        expect(find.text('Wed'), findsOneWidget);
        expect(find.text('Fri'), findsOneWidget);

        // Verify Scheduled Hub AppBar action button
        final hubButtonFinder = find.byTooltip('Scheduled Hub');
        expect(hubButtonFinder, findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );
  });
}
