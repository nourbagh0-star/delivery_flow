import 'package:flutter/material.dart';

enum DropOffMethod {
  leaveAtDoor,
  handToMeWithPin,
  meetInLobby,
  leaveWithConcierge,
}

extension DropOffMethodX on DropOffMethod {
  String get label {
    switch (this) {
      case DropOffMethod.leaveAtDoor:
        return 'Leave at Door';
      case DropOffMethod.handToMeWithPin:
        return 'Hand to Me (with PIN)';
      case DropOffMethod.meetInLobby:
        return 'Meet in Lobby / Outside';
      case DropOffMethod.leaveWithConcierge:
        return 'Leave with Concierge';
    }
  }

  String get subtitle {
    switch (this) {
      case DropOffMethod.leaveAtDoor:
        return 'Contactless drop-off with photo proof';
      case DropOffMethod.handToMeWithPin:
        return '4-digit secure handover verification';
      case DropOffMethod.meetInLobby:
        return 'Meet courier at building entrance';
      case DropOffMethod.leaveWithConcierge:
        return 'Deliver to front desk or security';
    }
  }

  IconData get icon {
    switch (this) {
      case DropOffMethod.leaveAtDoor:
        return Icons.door_front_door_outlined;
      case DropOffMethod.handToMeWithPin:
        return Icons.pin_outlined;
      case DropOffMethod.meetInLobby:
        return Icons.apartment_rounded;
      case DropOffMethod.leaveWithConcierge:
        return Icons.support_agent_rounded;
    }
  }
}

class SafeDropVerification {
  final String orderId;
  final DropOffMethod method;
  final String handoverPin;
  final bool requiresPin;
  final String? customInstructions;
  final String? gateCode;
  final bool doNotRingBell;
  final bool isDelivered;
  final String? photoProofUrl;
  final DateTime? dropOffTimestamp;
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final String courierName;
  final double courierRating;
  final bool customerConfirmed;

  const SafeDropVerification({
    required this.orderId,
    this.method = DropOffMethod.leaveAtDoor,
    required this.handoverPin,
    this.requiresPin = false,
    this.customInstructions,
    this.gateCode,
    this.doNotRingBell = true,
    this.isDelivered = false,
    this.photoProofUrl,
    this.dropOffTimestamp,
    this.latitude = 37.7749,
    this.longitude = -122.4194,
    this.accuracyMeters = 4.2,
    this.courierName = 'Alex Vance',
    this.courierRating = 4.95,
    this.customerConfirmed = false,
  });

  String get formattedGps =>
      '${latitude.toStringAsFixed(4)}° N, ${longitude.abs().toStringAsFixed(4)}° W';

  SafeDropVerification copyWith({
    String? orderId,
    DropOffMethod? method,
    String? handoverPin,
    bool? requiresPin,
    String? customInstructions,
    String? gateCode,
    bool? doNotRingBell,
    bool? isDelivered,
    String? photoProofUrl,
    DateTime? dropOffTimestamp,
    double? latitude,
    double? longitude,
    double? accuracyMeters,
    String? courierName,
    double? courierRating,
    bool? customerConfirmed,
  }) {
    return SafeDropVerification(
      orderId: orderId ?? this.orderId,
      method: method ?? this.method,
      handoverPin: handoverPin ?? this.handoverPin,
      requiresPin: requiresPin ?? this.requiresPin,
      customInstructions: customInstructions ?? this.customInstructions,
      gateCode: gateCode ?? this.gateCode,
      doNotRingBell: doNotRingBell ?? this.doNotRingBell,
      isDelivered: isDelivered ?? this.isDelivered,
      photoProofUrl: photoProofUrl ?? this.photoProofUrl,
      dropOffTimestamp: dropOffTimestamp ?? this.dropOffTimestamp,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      courierName: courierName ?? this.courierName,
      courierRating: courierRating ?? this.courierRating,
      customerConfirmed: customerConfirmed ?? this.customerConfirmed,
    );
  }
}
