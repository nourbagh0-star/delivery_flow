import 'package:flutter/material.dart';

enum DeliverySpeedTier {
  rush,
  standard,
  ecoSaver,
}

extension DeliverySpeedTierX on DeliverySpeedTier {
  String get label {
    switch (this) {
      case DeliverySpeedTier.rush:
        return 'Direct Rush ⚡';
      case DeliverySpeedTier.standard:
        return 'Standard 🛵';
      case DeliverySpeedTier.ecoSaver:
        return 'Eco-Saver 🌿';
    }
  }

  String get shortName {
    switch (this) {
      case DeliverySpeedTier.rush:
        return 'Priority ⚡';
      case DeliverySpeedTier.standard:
        return 'Standard';
      case DeliverySpeedTier.ecoSaver:
        return 'Eco-Saver';
    }
  }

  String get timeWindow {
    switch (this) {
      case DeliverySpeedTier.rush:
        return '15-20 mins';
      case DeliverySpeedTier.standard:
        return '25-35 mins';
      case DeliverySpeedTier.ecoSaver:
        return '35-45 mins';
    }
  }

  double get priceAdjustment {
    switch (this) {
      case DeliverySpeedTier.rush:
        return 2.49;
      case DeliverySpeedTier.standard:
        return 0.00;
      case DeliverySpeedTier.ecoSaver:
        return -1.50; // $1.50 discount credit
    }
  }

  String get priceLabel {
    switch (this) {
      case DeliverySpeedTier.rush:
        return '+\$2.49';
      case DeliverySpeedTier.standard:
        return 'Included';
      case DeliverySpeedTier.ecoSaver:
        return '-\$1.50';
    }
  }

  double get co2SavedGrams {
    switch (this) {
      case DeliverySpeedTier.rush:
        return 0.0;
      case DeliverySpeedTier.standard:
        return 120.0;
      case DeliverySpeedTier.ecoSaver:
        return 380.0; // Significant emission savings by neighbor route batching
    }
  }

  String get description {
    switch (this) {
      case DeliverySpeedTier.rush:
        return 'Dedicated courier directly to you with zero detours';
      case DeliverySpeedTier.standard:
        return 'Direct neighborhood route with optimal ETA';
      case DeliverySpeedTier.ecoSaver:
        return 'Batched with nearby neighbor orders to cut carbon emissions';
    }
  }

  IconData get icon {
    switch (this) {
      case DeliverySpeedTier.rush:
        return Icons.electric_bolt_rounded;
      case DeliverySpeedTier.standard:
        return Icons.moped_rounded;
      case DeliverySpeedTier.ecoSaver:
        return Icons.eco_rounded;
    }
  }
}

enum CourierVehicleType {
  eBike,
  electricVehicle,
  eScooter,
  hybrid,
  standard,
}

extension CourierVehicleTypeX on CourierVehicleType {
  String get label {
    switch (this) {
      case CourierVehicleType.eBike:
        return 'Electric Cargo Bike';
      case CourierVehicleType.electricVehicle:
        return 'Electric Vehicle (EV)';
      case CourierVehicleType.eScooter:
        return 'E-Scooter';
      case CourierVehicleType.hybrid:
        return 'Hybrid Vehicle';
      case CourierVehicleType.standard:
        return 'Standard Vehicle';
    }
  }

  String get emoji {
    switch (this) {
      case CourierVehicleType.eBike:
        return '🚲';
      case CourierVehicleType.electricVehicle:
        return '⚡🚗';
      case CourierVehicleType.eScooter:
        return '🛴';
      case CourierVehicleType.hybrid:
        return '🌱';
      case CourierVehicleType.standard:
        return '🚗';
    }
  }

  String get badgeText {
    switch (this) {
      case CourierVehicleType.eBike:
        return 'Zero Emission E-Bike 🚲';
      case CourierVehicleType.electricVehicle:
        return '100% Electric EV ⚡';
      case CourierVehicleType.eScooter:
        return 'Low-Emission E-Scooter 🛴';
      case CourierVehicleType.hybrid:
        return 'Hybrid Vehicle 🌱';
      case CourierVehicleType.standard:
        return 'Courier Vehicle 🚗';
    }
  }

  bool get isZeroEmission =>
      this == CourierVehicleType.eBike ||
      this == CourierVehicleType.electricVehicle ||
      this == CourierVehicleType.eScooter;
}

class UserEcoProfile {
  final int totalOrdersCount;
  final int ecoOrdersCount;
  final double totalCo2SavedGrams;
  final int treesPlantedCount;

  const UserEcoProfile({
    this.totalOrdersCount = 14,
    this.ecoOrdersCount = 9,
    this.totalCo2SavedGrams = 3420.0,
    this.treesPlantedCount = 1,
  });

  String get badgeRank {
    if (totalCo2SavedGrams >= 10000) return 'Forest Guardian 🌲';
    if (totalCo2SavedGrams >= 4000) return 'Eco Champion 🌿';
    if (totalCo2SavedGrams >= 1500) return 'Green Sprout 🌱';
    return 'Eco Seedling 🌰';
  }

  double get kgCo2Saved => totalCo2SavedGrams / 1000.0;

  UserEcoProfile copyWith({
    int? totalOrdersCount,
    int? ecoOrdersCount,
    double? totalCo2SavedGrams,
    int? treesPlantedCount,
  }) {
    return UserEcoProfile(
      totalOrdersCount: totalOrdersCount ?? this.totalOrdersCount,
      ecoOrdersCount: ecoOrdersCount ?? this.ecoOrdersCount,
      totalCo2SavedGrams: totalCo2SavedGrams ?? this.totalCo2SavedGrams,
      treesPlantedCount: treesPlantedCount ?? this.treesPlantedCount,
    );
  }
}
