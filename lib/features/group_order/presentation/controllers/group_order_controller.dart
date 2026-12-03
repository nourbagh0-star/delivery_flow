import 'dart:math';
import 'package:flutter/material.dart';
import 'package:delivery_flow/features/group_order/data/models/group_order_session.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class GroupOrderController extends ChangeNotifier {
  static final GroupOrderController _instance =
      GroupOrderController._internal();
  factory GroupOrderController() => _instance;
  static GroupOrderController get instance => _instance;

  GroupOrderController._internal();

  GroupOrderSession? _session;

  GroupOrderSession? get session => _session;
  bool get isGroupOrderActive => _session != null;

  void startGroupOrder({
    required String restaurantName,
    String hostName = 'You (Host)',
  }) {
    final randomCode = 'DF-${(1000 + Random().nextInt(9000))}';

    _session = GroupOrderSession(
      groupCode: randomCode,
      restaurantName: restaurantName,
      hostName: hostName,
      members: [
        GroupMember(
          id: 'member_host',
          name: hostName,
          isHost: true,
          isReady: true,
          avatarColor: const Color(0xFFFF6D00),
          items: [
            const GroupMemberItem(
              id: 'host_item_1',
              name: 'Truffle & Bacon Wagyu Burger',
              price: 16.50,
              quantity: 1,
              customization: 'Extra Smoked Gouda',
            ),
          ],
        ),
        GroupMember(
          id: 'member_sarah',
          name: 'Sarah Chen',
          isHost: false,
          isReady: false,
          avatarColor: const Color(0xFF8E24AA),
          items: [
            const GroupMemberItem(
              id: 'sarah_item_1',
              name: 'Parmesan Herb Truffle Fries',
              price: 7.00,
              quantity: 1,
            ),
          ],
        ),
      ],
    );

    NotificationController.instance.pushNotification(
      title: 'Group Order Started! 👥',
      message: 'Invite link created: $randomCode for $restaurantName.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    notifyListeners();
  }

  void cancelGroupOrder() {
    _session = null;
    notifyListeners();
  }

  /// Restores the initial state (no active session). Used by tests.
  void reset() => cancelGroupOrder();

  void setPaymentPolicy(PaymentPolicy policy) {
    if (_session == null) return;
    _session!.paymentPolicy = policy;
    notifyListeners();
  }

  void setSpendingLimit(double? limit) {
    if (_session == null) return;
    _session!.spendingLimitPerPerson = limit;
    notifyListeners();
  }

  void toggleMemberReady(String memberId) {
    if (_session == null) return;
    final index = _session!.members.indexWhere((m) => m.id == memberId);
    if (index != -1) {
      _session!.members[index].isReady = !_session!.members[index].isReady;
      notifyListeners();
    }
  }

  void lockGroupCart() {
    if (_session == null) return;
    _session!.isLocked = true;
    notifyListeners();
  }

  void unlockGroupCart() {
    if (_session == null) return;
    _session!.isLocked = false;
    notifyListeners();
  }

  void addMemberItem(String memberId, GroupMemberItem item) {
    if (_session == null) return;
    final index = _session!.members.indexWhere((m) => m.id == memberId);
    if (index != -1) {
      _session!.members[index].items.add(item);
      notifyListeners();
    }
  }

  void removeMemberItem(String memberId, String itemId) {
    if (_session == null) return;
    final mIndex = _session!.members.indexWhere((m) => m.id == memberId);
    if (mIndex != -1) {
      _session!.members[mIndex].items.removeWhere((i) => i.id == itemId);
      notifyListeners();
    }
  }

  // Live simulation helpers
  void simulateGuestJoin(String name) {
    if (_session == null) return;

    final colors = [
      const Color(0xFF00897B),
      const Color(0xFF1E88E5),
      const Color(0xFFD81B60),
      const Color(0xFFFB8C00),
    ];
    final color = colors[Random().nextInt(colors.length)];

    final newMember = GroupMember(
      id: 'member_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      isHost: false,
      isReady: false,
      avatarColor: color,
      items: [],
    );

    _session!.members.add(newMember);

    NotificationController.instance.pushNotification(
      title: '$name joined your group order! 🤝',
      message: '$name is currently browsing the menu and adding items.',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    notifyListeners();
  }

  void simulateGuestAddingDish() {
    if (_session == null) return;

    // Pick a guest who is not the host
    final guests = _session!.members.where((m) => !m.isHost).toList();
    if (guests.isEmpty) {
      simulateGuestJoin('David Kim');
      return;
    }

    final randomGuest = guests[Random().nextInt(guests.length)];
    final sampleDishes = [
      const GroupMemberItem(
        id: 'dish_dragon_roll',
        name: 'Dragon Roll Combo',
        price: 19.50,
        customization: 'Spicy Mayo Dip',
      ),
      const GroupMemberItem(
        id: 'dish_green_bowl',
        name: 'Avocado Goddess Bowl',
        price: 13.00,
        customization: 'Extra Tahini',
      ),
      const GroupMemberItem(
        id: 'dish_churros',
        name: 'Caramel Churros',
        price: 6.50,
      ),
    ];

    final dish = sampleDishes[Random().nextInt(sampleDishes.length)];
    randomGuest.items.add(dish);
    randomGuest.isReady = true;

    NotificationController.instance.pushNotification(
      title: '${randomGuest.name} added ${dish.name}! 🍲',
      message:
          'Your group basket now has ${_session!.totalItemsCount} items (\$${_session!.groupSubtotal.toStringAsFixed(2)}).',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    notifyListeners();
  }
}
