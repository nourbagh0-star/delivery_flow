import 'dart:math';
import 'package:flutter/material.dart';
import 'package:delivery_flow/features/refund/data/models/order_incident.dart';
import 'package:delivery_flow/features/refund/data/models/wallet_transaction.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class RefundController extends ChangeNotifier {
  static final RefundController _instance = RefundController._internal();
  factory RefundController() => _instance;
  static RefundController get instance => _instance;

  RefundController._internal() {
    _initDefaults();
  }

  double _walletBalance = 15.00;
  final List<WalletTransaction> _transactions = [];
  final List<OrderIncident> _incidents = [];

  double get walletBalance => _walletBalance;
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);
  List<OrderIncident> get incidents => List.unmodifiable(_incidents);

  void _initDefaults() {
    _walletBalance = 15.00;
    _transactions.clear();
    _transactions.addAll([
      WalletTransaction(
        id: 'TXN-1001',
        title: 'VIP Welcome Credit',
        subtitle: 'New season promotion reward',
        amount: 15.00,
        type: TransactionType.credit,
        date: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ]);
  }

  void resetForTesting() {
    _walletBalance = 15.00;
    _transactions.clear();
    _incidents.clear();
    _initDefaults();
    notifyListeners();
  }

  OrderIncident? getIncidentForOrder(String orderId) {
    try {
      return _incidents.firstWhere((inc) => inc.orderId == orderId);
    } catch (_) {
      return null;
    }
  }

  OrderIncident submitIncident({
    required String orderId,
    required String restaurantName,
    required IncidentType type,
    required List<IncidentAffectedItem> affectedItems,
    required String notes,
    required bool hasPhotoAttached,
    String? photoName,
    required ResolutionOption resolution,
  }) {
    final rawItemSubtotal = affectedItems.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    // 10% apology bonus if customer accepts instant wallet credits
    final bonusCredit = resolution == ResolutionOption.walletCredit
        ? double.parse((rawItemSubtotal * 0.10).toStringAsFixed(2))
        : 0.0;

    final totalCompensation = double.parse(
      (rawItemSubtotal + bonusCredit).toStringAsFixed(2),
    );

    final randomId = 1000 + Random().nextInt(9000);
    final caseId = 'CASE-$randomId';

    final incident = OrderIncident(
      id: caseId,
      orderId: orderId,
      restaurantName: restaurantName,
      type: type,
      affectedItems: affectedItems,
      notes: notes,
      hasPhotoAttached: hasPhotoAttached,
      photoName: photoName,
      resolution: resolution,
      itemsRefundAmount: rawItemSubtotal,
      bonusCreditAmount: bonusCredit,
      totalCompensationAmount: totalCompensation,
      createdAt: DateTime.now(),
      status: resolution == ResolutionOption.priorityRedelivery
          ? IncidentStatus.redeliveryDispatched
          : IncidentStatus.resolved,
    );

    _incidents.insert(0, incident);

    if (resolution == ResolutionOption.walletCredit) {
      _walletBalance = double.parse(
        (_walletBalance + totalCompensation).toStringAsFixed(2),
      );
      _transactions.insert(
        0,
        WalletTransaction(
          id: 'TXN-$randomId',
          title: 'Refund Credit ($caseId)',
          subtitle: '$restaurantName • +10% Apology Bonus',
          amount: totalCompensation,
          type: TransactionType.credit,
          date: DateTime.now(),
          relatedCaseId: caseId,
        ),
      );

      NotificationController.instance.pushNotification(
        title: 'Instant Refund Credited! 💳',
        message:
            'Deposited \$${totalCompensation.toStringAsFixed(2)} to your DeliveryFlow Wallet for $restaurantName. Ready to spend!',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );
    } else if (resolution == ResolutionOption.originalPayment) {
      NotificationController.instance.pushNotification(
        title: 'Card Refund Initiated 🏦',
        message:
            'Refund of \$${rawItemSubtotal.toStringAsFixed(2)} submitted to your payment issuer ($caseId). Settles in 3-5 days.',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );
    } else if (resolution == ResolutionOption.priorityRedelivery) {
      NotificationController.instance.pushNotification(
        title: 'Express Redelivery Dispatched 🛵',
        message:
            '$restaurantName kitchen is prioritizing your remake ($caseId). Courier will arrive in ~20 mins.',
        category: NotificationCategory.order,
        showHeadsUp: true,
      );
    }

    notifyListeners();
    return incident;
  }

  bool spendWalletBalance(double amount, {required String description}) {
    if (amount <= 0 || amount > _walletBalance) return false;
    _walletBalance = double.parse((_walletBalance - amount).toStringAsFixed(2));
    final randomId = 2000 + Random().nextInt(8000);
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'TXN-$randomId',
        title: 'Wallet Payment',
        subtitle: description,
        amount: amount,
        type: TransactionType.debit,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }
}
