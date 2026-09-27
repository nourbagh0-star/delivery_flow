import 'package:flutter/material.dart';

enum OrderStepStatus {
  placed,
  confirmed,
  preparing,
  onTheWay,
  delivered,
}

extension OrderStepStatusX on OrderStepStatus {
  String get title {
    switch (this) {
      case OrderStepStatus.placed:
        return 'Order Placed';
      case OrderStepStatus.confirmed:
        return 'Order Confirmed';
      case OrderStepStatus.preparing:
        return 'Preparing your food';
      case OrderStepStatus.onTheWay:
        return 'Courier is on the way';
      case OrderStepStatus.delivered:
        return 'Delivered';
    }
  }

  String get subtitle {
    switch (this) {
      case OrderStepStatus.placed:
        return 'We have received your order';
      case OrderStepStatus.confirmed:
        return 'Restaurant accepted the order';
      case OrderStepStatus.preparing:
        return 'The chef is cooking your dishes';
      case OrderStepStatus.onTheWay:
        return 'Driver picked up your meal';
      case OrderStepStatus.delivered:
        return 'Enjoy your meal!';
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStepStatus.placed:
        return Icons.receipt_long_rounded;
      case OrderStepStatus.confirmed:
        return Icons.check_circle_outline_rounded;
      case OrderStepStatus.preparing:
        return Icons.outdoor_grill_rounded;
      case OrderStepStatus.onTheWay:
        return Icons.delivery_dining_rounded;
      case OrderStepStatus.delivered:
        return Icons.home_rounded;
    }
  }
}
