import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';

enum WaypointType {
  pickup,
  detour,
  dropoff,
}

enum TrafficLevel {
  clear,
  moderate,
  heavy,
}

enum NavigationTurn {
  straight,
  turnLeft,
  turnRight,
  stopover,
  arriving,
}

class Waypoint {
  final String id;
  final String title;
  final String subtitle;
  final WaypointType type;
  /// Relative position on the map canvas normalized (0.0 to 1.0)
  final Offset positionRatio;
  final String address;
  final int stopDurationMinutes;

  const Waypoint({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.positionRatio,
    required this.address,
    this.stopDurationMinutes = 0,
  });

  IconData get icon {
    switch (type) {
      case WaypointType.pickup:
        return Icons.storefront_rounded;
      case WaypointType.detour:
        return Icons.shopping_basket_rounded;
      case WaypointType.dropoff:
        return Icons.home_rounded;
    }
  }

  Color get color {
    switch (type) {
      case WaypointType.pickup:
        return const Color(0xFF374151);
      case WaypointType.detour:
        return const Color(0xFFFF6F00); // Amber/orange for DoubleDash
      case WaypointType.dropoff:
        return AppColors.primary;
    }
  }
}

class TrafficCondition {
  final TrafficLevel level;
  final String label;
  final int delayMinutes;

  const TrafficCondition({
    required this.level,
    required this.label,
    this.delayMinutes = 0,
  });

  Color get color {
    switch (level) {
      case TrafficLevel.clear:
        return AppColors.statusSuccess;
      case TrafficLevel.moderate:
        return const Color(0xFFFFA000);
      case TrafficLevel.heavy:
        return AppColors.statusError;
    }
  }

  static const clear = TrafficCondition(
    level: TrafficLevel.clear,
    label: 'Fast Route • Clear',
    delayMinutes: 0,
  );

  static const moderate = TrafficCondition(
    level: TrafficLevel.moderate,
    label: 'Moderate Traffic (+2m)',
    delayMinutes: 2,
  );

  static const heavy = TrafficCondition(
    level: TrafficLevel.heavy,
    label: 'Heavy Congestion (+5m)',
    delayMinutes: 5,
  );
}

class NavigationInstruction {
  final NavigationTurn turn;
  final String streetName;
  final int distanceMeters;
  final String text;

  const NavigationInstruction({
    required this.turn,
    required this.streetName,
    required this.distanceMeters,
    required this.text,
  });

  IconData get icon {
    switch (turn) {
      case NavigationTurn.straight:
        return Icons.straight_rounded;
      case NavigationTurn.turnLeft:
        return Icons.turn_left_rounded;
      case NavigationTurn.turnRight:
        return Icons.turn_right_rounded;
      case NavigationTurn.stopover:
        return Icons.store_rounded;
      case NavigationTurn.arriving:
        return Icons.location_on_rounded;
    }
  }
}

class RouteTelemetry {
  final double progress;
  final double currentSpeedKmh;
  final double headingDegrees;
  final double remainingDistanceKm;
  final int remainingMinutes;
  final TrafficCondition traffic;
  final NavigationInstruction instruction;
  final bool isNearArrival;
  final bool isAtDetour;
  final int activeSegmentIndex;
  final List<Waypoint> waypoints;

  const RouteTelemetry({
    required this.progress,
    required this.currentSpeedKmh,
    required this.headingDegrees,
    required this.remainingDistanceKm,
    required this.remainingMinutes,
    required this.traffic,
    required this.instruction,
    required this.isNearArrival,
    required this.isAtDetour,
    required this.activeSegmentIndex,
    required this.waypoints,
  });

  String get formattedRemainingDistance {
    if (remainingDistanceKm < 1.0) {
      return '${(remainingDistanceKm * 1000).round()} m';
    }
    return '${remainingDistanceKm.toStringAsFixed(1)} km';
  }

  String get formattedSpeed => '${currentSpeedKmh.round()} km/h';

  String get formattedEta {
    if (remainingMinutes <= 0 || (isNearArrival && remainingDistanceKm < 0.15)) return 'Arriving now';
    return '~$remainingMinutes mins';
  }
}
