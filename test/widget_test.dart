import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/main.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';

void main() {
  tearDown(() {
    BundleController.instance.reset();
  });

  testWidgets('DeliveryFlowApp initial render smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DeliveryFlowApp());

    // Verify that the tracking screen displays the order id and estimated time header
    expect(find.text('#DF-8924'), findsOneWidget);
    expect(find.text('Live Status Tracker'), findsOneWidget);
    expect(find.text('Tracking'), findsOneWidget);
  });
}
