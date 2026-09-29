import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/profile/presentation/screens/rewards_screen.dart';

void main() {
  testWidgets('RewardsScreen renders VIP gold card and redeemable vouchers', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RewardsScreen(),
      ),
    );

    expect(find.text('VIP GOLD TIER'), findsOneWidget);
    expect(find.text('1420'), findsOneWidget);
    expect(find.text('Redeem Vouchers'), findsOneWidget);
    expect(find.text('\$5 Off Any Order'), findsOneWidget);
    expect(find.text('Free Delivery Pass'), findsOneWidget);

    // Redeem $5 voucher (costs 500 pts)
    await tester.tap(find.text('Redeem').first);
    await tester.pumpAndSettle();

    // 1420 - 500 = 920 points remaining
    expect(find.text('920'), findsOneWidget);
  });
}
