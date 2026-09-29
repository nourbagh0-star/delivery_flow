import 'package:flutter/material.dart';

enum PaymentPolicy {
  hostPaysAll,
  splitEvenly,
  payForSelf,
}

extension PaymentPolicyExtension on PaymentPolicy {
  String get label {
    switch (this) {
      case PaymentPolicy.hostPaysAll:
        return 'Host Pays All 👑';
      case PaymentPolicy.splitEvenly:
        return 'Split Evenly ➗';
      case PaymentPolicy.payForSelf:
        return 'Pay for Yourself 💳';
    }
  }

  String get description {
    switch (this) {
      case PaymentPolicy.hostPaysAll:
        return 'You cover the full order total for everyone.';
      case PaymentPolicy.splitEvenly:
        return 'The total is divided equally among all members.';
      case PaymentPolicy.payForSelf:
        return 'Each person pays only for the items they add.';
    }
  }
}

class GroupMemberItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String? customization;

  const GroupMemberItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.customization,
  });

  double get totalPrice => price * quantity;

  GroupMemberItem copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? customization,
  }) {
    return GroupMemberItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      customization: customization ?? this.customization,
    );
  }
}

class GroupMember {
  final String id;
  final String name;
  final bool isHost;
  bool isReady;
  final Color avatarColor;
  final List<GroupMemberItem> items;

  GroupMember({
    required this.id,
    required this.name,
    this.isHost = false,
    this.isReady = false,
    required this.avatarColor,
    required this.items,
  });

  double get memberTotal =>
      items.fold(0.0, (sum, item) => sum + item.totalPrice);

  int get totalItemCount =>
      items.fold(0, (sum, item) => sum + item.quantity);
}

class GroupOrderSession {
  final String groupCode;
  final String restaurantName;
  final String hostName;
  PaymentPolicy paymentPolicy;
  double? spendingLimitPerPerson;
  bool isLocked;
  final List<GroupMember> members;

  GroupOrderSession({
    required this.groupCode,
    required this.restaurantName,
    required this.hostName,
    this.paymentPolicy = PaymentPolicy.hostPaysAll,
    this.spendingLimitPerPerson,
    this.isLocked = false,
    required this.members,
  });

  double get groupSubtotal =>
      members.fold(0.0, (sum, m) => sum + m.memberTotal);

  int get totalItemsCount =>
      members.fold(0, (sum, m) => sum + m.totalItemCount);

  double get splitPerPerson =>
      members.isEmpty ? 0.0 : groupSubtotal / members.length;

  bool get areAllMembersReady =>
      members.every((m) => m.isReady);
}
