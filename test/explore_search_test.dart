import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/features/explore/presentation/screens/explore_screen.dart';

void main() {
  testWidgets('ExploreScreen search filters dishes in real time', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExploreScreen(),
      ),
    );

    // Initial state renders dishes
    expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);
    expect(find.text('Woodfired Margherita DOC'), findsOneWidget);

    // Enter search text "Sushi"
    await tester.enterText(find.byType(TextField), 'Sushi');
    await tester.pumpAndSettle();

    // Only sushi matches
    expect(find.text('Dragon Roll & Spicy Salmon Combo'), findsOneWidget);
    expect(find.text('Truffle & Bacon Wagyu Burger'), findsNothing);

    // Clear search
    await tester.tap(find.byIcon(Icons.cancel_rounded));
    await tester.pumpAndSettle();

    // Restores dishes
    expect(find.text('Truffle & Bacon Wagyu Burger'), findsOneWidget);
  });
}
