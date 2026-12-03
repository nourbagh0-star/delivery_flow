import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/order_tracking_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/screens/order_receipt_screen.dart';
import 'package:delivery_flow/features/safedrop/data/models/safedrop_verification.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/drop_off_preference_selector.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/safedrop_status_card.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/safedrop_photo_modal.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    SafeDropController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  tearDown(() {
    SafeDropController.instance.reset();
    CartController().clearCart();
    NotificationController.instance.clearAll();
    NotificationController.instance.dismissHeadsUp();
  });

  group('Week 18: SafeDrop™ Photo Proof-of-Delivery & Secure Handover PIN Hub', () {
    test(
      'SafeDropController manages session lifecycle, PIN generation, and drop-off simulation',
      () {
        final controller = SafeDropController.instance;

        expect(controller.currentSession.orderId, equals('#DF-8924'));
        expect(controller.currentSession.isDelivered, isFalse);
        expect(controller.currentSession.handoverPin.length, equals(4));

        // 1. Initialize custom session
        final session = controller.initSession(
          orderId: '#DF-9901',
          method: DropOffMethod.handToMeWithPin,
          requiresPin: true,
          gateCode: '#8821',
          customInstructions: 'Call upon arrival',
          doNotRingBell: false,
        );

        expect(session.orderId, equals('#DF-9901'));
        expect(session.requiresPin, isTrue);
        expect(session.handoverPin.length, equals(4));
        expect(session.gateCode, equals('#8821'));
        expect(session.doNotRingBell, isFalse);

        // 2. PIN verification failure and success
        expect(controller.verifyPin('#DF-9901', '0000'), isFalse);
        expect(controller.getSession('#DF-9901')!.isDelivered, isFalse);

        final validPin = session.handoverPin;
        expect(controller.verifyPin('#DF-9901', validPin), isTrue);
        expect(controller.getSession('#DF-9901')!.isDelivered, isTrue);
        expect(controller.getSession('#DF-9901')!.dropOffTimestamp, isNotNull);

        // 3. Confirm receipt
        controller.confirmReceipt('#DF-9901');
        expect(controller.getSession('#DF-9901')!.customerConfirmed, isTrue);

        // 4. Update preferences
        controller.updatePreferences(
          method: DropOffMethod.meetInLobby,
          doNotRingBell: true,
        );
        expect(
          controller.currentSession.method,
          equals(DropOffMethod.meetInLobby),
        );
        expect(controller.currentSession.doNotRingBell, isTrue);

        // 5. Reset
        controller.reset();
        expect(controller.currentSession.orderId, equals('#DF-8924'));
      },
    );

    testWidgets(
      'DropOffPreferenceSelector toggles options, PIN, and updates controller',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(child: DropOffPreferenceSelector()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SafeDrop™ Delivery Options'), findsOneWidget);
        expect(find.text('Customize'), findsOneWidget);

        // Tap Customize to expand
        await tester.tap(find.text('Customize'));
        await tester.pumpAndSettle();

        expect(find.text('Collapse'), findsOneWidget);
        expect(find.text('Leave at Door'), findsWidgets);
        expect(find.text('Hand to Me (with PIN)'), findsOneWidget);
        expect(find.text('Meet in Lobby / Outside'), findsOneWidget);

        // Select Meet in Lobby
        await tester.tap(find.text('Meet in Lobby / Outside'));
        await tester.pumpAndSettle();
        expect(
          SafeDropController.instance.currentSession.method,
          equals(DropOffMethod.meetInLobby),
        );

        // Enter gate code
        await tester.enterText(find.byType(TextField).first, '#1234');
        await tester.pumpAndSettle();
        expect(
          SafeDropController.instance.currentSession.gateCode,
          equals('#1234'),
        );
      },
    );

    testWidgets(
      'SafeDropStatusCard renders in-transit PIN and delivered photo verification',
      (tester) async {
        final controller = SafeDropController.instance;
        controller.reset();
        controller.updatePreferences(requiresPin: true);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: SafeDropStatusCard(isDelivered: false),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // In-transit view with PIN
        expect(find.text('Secure Handover PIN'), findsOneWidget);
        expect(find.text('Share with courier upon arrival'), findsOneWidget);
        expect(
          find.text(controller.currentSession.handoverPin),
          findsOneWidget,
        );

        // Rebuild with delivered state
        controller.simulateCourierDropOff(orderId: '#DF-8924');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: SafeDropStatusCard(isDelivered: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SafeDrop™ Verified Drop-Off'), findsOneWidget);
        expect(find.text('Doorstep Delivery Photo Captured'), findsOneWidget);
        expect(find.text('View Delivery Proof & Watermark'), findsOneWidget);
      },
    );

    testWidgets(
      'SafeDropPhotoModal displays delivery proof and confirms receipt',
      (tester) async {
        final session = SafeDropController.instance.currentSession.copyWith(
          isDelivered: true,
          dropOffTimestamp: DateTime.now(),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => SafeDropPhotoModal.show(ctx, session),
                  child: const Text('Open Proof'),
                ),
              ),
            ),
          ),
        );

        // Open Modal
        await tester.tap(find.text('Open Proof'));
        await tester.pumpAndSettle();

        expect(find.text('SafeDrop™ Delivery Proof'), findsOneWidget);
        expect(find.text('GPS Geofence Verified'), findsOneWidget);
        expect(find.text('SAFEDROP™'), findsOneWidget);
        expect(find.text('Alex Vance (4.95 ★)'), findsOneWidget);
        expect(find.text('Report Issue'), findsOneWidget);
        expect(find.text('Looks Good! 👍'), findsOneWidget);

        // Confirm receipt
        await tester.tap(find.text('Looks Good! 👍'));
        await tester.pumpAndSettle();

        expect(
          SafeDropController.instance.currentSession.customerConfirmed,
          isTrue,
        );
      },
    );

    testWidgets('CheckoutScreen mounts DropOffPreferenceSelector', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DropOffPreferenceSelector), findsOneWidget);
      expect(find.text('SafeDrop™ Delivery Options'), findsOneWidget);
    });

    testWidgets('OrderTrackingScreen mounts SafeDropStatusCard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OrderTrackingScreen(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(SafeDropStatusCard), findsOneWidget);
    });

    testWidgets(
      'OrderReceiptScreen displays SafeDrop proof row and opens modal',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const OrderReceiptScreen(orderId: '#DF-8924'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SafeDrop™ Proof'), findsOneWidget);
        expect(find.text('Verified Photo 📸'), findsOneWidget);

        // Tap verified photo
        await tester.tap(find.text('Verified Photo 📸'));
        await tester.pumpAndSettle();

        expect(find.text('SafeDrop™ Delivery Proof'), findsOneWidget);
        expect(find.text('SAFEDROP™'), findsOneWidget);
      },
    );
  });
}
