import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:delivery_flow/features/tracking/data/models/route_telemetry.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

class RouteTelemetryController extends ChangeNotifier {
  static RouteTelemetryController _instance =
      RouteTelemetryController._internal();
  static RouteTelemetryController get instance => _instance;

  @visibleForTesting
  static void setInstanceForTesting(RouteTelemetryController testInstance) {
    _instance = testInstance;
  }

  RouteTelemetryController._internal() {
    _initRoute();
    BundleController.instance.addListener(_onBundleChange);
  }

  void _onBundleChange() {
    _updateGeometry();
    notifyListeners();
  }

  double _progress = 0.35; // Initial mid-route position for realism
  bool _isPlaying = false;
  double _speedMultiplier = 1.0;
  bool _isCameraLocked = true;
  Timer? _simulationTimer;
  bool _arrivalNotificationTriggered = false;

  // Cache of route polyline points normalized (0.0 to 1.0 canvas space)
  late List<Offset> _routePoints;
  late List<Waypoint> _waypoints;

  double get progress => _progress;
  bool get isPlaying => _isPlaying;
  double get speedMultiplier => _speedMultiplier;
  bool get isCameraLocked => _isCameraLocked;

  List<Waypoint> get waypoints {
    _updateGeometry();
    return List.unmodifiable(_waypoints);
  }

  List<Offset> get routePoints {
    _updateGeometry();
    return List.unmodifiable(_routePoints);
  }

  bool get hasDetour => BundleController.instance.isBundleAdded;

  void _initRoute() {
    _waypoints = _generateWaypoints();
    _routePoints = _generateRoutePoints();
  }

  List<Waypoint> _generateWaypoints() {
    final bundleSession = BundleController.instance.session;
    final isBundled = BundleController.instance.isBundleAdded;

    final origin = Waypoint(
      id: 'wp-restaurant',
      title: bundleSession?.primaryStoreName ?? 'Artisan Burger Co.',
      subtitle: 'Primary Restaurant (Stop 1)',
      type: WaypointType.pickup,
      positionRatio: const Offset(0.20, 0.28),
      address: '742 Evergreen Terrace',
    );

    final destination = const Waypoint(
      id: 'wp-dropoff',
      title: 'Your Delivery Address',
      subtitle: '1042 Market St, Apt 4B',
      type: WaypointType.dropoff,
      positionRatio: Offset(0.82, 0.62),
      address: '1042 Market St, Apt 4B',
    );

    if (isBundled && bundleSession?.secondaryStore != null) {
      final detour = Waypoint(
        id: 'wp-detour',
        title: bundleSession!.secondaryStore!.name,
        subtitle: 'DoubleDash™ Add-On Stop',
        type: WaypointType.detour,
        positionRatio: const Offset(0.55, 0.38),
        address: '88 4th Avenue, Suite 12',
        stopDurationMinutes: 3,
      );
      return [origin, detour, destination];
    }

    return [origin, destination];
  }

  List<Offset> _generateRoutePoints() {
    if (hasDetour) {
      // 4-segment detour route: Origin -> Turn -> Detour Store -> Mid Turn -> Destination
      return const [
        Offset(0.20, 0.28), // Origin (Burger Co)
        Offset(0.42, 0.28), // Turn towards detour
        Offset(0.55, 0.38), // Detour Stop (Corner QuickMart)
        Offset(0.55, 0.62), // Main Avenue Turn
        Offset(0.82, 0.62), // Destination (Home)
      ];
    } else {
      // Standard 3-segment route: Origin -> Turn 1 -> Turn 2 -> Destination
      return const [
        Offset(0.20, 0.28), // Origin
        Offset(0.55, 0.28), // Turn 1
        Offset(0.55, 0.62), // Turn 2
        Offset(0.82, 0.62), // Destination
      ];
    }
  }

  void _updateGeometry() {
    _waypoints = _generateWaypoints();
    _routePoints = _generateRoutePoints();
  }

  /// Syncs route geometry with BundleController state
  void refreshRouteGeometry() {
    _updateGeometry();
    notifyListeners();
  }

  /// Sets simulation progress directly (0.0 to 1.0)
  void setProgress(double value) {
    _progress = value.clamp(0.0, 1.0);
    _checkArrivalAlert();
    notifyListeners();
  }

