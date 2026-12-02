import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';

enum NotificationCategory {
  order,
  promo,
  loyalty,
  system,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationCategory category;
  bool isRead;
  final String? promoCode;
  final String? actionText;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.category,
    this.isRead = false,
    this.promoCode,
    this.actionText,
  });

  IconData get icon {
    switch (category) {
      case NotificationCategory.order:
        return Icons.delivery_dining_rounded;
      case NotificationCategory.promo:
        return Icons.local_offer_rounded;
      case NotificationCategory.loyalty:
        return Icons.workspace_premium_rounded;
      case NotificationCategory.system:
        return Icons.info_outline_rounded;
    }
  }

  Color get categoryColor {
    switch (category) {
      case NotificationCategory.order:
        return AppColors.primary;
      case NotificationCategory.promo:
        return const Color(0xFFE91E63);
      case NotificationCategory.loyalty:
        return const Color(0xFFFFB300);
      case NotificationCategory.system:
        return const Color(0xFF1E88E5);
    }
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
