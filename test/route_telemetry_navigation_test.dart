import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/tracking/data/models/route_telemetry.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/delivery_map_mock.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/route_telemetry_hud.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  setUp(() {
    RouteTelemetryController.instance.reset();
    BundleController.instance.reset();
    NotificationController.instance.clearAll();
  });

  tearDown(() {
    RouteTelemetryController.instance.reset();
    BundleController.instance.reset();
    NotificationController.instance.clearAll();
  });

  group('Week 15: Live Telemetry & Animated Courier GPS Navigation', () {
    test(
      'RouteTelemetryController computes metrics, speed, bearing, and waypoints',
      () {
        final controller = RouteTelemetryController.instance;

        expect(controller.progress, equals(0.35));
        expect(controller.isPlaying, isFalse);
        expect(controller.speedMultiplier, equals(1.0));
        expect(controller.isCameraLocked, isTrue);
        expect(controller.hasDetour, isFalse);

        // Verify standard 2-stop waypoints (Origin + Destination)
        final waypoints = controller.waypoints;
        expect(waypoints.length, equals(2));
        expect(waypoints[0].type, equals(WaypointType.pickup));
        expect(waypoints[1].type, equals(WaypointType.dropoff));

        // Telemetry calculation
        final telemetry = controller.currentTelemetry;
        expect(telemetry.currentSpeedKmh, greaterThan(0));
        expect(telemetry.headingDegrees, greaterThanOrEqualTo(0));
        expect(telemetry.headingDegrees, lessThanOrEqualTo(360));
        expect(telemetry.formattedSpeed.contains('km/h'), isTrue);
        expect(telemetry.formattedRemainingDistance, isNotEmpty);
        expect(telemetry.formattedEta, isNotEmpty);
        expect(telemetry.instruction.text, isNotEmpty);

        // Test stepping progress
        controller.setProgress(0.60);
        expect(controller.progress, equals(0.60));
        final midTelemetry = controller.currentTelemetry;
        expect(
          midTelemetry.remainingDistanceKm,
          lessThan(telemetry.remainingDistanceKm),
        );

        // Test speed multiplier
        controller.setSpeedMultiplier(2.0);
        expect(controller.speedMultiplier, equals(2.0));

        // Test camera lock
        controller.toggleCameraLock();
        expect(controller.isCameraLocked, isFalse);
        controller.recenterCamera();
        expect(controller.isCameraLocked, isTrue);

        // Test near arrival triggers
        controller.setProgress(0.98);
        final arrivalTelemetry = controller.currentTelemetry;
        expect(arrivalTelemetry.isNearArrival, isTrue);
        expect(
          arrivalTelemetry.instruction.turn,
          equals(NavigationTurn.arriving),
        );
        expect(arrivalTelemetry.formattedEta, equals('Arriving now'));
      },
    );

    test(
      'RouteTelemetryController dynamically injects detour waypoint when bundle confirmed',
      () {
        final controller = RouteTelemetryController.instance;
        final bundle = BundleController.instance;

        expect(controller.hasDetour, isFalse);
        expect(controller.waypoints.length, equals(2));

        // Start multi-store session and add item
        bundle.startBundleSession(
          primaryOrderId: '#DF-8924',
          primaryStoreName: 'Artisan Burger Co.',
          autoTick: false,
        );
        final store = bundle.stores.first;
        bundle.addItem(store.curatedItems.first);
        bundle.confirmBundle();

        // Controller should detect active bundle detour
        expect(controller.hasDetour, isTrue);
        final waypoints = controller.waypoints;
        expect(waypoints.length, equals(3));
        expect(waypoints[1].type, equals(WaypointType.detour));
        expect(waypoints[1].title, equals('Corner QuickMart'));
        expect(waypoints[1].subtitle, contains('DoubleDash'));

        // Detour route geometry has extra segments
        expect(controller.routePoints.length, equals(5));

        // Telemetry instruction should reflect detour stopover when in segment 1
        controller.setProgress(0.25);
        final detourTelemetry = controller.currentTelemetry;
        expect(detourTelemetry.instruction.text, contains('Corner QuickMart'));
      },
    );

    testWidgets(
      'RouteTelemetryHud displays turn instruction, speedometer, bearing, and controls',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = RouteTelemetryController.instance;
        controller.setProgress(0.35);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SizedBox(
                height: 400,
                width: double.infinity,
                child: RouteTelemetryHud(),
              ),
            ),
          ),
        );
        await tester.pump();

        // Verify instruction card and street
        expect(find.byIcon(Icons.turn_right_rounded), findsOneWidget);
        expect(find.textContaining('Turn right on 5th Ave'), findsOneWidget);
        expect(find.text('5th Avenue'), findsOneWidget);

        // Verify Speedometer chip
        expect(find.byIcon(Icons.speed_rounded), findsOneWidget);
        expect(find.text('km/h'), findsOneWidget);

        // Verify Bearing Compass
        expect(find.byIcon(Icons.navigation_rounded), findsOneWidget);

        // Verify Speed multiplier toggle button
        expect(find.text('1x'), findsOneWidget);
        await tester.tap(find.text('1x'));
        await tester.pump();
        expect(controller.speedMultiplier, equals(2.0));
        expect(find.text('2x'), findsOneWidget);

        // Verify Play/Pause button
        final playButtonFinder = find.byIcon(Icons.play_arrow_rounded);
        expect(playButtonFinder, findsOneWidget);
        await tester.tap(playButtonFinder);
        await tester.pump();
        expect(controller.isPlaying, isTrue);

        // Pause back
        await tester.tap(find.byIcon(Icons.pause_rounded));
        await tester.pump();
        expect(controller.isPlaying, isFalse);

        // Verify Recenter button
        final recenterButtonFinder = find.byIcon(Icons.my_location_rounded);
        expect(recenterButtonFinder, findsOneWidget);
        await tester.tap(recenterButtonFinder);
        await tester.pump();
        expect(controller.isCameraLocked, isTrue);

        // Test Near Arrival banner
        controller.setProgress(0.98);
        await tester.pump();
        expect(
          find.text('Courier is approaching your door / intercom!'),
          findsOneWidget,
        );

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'DeliveryMapMock renders vector canvas with HUD and custom controller',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        bool recentered = false;
        final controller = RouteTelemetryController.instance;
        controller.setProgress(0.40);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: DeliveryMapMock(
                height: 380,
                autoAnimate: false, // Deterministic in tests
                onRecenter: () => recentered = true,
              ),
            ),
          ),
        );
        await tester.pump();

        // CustomPainter canvas is rendered
        expect(find.byType(CustomPaint), findsWidgets);

        // Telemetry HUD is mounted
        expect(find.byType(RouteTelemetryHud), findsOneWidget);

        // Tap recenter button
        await tester.tap(find.byIcon(Icons.my_location_rounded));
        await tester.pump();
        expect(recentered, isTrue);
      },
    );
  });
}