  /// Step forward or backward by a delta
  void stepForward(double delta) {
    setProgress(_progress + delta);
  }

  /// Toggles continuous simulation playback
  void togglePlayPause() {
    if (_isPlaying) {
      pauseSimulation();
    } else {
      startLiveSimulation();
    }
  }

  void startLiveSimulation({bool autoTick = true}) {
    _isPlaying = true;
    _simulationTimer?.cancel();

    if (autoTick) {
      // 50ms ticks for fluid 20fps telemetry updates
      _simulationTimer = Timer.periodic(const Duration(milliseconds: 50), (
        timer,
      ) {
        if (!_isPlaying) {
          timer.cancel();
          return;
        }

        double nextProgress = _progress + (0.002 * _speedMultiplier);
        if (nextProgress >= 1.0) {
          nextProgress = 1.0;
          _isPlaying = false;
          timer.cancel();
        }

        setProgress(nextProgress);
      });
    }

    notifyListeners();
  }

  void pauseSimulation() {
    _isPlaying = false;
    _simulationTimer?.cancel();
    _simulationTimer = null;
    notifyListeners();
  }

  void setSpeedMultiplier(double multiplier) {
    _speedMultiplier = multiplier;
    notifyListeners();
  }

  void toggleCameraLock() {
    _isCameraLocked = !_isCameraLocked;
    notifyListeners();
  }

  void recenterCamera() {
    _isCameraLocked = true;
    notifyListeners();
  }

  void _checkArrivalAlert() {
    final telemetry = currentTelemetry;
    if (telemetry.isNearArrival && !_arrivalNotificationTriggered) {
      _arrivalNotificationTriggered = true;
      NotificationController.instance.notifyDriverApproaching(
        courierName: 'Alex Rivera',
        minutesAway: 2,
      );
    }
  }

