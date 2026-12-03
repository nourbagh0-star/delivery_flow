import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/explore/presentation/screens/restaurant_detail_screen.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/courier_chat_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_review_sheet.dart';

void main() {
  group('Week 3 Widgets Tests', () {
    testWidgets('RestaurantDetailScreen renders tabs and menu items', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RestaurantDetailScreen(restaurantName: 'Artisan Burger Co.'),
        ),
      );

      expect(find.text('Artisan Burger Co.'), findsWidgets);
      expect(find.text('Popular'), findsWidgets);
      expect(find.text('Burgers'), findsOneWidget);
      expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);
    });

    testWidgets(
      'CourierChatScreen displays courier details and quick reply chips',
      (tester) async {
        const courier = Courier(
          name: 'Alex Vance',
          avatarUrl: '',
          rating: 4.9,
          totalDeliveries: 1248,
          vehicle: 'Silver Honda Civic',
          licensePlate: '7XKM89',
          phone: '+1 555-0199',
        );

        await tester.pumpWidget(
          const MaterialApp(home: CourierChatScreen(courier: courier)),
        );

        expect(find.text('Alex Vance'), findsOneWidget);
        expect(find.textContaining('Honda Civic'), findsOneWidget);
        expect(find.text('Leave order at the door 📦'), findsOneWidget);
      },
    );

    testWidgets('OrderReviewSheet renders food and courier rating sections', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderReviewSheet(order: DeliveryOrder.sampleActiveOrder),
          ),
        ),
      );

      expect(find.text('Rate Your Experience'), findsOneWidget);
      expect(find.text('How was the food?'), findsOneWidget);
      expect(find.text('How was your delivery partner?'), findsOneWidget);
      expect(find.text('Submit Review', skipOffstage: false), findsOneWidget);
    });
  });
}
