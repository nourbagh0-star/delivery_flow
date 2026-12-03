import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';

enum ScheduledOrderStatus {
  scheduled,
  active,
  paused,
  skipped,
  completed,
  cancelled,
}

extension ScheduledOrderStatusX on ScheduledOrderStatus {
  String get label {
    switch (this) {
      case ScheduledOrderStatus.scheduled:
        return 'Scheduled';
      case ScheduledOrderStatus.active:
        return 'Active';
      case ScheduledOrderStatus.paused:
        return 'Paused';
      case ScheduledOrderStatus.skipped:
        return 'Skipped this week';
      case ScheduledOrderStatus.completed:
        return 'Delivered';
      case ScheduledOrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case ScheduledOrderStatus.scheduled:
        return AppColors.primary;
      case ScheduledOrderStatus.active:
        return AppColors.statusSuccess;
      case ScheduledOrderStatus.paused:
        return const Color(0xFFFFA000);
      case ScheduledOrderStatus.skipped:
        return const Color(0xFF7B1FA2);
      case ScheduledOrderStatus.completed:
        return AppColors.textMuted;
      case ScheduledOrderStatus.cancelled:
        return AppColors.statusError;
    }
  }

  IconData get icon {
    switch (this) {
      case ScheduledOrderStatus.scheduled:
        return Icons.calendar_today_rounded;
      case ScheduledOrderStatus.active:
        return Icons.check_circle_rounded;
      case ScheduledOrderStatus.paused:
        return Icons.pause_circle_rounded;
      case ScheduledOrderStatus.skipped:
        return Icons.skip_next_rounded;
      case ScheduledOrderStatus.completed:
        return Icons.task_alt_rounded;
      case ScheduledOrderStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }
}

class ScheduledOrder {
  final String id;
  final String restaurantName;
  final String restaurantAddress;
  final String destinationAddress;
  final DateTime scheduledDate;
  final String timeSlot;
  final List<String> itemNames;
  final double totalPrice;
  final bool isRecurring;
  final List<String> recurringDays;
  final int recurringDiscountPercent;
  final ScheduledOrderStatus status;
  final int reminderMinutesBefore;
  final String? notes;

  const ScheduledOrder({
    required this.id,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.destinationAddress,
    required this.scheduledDate,
    required this.timeSlot,
    required this.itemNames,
    required this.totalPrice,
    this.isRecurring = false,
    this.recurringDays = const [],
    this.recurringDiscountPercent = 15,
    this.status = ScheduledOrderStatus.scheduled,
    this.reminderMinutesBefore = 60,
    this.notes,
  });

  ScheduledOrder copyWith({
    String? id,
    String? restaurantName,
    String? restaurantAddress,
    String? destinationAddress,
    DateTime? scheduledDate,
    String? timeSlot,
    List<String>? itemNames,
    double? totalPrice,
    bool? isRecurring,
    List<String>? recurringDays,
    int? recurringDiscountPercent,
    ScheduledOrderStatus? status,
    int? reminderMinutesBefore,
    String? notes,
  }) {
    return ScheduledOrder(
      id: id ?? this.id,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      timeSlot: timeSlot ?? this.timeSlot,
      itemNames: itemNames ?? this.itemNames,
      totalPrice: totalPrice ?? this.totalPrice,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringDays: recurringDays ?? this.recurringDays,
      recurringDiscountPercent:
          recurringDiscountPercent ?? this.recurringDiscountPercent,
      status: status ?? this.status,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      notes: notes ?? this.notes,
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = scheduledDate
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[scheduledDate.month - 1]} ${scheduledDate.day}';
  }

  String get fullScheduleSummary {
    if (isRecurring && recurringDays.isNotEmpty) {
      return 'Every ${recurringDays.join(", ")} at $timeSlot';
    }
    return '$formattedDate • $timeSlot';
  }
}