  /// Computes the live telemetry data for the current progress
  RouteTelemetry get currentTelemetry {
    _updateGeometry();

    final points = _routePoints;
    if (points.isEmpty) {
      return RouteTelemetry(
        progress: _progress,
        currentSpeedKmh: 0,
        headingDegrees: 0,
        remainingDistanceKm: 0,
        remainingMinutes: 0,
        traffic: TrafficCondition.clear,
        instruction: const NavigationInstruction(
          turn: NavigationTurn.straight,
          streetName: 'Market St',
          distanceMeters: 0,
          text: 'Arrived',
        ),
        isNearArrival: true,
        isAtDetour: false,
        activeSegmentIndex: 0,
        waypoints: _waypoints,
      );
    }

    // Calculate total path distance and segment details
    double totalDist = 0;
    List<double> segmentDists = [];
    for (int i = 0; i < points.length - 1; i++) {
      final d = (points[i + 1] - points[i]).distance;
      segmentDists.add(d);
      totalDist += d;
    }

    final targetDist = totalDist * _progress;
    double accumulated = 0;
    int activeSegment = 0;
    double segmentRatio = 0.0;

    for (int i = 0; i < segmentDists.length; i++) {
      if (accumulated + segmentDists[i] >= targetDist) {
        activeSegment = i;
        segmentRatio = segmentDists[i] > 0
            ? (targetDist - accumulated) / segmentDists[i]
            : 0.0;
        break;
      }
      accumulated += segmentDists[i];
      if (i == segmentDists.length - 1) {
        activeSegment = i;
        segmentRatio = 1.0;
      }
    }

    // Heading calculation from current segment vector
    final p1 = points[activeSegment];
    final p2 = points[min(activeSegment + 1, points.length - 1)];
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    double headingRad = atan2(dy, dx);
    double headingDeg = (headingRad * 180 / pi);
    if (headingDeg < 0) headingDeg += 360;

    // Remaining distance (scaled where total route is ~2.8 km, or 3.6 km if detour)
    final totalKm = hasDetour ? 3.6 : 2.8;
    final remainingKm = (totalKm * (1.0 - _progress)).clamp(0.0, totalKm);
    final remainingMins = (remainingKm * 3.5).ceil();

    // Speed calculation (slows on turns / waypoints, stops if near detour stop)
    double speedKmh = 34.0;
    bool isAtDetour = false;

    if (hasDetour && activeSegment == 1 && segmentRatio > 0.8) {
      // Approaching detour store
      speedKmh = 12.0;
    } else if (hasDetour && activeSegment == 2 && segmentRatio < 0.2) {
      // Just leaving detour store
      speedKmh = 15.0;
      isAtDetour = true;
    } else if (segmentRatio > 0.85 || segmentRatio < 0.15) {
      // Approaching or coming out of a corner
      speedKmh = 18.0;
    }

    if (_progress >= 0.96) {
      speedKmh = 8.0; // Slowing down at final drop-off
    }
    if (_progress >= 1.0) {
      speedKmh = 0.0;
    }

    // Traffic condition
    TrafficCondition traffic = TrafficCondition.clear;
    if (_progress > 0.4 && _progress < 0.7) {
      traffic = TrafficCondition.moderate;
    }

    // Current navigation instruction
    NavigationInstruction instruction;
    if (_progress >= 0.95) {
      instruction = const NavigationInstruction(
        turn: NavigationTurn.arriving,
        streetName: '1042 Market St',
        distanceMeters: 30,
        text: 'Arriving at destination on right',
      );
    } else if (hasDetour && activeSegment == 1) {
      instruction = NavigationInstruction(
        turn: NavigationTurn.stopover,
        streetName: '4th Avenue',
        distanceMeters: ((1.0 - segmentRatio) * 350).round(),
        text:
            'Stop 1: Corner QuickMart in ${((1.0 - segmentRatio) * 350).round()}m',
      );
    } else if (hasDetour && activeSegment == 2) {
      instruction = const NavigationInstruction(
        turn: NavigationTurn.turnRight,
        streetName: 'Grand Boulevard',
        distanceMeters: 420,
        text: 'Departing add-on stop • Turn right on Grand Blvd',
      );
    } else if (activeSegment == 0) {
      instruction = NavigationInstruction(
        turn: NavigationTurn.turnRight,
        streetName: '5th Avenue',
        distanceMeters: ((1.0 - segmentRatio) * 500).round(),
        text:
            'Turn right on 5th Ave in ${((1.0 - segmentRatio) * 500).round()}m',
      );
    } else {
      instruction = NavigationInstruction(
        turn: NavigationTurn.straight,
        streetName: 'Market Street',
        distanceMeters: ((1.0 - segmentRatio) * 600).round(),
        text:
            'Continue straight on Market St for ${((1.0 - segmentRatio) * 600).round()}m',
      );
    }

    return RouteTelemetry(
      progress: _progress,
      currentSpeedKmh: speedKmh,
      headingDegrees: headingDeg,
      remainingDistanceKm: remainingKm,
      remainingMinutes: remainingMins,
      traffic: traffic,
      instruction: instruction,
      isNearArrival: remainingKm < 0.25,
      isAtDetour: isAtDetour,
      activeSegmentIndex: activeSegment,
      waypoints: _waypoints,
    );
  }

  /// Calculates interpolated canvas offset coordinates for driver
  Offset get currentDriverPosition {
    final points = _routePoints;
    if (points.isEmpty) return Offset.zero;
    if (points.length == 1) return points.first;

    double totalDist = 0;
    List<double> segmentDists = [];
    for (int i = 0; i < points.length - 1; i++) {
      final d = (points[i + 1] - points[i]).distance;
      segmentDists.add(d);
      totalDist += d;
    }

    final targetDist = totalDist * _progress;
    double accumulated = 0;

    for (int i = 0; i < segmentDists.length; i++) {
      if (accumulated + segmentDists[i] >= targetDist) {
        final ratio = segmentDists[i] > 0
            ? (targetDist - accumulated) / segmentDists[i]
            : 0.0;
        return Offset.lerp(points[i], points[i + 1], ratio)!;
      }
      accumulated += segmentDists[i];
    }
    return points.last;
  }

  void reset() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
    _isPlaying = false;
    _progress = 0.35;
    _speedMultiplier = 1.0;
    _isCameraLocked = true;
    _arrivalNotificationTriggered = false;
    _initRoute();
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
