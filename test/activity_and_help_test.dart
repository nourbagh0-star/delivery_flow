import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/shell/presentation/widgets/live_activity_banner.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_help_sheet.dart';

void main() {
  group('LiveActivityBanner and OrderHelpSheet Tests', () {
    testWidgets('LiveActivityBanner renders delivery ETA and responds to tap', (tester) async {
      bool tapped = false;
      bool dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LiveActivityBanner(
              restaurantName: 'Artisan Burger Co.',
              eta: '14m ETA',
              onTap: () => tapped = true,
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      );

      expect(find.text('Active Delivery'), findsOneWidget);
      expect(find.text('14m ETA'), findsOneWidget);
      expect(find.textContaining('Alex Vance is en route'), findsOneWidget);

      await tester.tap(find.text('Active Delivery'));
      expect(tapped, isTrue);

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, isTrue);
    });

    testWidgets('OrderHelpSheet renders help options and cancel action', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderHelpSheet(
              order: DeliveryOrder.sampleActiveOrder,
            ),
          ),
        ),
      );

      expect(find.text('Order Help & Support'), findsOneWidget);
      expect(find.text('Update Delivery Instructions'), findsOneWidget);
      expect(find.text('Chat with 24/7 Support'), findsOneWidget);
      expect(find.text('Cancel Order'), findsOneWidget);
    });
  });
}
