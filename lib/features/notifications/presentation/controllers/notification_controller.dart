import 'dart:async';
import 'package:flutter/material.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class NotificationController extends ChangeNotifier {
  static final NotificationController _instance =
      NotificationController._internal();
  factory NotificationController() => _instance;
  static NotificationController get instance => _instance;

  NotificationController._internal() {
    _initDefaultNotifications();
  }

  final List<AppNotification> _notifications = [];
  AppNotification? _latestHeadsUp;
  Timer? _headsUpDismissTimer;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  AppNotification? get latestHeadsUp => _latestHeadsUp;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void _initDefaultNotifications() {
    _notifications.addAll([
      AppNotification(
        id: 'notif_1',
        title: 'Order En Route! 🛵',
        message:
            'Alex Vance is cruising towards your address with Artisan Burger Co.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 6)),
        category: NotificationCategory.order,
        isRead: false,
      ),
      AppNotification(
        id: 'notif_2',
        title: 'Flash Sale: 20% OFF 🍔',
        message:
            'Save 20% on any burger craving today. Use promo code TASTY20.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        category: NotificationCategory.promo,
        isRead: false,
        promoCode: 'TASTY20',
        actionText: 'Apply Promo',
      ),
      AppNotification(
        id: 'notif_3',
        title: 'VIP Gold Points Added 🌟',
        message:
            'You earned 120 loyalty points from your previous order at Trattoria Bella!',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        category: NotificationCategory.loyalty,
        isRead: true,
      ),
      AppNotification(
        id: 'notif_4',
        title: 'Eco Delivery Update 🌱',
        message:
            'Your cutlery opt-out saved 45g of single-use plastic this month. Thank you!',
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        category: NotificationCategory.system,
        isRead: true,
      ),
    ]);
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    bool changed = false;
    for (var n in _notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    if (_latestHeadsUp?.id == id) {
      _latestHeadsUp = null;
    }
    notifyListeners();
  }

  void clearAll() {
    _headsUpDismissTimer?.cancel();
    _headsUpDismissTimer = null;
    _notifications.clear();
    _latestHeadsUp = null;
    notifyListeners();
  }

  /// Restores the initial sample notifications (used by tests).
  void reset() {
    _headsUpDismissTimer?.cancel();
    _headsUpDismissTimer = null;
    _latestHeadsUp = null;
    _notifications.clear();
    _initDefaultNotifications();
    notifyListeners();
  }

  void pushNotification({
    required String title,
    required String message,
    required NotificationCategory category,
    String? promoCode,
    String? actionText,
    bool showHeadsUp = true,
  }) {
    final newNotif = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      timestamp: DateTime.now(),
      category: category,
      isRead: false,
      promoCode: promoCode,
      actionText: actionText,
    );

    _notifications.insert(0, newNotif);

    if (showHeadsUp) {
      _latestHeadsUp = newNotif;
      _headsUpDismissTimer?.cancel();
      _headsUpDismissTimer = Timer(const Duration(seconds: 4), () {
        dismissHeadsUp();
      });
    }

    notifyListeners();
  }

  void dismissHeadsUp() {
    _headsUpDismissTimer?.cancel();
    _headsUpDismissTimer = null;
    if (_latestHeadsUp != null) {
      _latestHeadsUp = null;
      notifyListeners();
    }
  }

  void notifyDriverApproaching({
    required String courierName,
    required int minutesAway,
  }) {
    pushNotification(
      title: '$courierName is $minutesAway mins away! 🛵',
      message:
          'Your courier is approaching your drop-off location. Please be ready at your door.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );
  }

  // Pre-configured simulators for interactive demos & live simulation
  void simulateCourierAlert() {
    pushNotification(
      title: 'Alex Vance is 2 mins away! 🛵',
      message:
          'Your courier is approaching 102 Sunset Boulevard. Please be ready to receive your order.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );
  }

  void simulatePromoAlert() {
    pushNotification(
      title: 'Weekend Special: 15% OFF Pizza! 🍕',
      message:
          'Get 15% discount on woodfired pizzas. Use code CHEESE15 at checkout.',
      category: NotificationCategory.promo,
      promoCode: 'CHEESE15',
      actionText: 'Apply Code',
      showHeadsUp: true,
    );
  }

  void simulateDeliveredAlert() {
    pushNotification(
      title: 'Order Delivered! 🎉',
      message:
          'Your food has been delivered by Alex Vance. Tap to leave a rating and review.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );
  }
}
