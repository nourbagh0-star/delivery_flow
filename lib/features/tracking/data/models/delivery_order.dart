import 'package:delivery_flow/features/tracking/data/models/order_status.dart';

class Courier {
  final String name;
  final String avatarUrl;
  final double rating;
  final int totalDeliveries;
  final String vehicle;
  final String licensePlate;
  final String phone;

  const Courier({
    required this.name,
    required this.avatarUrl,
    required this.rating,
    required this.totalDeliveries,
    required this.vehicle,
    required this.licensePlate,
    required this.phone,
  });
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;
  final String? customization;

  const OrderItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.customization,
  });
}

class DeliveryOrder {
  final String id;
  final String restaurantName;
  final String restaurantAddress;
  final String destinationAddress;
  final String deliveryNotes;
  final DateTime orderTime;
  final int estimatedMinutes;
  final OrderStepStatus currentStatus;
  final Courier courier;
  final List<OrderItem> items;
  final double deliveryFee;
  final double serviceFee;
  final double tip;

  const DeliveryOrder({
    required this.id,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.destinationAddress,
    required this.deliveryNotes,
    required this.orderTime,
    required this.estimatedMinutes,
    required this.currentStatus,
    required this.courier,
    required this.items,
    required this.deliveryFee,
    required this.serviceFee,
    this.tip = 3.50,
  });

  double get subtotal =>
      items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get total => subtotal + deliveryFee + serviceFee + tip;

  // Mock initial order for demonstration
  static DeliveryOrder sampleActiveOrder = DeliveryOrder(
    id: '#DF-8924',
    restaurantName: 'Artisan Burger Co.',
    restaurantAddress: '742 Evergreen Terrace, Springfield',
    destinationAddress: 'Apt 4B, 102 Sunset Boulevard, Metro City',
    deliveryNotes: 'Leave at front door and ring buzzer #402',
    orderTime: DateTime.now().subtract(const Duration(minutes: 22)),
    estimatedMinutes: 14,
    currentStatus: OrderStepStatus.onTheWay,
    courier: const Courier(
      name: 'Alex Vance',
      avatarUrl: '',
      rating: 4.9,
      totalDeliveries: 1248,
      vehicle: 'Silver Honda Civic',
      licensePlate: '7XKM89',
      phone: '+1 (555) 234-5678',
    ),
    items: const [
      OrderItem(
        name: 'Truffle & Bacon Wagyu Burger',
        quantity: 2,
        price: 18.50,
        customization: 'Medium rare, extra smoked gouda',
      ),
      OrderItem(
        name: 'Parmesan Herb Truffle Fries',
        quantity: 1,
        price: 7.00,
        customization: 'Garlic aioli on the side',
      ),
      OrderItem(
        name: 'Craft Cold Brew Shake',
        quantity: 1,
        price: 6.50,
        customization: 'Oat milk base',
      ),
    ],
    deliveryFee: 2.99,
    serviceFee: 1.50,
    tip: 4.00,
  );
}
