enum IncidentType {
  missingItems,
  damagedPackaging,
  wrongItems,
  arrivedColdOrLate,
  qualityIssue,
}

extension IncidentTypeX on IncidentType {
  String get title {
    switch (this) {
      case IncidentType.missingItems:
        return 'Missing Item(s)';
      case IncidentType.damagedPackaging:
        return 'Damaged or Spilled';
      case IncidentType.wrongItems:
        return 'Incorrect Items';
      case IncidentType.arrivedColdOrLate:
        return 'Arrived Cold or Late';
      case IncidentType.qualityIssue:
        return 'Food Quality / Taste';
    }
  }

  String get description {
    switch (this) {
      case IncidentType.missingItems:
        return 'One or more items were left out of your bag';
      case IncidentType.damagedPackaging:
        return 'Packaging was crushed, leaking, or damaged';
      case IncidentType.wrongItems:
        return 'Received dishes different from what you ordered';
      case IncidentType.arrivedColdOrLate:
        return 'Food arrived significantly late and was cold';
      case IncidentType.qualityIssue:
        return 'Meal did not meet food safety or preparation standards';
    }
  }

  String get iconName {
    switch (this) {
      case IncidentType.missingItems:
        return 'search_off';
      case IncidentType.damagedPackaging:
        return 'broken_image';
      case IncidentType.wrongItems:
        return 'swap_horiz';
      case IncidentType.arrivedColdOrLate:
        return 'ac_unit';
      case IncidentType.qualityIssue:
        return 'thumb_down';
    }
  }
}

enum ResolutionOption {
  walletCredit,
  originalPayment,
  priorityRedelivery,
}

extension ResolutionOptionX on ResolutionOption {
  String get title {
    switch (this) {
      case ResolutionOption.walletCredit:
        return 'Instant Wallet Credit';
      case ResolutionOption.originalPayment:
        return 'Original Payment Method';
      case ResolutionOption.priorityRedelivery:
        return 'Priority Courier Redelivery';
    }
  }

  String get badge {
    switch (this) {
      case ResolutionOption.walletCredit:
        return '⚡ INSTANT • +10% BONUS';
      case ResolutionOption.originalPayment:
        return '3-5 BUSINESS DAYS';
      case ResolutionOption.priorityRedelivery:
        return 'EST. 20-25 MINS';
    }
  }

  String get description {
    switch (this) {
      case ResolutionOption.walletCredit:
        return 'Credited to your DeliveryFlow Wallet immediately with a 10% apology bonus.';
      case ResolutionOption.originalPayment:
        return 'Transferred back to your credit card or bank account within 3 to 5 business days.';
      case ResolutionOption.priorityRedelivery:
        return 'The restaurant will re-cook and dispatch a priority driver right away.';
    }
  }
}

enum IncidentStatus {
  resolved,
  underReview,
  redeliveryDispatched,
}

class IncidentAffectedItem {
  final String name;
  final int quantity;
  final double unitPrice;

  const IncidentAffectedItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;
}

class OrderIncident {
  final String id;
  final String orderId;
  final String restaurantName;
  final IncidentType type;
  final List<IncidentAffectedItem> affectedItems;
  final String notes;
  final bool hasPhotoAttached;
  final String? photoName;
  final ResolutionOption resolution;
  final double itemsRefundAmount;
  final double bonusCreditAmount;
  final double totalCompensationAmount;
  final DateTime createdAt;
  final IncidentStatus status;

  OrderIncident({
    required this.id,
    required this.orderId,
    required this.restaurantName,
    required this.type,
    required this.affectedItems,
    required this.notes,
    required this.hasPhotoAttached,
    this.photoName,
    required this.resolution,
    required this.itemsRefundAmount,
    required this.bonusCreditAmount,
    required this.totalCompensationAmount,
    required this.createdAt,
    required this.status,
  });
}
