enum AddressType {
  home,
  work,
  gym,
  other,
}

extension AddressTypeX on AddressType {
  String get label {
    switch (this) {
      case AddressType.home:
        return 'Home';
      case AddressType.work:
        return 'Work';
      case AddressType.gym:
        return 'Gym';
      case AddressType.other:
        return 'Other';
    }
  }

  String get iconEmoji {
    switch (this) {
      case AddressType.home:
        return '🏠';
      case AddressType.work:
        return '💼';
      case AddressType.gym:
        return '🏋️';
      case AddressType.other:
        return '📍';
    }
  }
}

enum DropOffPreference {
  leaveAtDoor,
  meetAtDoor,
  meetInLobby,
  leaveWithConcierge,
}

extension DropOffPreferenceX on DropOffPreference {
  String get label {
    switch (this) {
      case DropOffPreference.leaveAtDoor:
        return 'Leave at Door';
      case DropOffPreference.meetAtDoor:
        return 'Meet at Door';
      case DropOffPreference.meetInLobby:
        return 'Meet in Lobby';
      case DropOffPreference.leaveWithConcierge:
        return 'Leave with Concierge';
    }
  }

  String get badge {
    switch (this) {
      case DropOffPreference.leaveAtDoor:
        return '🚪 Contactless';
      case DropOffPreference.meetAtDoor:
        return '🤝 Hand to Me';
      case DropOffPreference.meetInLobby:
        return '🏢 Lobby';
      case DropOffPreference.leaveWithConcierge:
        return '🛎️ Front Desk';
    }
  }
}

class DeliveryAddress {
  final String id;
  final String label;
  final AddressType type;
  final String streetAddress;
  final String unitOrApt;
  final String city;
  final String? gateCode;
  final DropOffPreference dropOffPreference;
  final bool requirePhotoProof;
  final String instructions;
  final bool isDefault;
  final double latitude;
  final double longitude;

  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.type,
    required this.streetAddress,
    this.unitOrApt = '',
    this.city = 'Metro City',
    this.gateCode,
    this.dropOffPreference = DropOffPreference.leaveAtDoor,
    this.requirePhotoProof = true,
    this.instructions = '',
    this.isDefault = false,
    this.latitude = 37.7749,
    this.longitude = -122.4194,
  });

  String get fullAddress {
    if (unitOrApt.trim().isNotEmpty) {
      return '$unitOrApt, $streetAddress, $city';
    }
    return '$streetAddress, $city';
  }

  DeliveryAddress copyWith({
    String? id,
    String? label,
    AddressType? type,
    String? streetAddress,
    String? unitOrApt,
    String? city,
    String? gateCode,
    DropOffPreference? dropOffPreference,
    bool? requirePhotoProof,
    String? instructions,
    bool? isDefault,
    double? latitude,
    double? longitude,
  }) {
    return DeliveryAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      streetAddress: streetAddress ?? this.streetAddress,
      unitOrApt: unitOrApt ?? this.unitOrApt,
      city: city ?? this.city,
      gateCode: gateCode ?? this.gateCode,
      dropOffPreference: dropOffPreference ?? this.dropOffPreference,
      requirePhotoProof: requirePhotoProof ?? this.requirePhotoProof,
      instructions: instructions ?? this.instructions,
      isDefault: isDefault ?? this.isDefault,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
