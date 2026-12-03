import 'package:flutter/foundation.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';

class CartController extends ChangeNotifier {
  static final CartController _instance = CartController._internal();
  factory CartController() => _instance;
  CartController._internal() {
    _loadInitialSampleData();
  }

  final List<CartItem> _items = [];
  double _tip = 3.50;
  String? _appliedPromo;
  double _promoDiscount = 0.0;
  final double _deliveryFee = 2.99;
  final double _serviceFee = 1.50;

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get tip => _tip;
  String? get appliedPromo => _appliedPromo;
  double get promoDiscount => _promoDiscount;
  double get deliveryFee => _items.isEmpty ? 0.0 : _deliveryFee;
  double get serviceFee => _items.isEmpty ? 0.0 : _serviceFee;

  double get subtotal =>
      _roundToCents(_items.fold(0.0, (sum, item) => sum + item.totalPrice));

  double get grandTotal {
    if (_items.isEmpty) return 0.0;
    final total = subtotal + deliveryFee + serviceFee + _tip - _promoDiscount;
    return total > 0 ? _roundToCents(total) : 0.0;
  }

  static double _roundToCents(double value) => (value * 100).round() / 100;

  void addItem(CartItem item) {
    final existingIndex = _items.indexWhere(
      (i) =>
          i.id == item.id &&
          listEquals(
            i.selectedModifiers.map((m) => m.id).toList()..sort(),
            item.selectedModifiers.map((m) => m.id).toList()..sort(),
          ),
    );

    if (existingIndex != -1) {
      final current = _items[existingIndex];
      _items[existingIndex] = current.copyWith(
        quantity: current.quantity + item.quantity,
      );
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) {
    if (index >= 0 && index < _items.length) {
      if (newQuantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(quantity: newQuantity);
      }
      notifyListeners();
    }
  }

  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void updateSpecialInstructions(int index, String instructions) {
    if (index >= 0 && index < _items.length) {
      _items[index] = _items[index].copyWith(specialInstructions: instructions);
      notifyListeners();
    }
  }

  void setTip(double amount) {
    _tip = amount;
    notifyListeners();
  }

  bool applyPromo(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode == 'SAVE5' || cleanCode == 'GOLD5') {
      _appliedPromo = cleanCode;
      _promoDiscount = 5.00;
      notifyListeners();
      return true;
    } else if (cleanCode == 'GOLD10') {
      _appliedPromo = cleanCode;
      _promoDiscount = 10.00;
      notifyListeners();
      return true;
    } else if (cleanCode == 'GOLD20') {
      _appliedPromo = cleanCode;
      _promoDiscount = 20.00;
      notifyListeners();
      return true;
    } else if (cleanCode == 'DELIVERYFREE') {
      _appliedPromo = cleanCode;
      _promoDiscount = _deliveryFee;
      notifyListeners();
      return true;
    } else if (cleanCode == 'TASTY20') {
      _appliedPromo = cleanCode;
      _promoDiscount = 6.00;
      notifyListeners();
      return true;
    } else if (cleanCode == 'CHEESE15') {
      _appliedPromo = cleanCode;
      _promoDiscount = 4.50;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool applyPromoCode(String code) => applyPromo(code);

  void removePromo() {
    _appliedPromo = null;
    _promoDiscount = 0.0;
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _appliedPromo = null;
    _promoDiscount = 0.0;
    notifyListeners();
  }

  /// Restores the initial sample cart, default tip and no promo (used by tests).
  void reset() {
    _items.clear();
    _loadInitialSampleData();
    _tip = 3.50;
    _appliedPromo = null;
    _promoDiscount = 0.0;
    notifyListeners();
  }

  void _loadInitialSampleData() {
    _items.addAll([
      const CartItem(
        id: 'item_1',
        name: 'Truffle & Bacon Wagyu Burger',
        description:
            'Double smashed wagyu patties, smoked gouda, black truffle mayo',
        basePrice: 16.50,
        imageUrl: '',
        quantity: 2,
        selectedModifiers: [
          CartModifier(id: 'mod_1', name: 'Extra Smoked Gouda', price: 2.00),
        ],
        specialInstructions: 'Medium rare please',
      ),
      const CartItem(
        id: 'item_2',
        name: 'Parmesan Herb Truffle Fries',
        description:
            'Crispy skin-on russet potatoes with rosemary and truffle oil',
        basePrice: 7.00,
        imageUrl: '',
        quantity: 1,
        selectedModifiers: [],
      ),
    ]);
  }
}
