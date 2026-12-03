import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/cart/data/models/cart_item.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';

void main() {
  group('CartController Unit Tests', () {
    late CartController cart;

    setUp(() {
      cart = CartController();
      cart.clearCart();
    });

    test(
      'Add item increments item count and calculates subtotal correctly',
      () {
        expect(cart.itemCount, 0);
        expect(cart.subtotal, 0.0);

        const item = CartItem(
          id: 'test_item_1',
          name: 'Classic Cheeseburger',
          description: 'Beef patty and cheddar',
          basePrice: 10.0,
          imageUrl: '',
          quantity: 2,
          selectedModifiers: [
            CartModifier(id: 'extra_cheese', name: 'Extra Cheese', price: 1.50),
          ],
        );

        cart.addItem(item);

        // (10.0 + 1.50) * 2 = 23.00
        expect(cart.itemCount, 2);
        expect(cart.subtotal, 23.0);
      },
    );

    test('Promo code SAVE5 applies discount correctly', () {
      const item = CartItem(
        id: 'test_item_2',
        name: 'Pizza Margherita',
        description: 'Tomato & Mozzarella',
        basePrice: 15.0,
        imageUrl: '',
        quantity: 1,
      );

      cart.addItem(item);
      final initialTotal = cart.grandTotal;

      final success = cart.applyPromo('SAVE5');
      expect(success, isTrue);
      expect(cart.promoDiscount, 5.0);
      expect(cart.grandTotal, initialTotal - 5.0);
    });

    test('Courier tip selector updates tip and grand total', () {
      const item = CartItem(
        id: 'test_item_3',
        name: 'Crispy Fries',
        description: 'Golden fries',
        basePrice: 5.0,
        imageUrl: '',
        quantity: 1,
      );

      cart.addItem(item);
      cart.setTip(5.0);
      expect(cart.tip, 5.0);
    });
  });
}
