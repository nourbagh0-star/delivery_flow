import 'package:flutter/material.dart';
import 'package:delivery_flow/features/receipt/data/models/order_receipt.dart';

class ReceiptController extends ChangeNotifier {
  static final ReceiptController _instance = ReceiptController._internal();
  factory ReceiptController() => _instance;
  static ReceiptController get instance => _instance;

  ReceiptController._internal() {
    _initDefaultReceipts();
  }

  final Map<String, OrderReceipt> _receipts = {};

  Map<String, OrderReceipt> get receipts => Map.unmodifiable(_receipts);

  /// Restores the default sample receipts (used by tests).
  void reset() {
    _receipts.clear();
    _initDefaultReceipts();
    notifyListeners();
  }

  void _initDefaultReceipts() {
    _receipts['#DF-8924'] = OrderReceipt(
      orderId: '#DF-8924',
      restaurantName: 'Artisan Burger Co.',
      storeAddress: '108 Downtown Market St, Metro City',
      vatNumber: 'VAT-94819402',
      orderDate: DateTime.now().subtract(const Duration(minutes: 24)),
      deliveryAddress: 'Apt 4B, 102 Sunset Boulevard, Metro City',
      courierName: 'Alex Vance',
      paymentMethod: 'Apple Pay (•••• 4242)',
      subtotal: 40.00,
      deliveryFee: 2.99,
      serviceFee: 1.50,
      tip: 4.01,
      discount: 0.0,
      items: const [
        OrderReceiptItem(
          name: 'Truffle & Bacon Wagyu Burger',
          quantity: 2,
          unitPrice: 16.50,
          modifiers: ['Extra Smoked Gouda', 'Well Done'],
        ),
        OrderReceiptItem(
          name: 'Parmesan Herb Truffle Fries',
          quantity: 1,
          unitPrice: 7.00,
        ),
      ],
    );

    _receipts['#DF-7812'] = OrderReceipt(
      orderId: '#DF-7812',
      restaurantName: 'Green Bowl Salad Co.',
      storeAddress: '45 Green Oasis Way, Metro City',
      vatNumber: 'VAT-66291044',
      orderDate: DateTime.now().subtract(const Duration(days: 4, hours: 2)),
      deliveryAddress: 'Apt 4B, 102 Sunset Boulevard, Metro City',
      courierName: 'Marcus Miller',
      paymentMethod: 'Visa Card (•••• 1092)',
      subtotal: 19.50,
      deliveryFee: 0.00, // free delivery promo
      serviceFee: 1.30,
      tip: 2.00,
      discount: 0.0,
      items: const [
        OrderReceiptItem(
          name: 'Avocado Green Goddess Bowl',
          quantity: 1,
          unitPrice: 13.00,
          modifiers: ['Organic Quinoa', 'Tahini Lime Dressing'],
        ),
        OrderReceiptItem(
          name: 'Cold Pressed Green Smoothie',
          quantity: 1,
          unitPrice: 6.50,
        ),
      ],
    );

    _receipts['#DF-6651'] = OrderReceipt(
      orderId: '#DF-6651',
      restaurantName: 'Pizzeria Napoli',
      storeAddress: '14 Via Roma Blvd, Metro City',
      vatNumber: 'VAT-88412033',
      orderDate: DateTime.now().subtract(const Duration(days: 8, hours: 5)),
      deliveryAddress: 'Apt 4B, 102 Sunset Boulevard, Metro City',
      courierName: 'Dmitri Petrov',
      paymentMethod: 'Apple Pay (•••• 4242)',
      subtotal: 25.00,
      deliveryFee: 1.99,
      serviceFee: 1.21,
      tip: 3.00,
      discount: 0.0,
      items: const [
        OrderReceiptItem(
          name: 'Woodfired Margherita DOC',
          quantity: 1,
          unitPrice: 16.00,
          modifiers: ['Buffalo Mozzarella', 'Fresh Basil'],
        ),
        OrderReceiptItem(
          name: 'Rosemary Garlic Focaccia',
          quantity: 1,
          unitPrice: 9.00,
        ),
      ],
    );
  }

  OrderReceipt getReceipt(String orderId) {
    if (_receipts.containsKey(orderId)) {
      return _receipts[orderId]!;
    }
    // Fallback receipt
    return OrderReceipt(
      orderId: orderId,
      restaurantName: 'Artisan Burger Co.',
      storeAddress: '108 Downtown Market St, Metro City',
      vatNumber: 'VAT-94819402',
      orderDate: DateTime.now(),
      deliveryAddress: 'Apt 4B, 102 Sunset Boulevard, Metro City',
      courierName: 'Alex Vance',
      paymentMethod: 'Apple Pay (•••• 4242)',
      subtotal: 23.50,
      deliveryFee: 2.99,
      serviceFee: 1.50,
      tip: 3.00,
      items: const [
        OrderReceiptItem(
          name: 'Truffle & Bacon Wagyu Burger',
          quantity: 1,
          unitPrice: 16.50,
        ),
        OrderReceiptItem(
          name: 'Parmesan Herb Truffle Fries',
          quantity: 1,
          unitPrice: 7.00,
        ),
      ],
    );
  }

  void addExtraTip(String orderId, double amount, List<String> compliments) {
    if (_receipts.containsKey(orderId)) {
      _receipts[orderId]!.extraCourierTip += amount;
      final existingCompliments = List<String>.from(
        _receipts[orderId]!.courierCompliments,
      );
      for (final c in compliments) {
        if (!existingCompliments.contains(c)) {
          existingCompliments.add(c);
        }
      }
      _receipts[orderId]!.courierCompliments = existingCompliments;
      notifyListeners();
    }
  }

  void addReceipt(OrderReceipt receipt) {
    _receipts[receipt.orderId] = receipt;
    notifyListeners();
  }
}
