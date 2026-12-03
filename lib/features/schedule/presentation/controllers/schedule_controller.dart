import 'package:flutter/material.dart';
import 'package:delivery_flow/features/schedule/data/models/scheduled_order.dart';
import 'package:delivery_flow/features/schedule/data/models/meal_subscription.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class ScheduleController extends ChangeNotifier {
  static ScheduleController _instance = ScheduleController._internal();
  static ScheduleController get instance => _instance;

  @visibleForTesting
  static void setInstanceForTesting(ScheduleController testInstance) {
    _instance = testInstance;
  }

  ScheduleController._internal() {
    _initDefaults();
  }

  late List<ScheduledOrder> _orders;
  late List<MealSubscriptionPlan> _subscriptions;

  List<ScheduledOrder> get scheduledOrders => List.unmodifiable(_orders);
  List<MealSubscriptionPlan> get subscriptions =>
      List.unmodifiable(_subscriptions);

  List<ScheduledOrder> get upcomingOrders => _orders
      .where(
        (o) =>
            o.status == ScheduledOrderStatus.scheduled ||
            o.status == ScheduledOrderStatus.active,
      )
      .toList();

  List<ScheduledOrder> get recurringOrders => _orders
      .where((o) => o.isRecurring && o.status != ScheduledOrderStatus.cancelled)
      .toList();

  void _initDefaults() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final friday = DateTime.now().add(
      Duration(days: (DateTime.friday - DateTime.now().weekday + 7) % 7),
    );

    _orders = [
      ScheduledOrder(
        id: 'sched-101',
        restaurantName: 'Artisan Burger Co.',
        restaurantAddress: '742 Evergreen Terrace',
        destinationAddress: '1042 Market St, Apt 4B',
        scheduledDate: tomorrow,
        timeSlot: '12:30 PM - 1:00 PM',
        itemNames: const [
          'Classic Truffle Burger',
          'Crispy Truffle Fries',
          'Coca-Cola Zero',
        ],
        totalPrice: 24.50,
        isRecurring: false,
        status: ScheduledOrderStatus.scheduled,
        reminderMinutesBefore: 60,
      ),
      ScheduledOrder(
        id: 'sched-102',
        restaurantName: 'Green Bowl Organics',
        restaurantAddress: '120 Market Street',
        destinationAddress: '1042 Market St, Apt 4B',
        scheduledDate: friday,
        timeSlot: '1:00 PM - 1:30 PM',
        itemNames: const [
          'Roasted Salmon Grain Bowl',
          'Fresh Pressed Green Juice',
        ],
        totalPrice: 19.80,
        isRecurring: true,
        recurringDays: const ['Mon', 'Wed', 'Fri'],
        recurringDiscountPercent: 15,
        status: ScheduledOrderStatus.active,
        reminderMinutesBefore: 30,
        notes: 'Leave at office reception desk',
      ),
    ];

    _subscriptions = [
      MealSubscriptionPlan(
        id: 'sub-office-lunch',
        title: 'Weekday Office Lunch Pass',
        restaurantName: 'Artisan Burger Co.',
        description:
            'Auto-scheduled curated hot lunches delivered to your office desk 3 days a week.',
        daysOfWeek: const ['Mon', 'Wed', 'Fri'],
        timeSlot: '12:00 PM - 12:30 PM',
        pricePerDelivery: 16.50,
        savingsPercent: 15,
        isActive: true,
        nextDeliveryDate: tomorrow,
        emoji: '🍱',
      ),
      MealSubscriptionPlan(
        id: 'sub-weekend-dinner',
        title: 'Weekend Family Feast Box',
        restaurantName: 'Napoli Woodfired Pizza',
        description:
            'Friday evening fresh pizza party delivered hot right as the weekend kicks off.',
        daysOfWeek: const ['Fri', 'Sat'],
        timeSlot: '7:30 PM - 8:00 PM',
        pricePerDelivery: 32.00,
        savingsPercent: 20,
        isActive: false,
        nextDeliveryDate: friday,
        emoji: '🍕',
      ),
    ];
  }

  ScheduledOrder scheduleOrder({
    required String restaurantName,
    required String restaurantAddress,
    required String destinationAddress,
    required DateTime scheduledDate,
    required String timeSlot,
    required List<String> itemNames,
    required double totalPrice,
    bool isRecurring = false,
    List<String> recurringDays = const [],
    int recurringDiscountPercent = 15,
    int reminderMinutesBefore = 60,
    String? notes,
  }) {
    final finalPrice = isRecurring
        ? totalPrice * (1.0 - (recurringDiscountPercent / 100.0))
        : totalPrice;

    final newOrder = ScheduledOrder(
      id: 'sched-${DateTime.now().millisecondsSinceEpoch}',
      restaurantName: restaurantName,
      restaurantAddress: restaurantAddress,
      destinationAddress: destinationAddress,
      scheduledDate: scheduledDate,
      timeSlot: timeSlot,
      itemNames: itemNames,
      totalPrice: finalPrice,
      isRecurring: isRecurring,
      recurringDays: recurringDays,
      recurringDiscountPercent: recurringDiscountPercent,
      status: ScheduledOrderStatus.scheduled,
      reminderMinutesBefore: reminderMinutesBefore,
      notes: notes,
    );

    _orders.insert(0, newOrder);

    // Push notification for schedule confirmation
    final scheduleType = isRecurring
        ? 'Recurring Weekly Plan'
        : 'Scheduled Delivery';
    NotificationController.instance.pushNotification(
      title: '$scheduleType Confirmed! 🗓️',
      message:
          '${newOrder.restaurantName} is scheduled for ${newOrder.fullScheduleSummary}.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    notifyListeners();
    return newOrder;
  }

  void rescheduleOrder(String id, DateTime newDate, String newSlot) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        scheduledDate: newDate,
        timeSlot: newSlot,
        status: ScheduledOrderStatus.scheduled,
      );

      NotificationController.instance.pushNotification(
        title: 'Delivery Rescheduled! ⏰',
        message:
            'Order ${_orders[index].restaurantName} moved to ${_orders[index].fullScheduleSummary}.',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );

      notifyListeners();
    }
  }

  void pauseOrder(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: ScheduledOrderStatus.paused,
      );
      notifyListeners();
    }
  }

  void resumeOrder(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: ScheduledOrderStatus.active,
      );
      notifyListeners();
    }
  }

  void skipNextDelivery(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: ScheduledOrderStatus.skipped,
      );

      NotificationController.instance.pushNotification(
        title: 'Delivery Skipped ⏭️',
        message:
            'Your next delivery for ${_orders[index].restaurantName} has been skipped without charge.',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );

      notifyListeners();
    }
  }

  void cancelOrder(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: ScheduledOrderStatus.cancelled,
      );
      notifyListeners();
    }
  }

  void toggleSubscription(String subId) {
    final index = _subscriptions.indexWhere((s) => s.id == subId);
    if (index != -1) {
      final current = _subscriptions[index];
      _subscriptions[index] = current.copyWith(isActive: !current.isActive);

      final stateText = !current.isActive ? 'resumed' : 'paused';
      NotificationController.instance.pushNotification(
        title: 'Meal Subscription ${stateText.toUpperCase()} 🍱',
        message: '${current.title} is now $stateText.',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );

      notifyListeners();
    }
  }

  void reset() {
    _initDefaults();
    notifyListeners();
  }
}
