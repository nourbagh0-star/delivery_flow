class OrderReceiptItem {
  final String name;
  final int quantity;
  final double unitPrice;
  final List<String> modifiers;

  const OrderReceiptItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.modifiers = const [],
  });

  double get totalPrice => unitPrice * quantity;
}

class OrderReceipt {
  final String orderId;
  final String restaurantName;
  final String storeAddress;
  final String vatNumber;
  final DateTime orderDate;
  final String deliveryAddress;
  final String courierName;
  final String paymentMethod;
  final List<OrderReceiptItem> items;
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double tip;
  final double discount;
  double extraCourierTip;
  List<String> courierCompliments;

  OrderReceipt({
    required this.orderId,
    required this.restaurantName,
    required this.storeAddress,
    required this.vatNumber,
    required this.orderDate,
    required this.deliveryAddress,
    required this.courierName,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.tip,
    this.discount = 0.0,
    this.extraCourierTip = 0.0,
    this.courierCompliments = const [],
  });

  double get totalTax => subtotal * 0.05; // 5% standard VAT

  double get grandTotal =>
      subtotal + deliveryFee + serviceFee + tip + extraCourierTip - discount;
}
