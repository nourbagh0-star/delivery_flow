import 'package:flutter/foundation.dart';
import 'package:delivery_flow/features/eco_dispatch/data/models/eco_delivery_tier.dart';

class EcoDispatchController extends ChangeNotifier {
  static final EcoDispatchController _instance =
      EcoDispatchController._internal();
  factory EcoDispatchController() => _instance;
  static EcoDispatchController get instance => _instance;

  EcoDispatchController._internal();

  DeliverySpeedTier _selectedTier = DeliverySpeedTier.standard;
  UserEcoProfile _ecoProfile = const UserEcoProfile();
  CourierVehicleType _courierVehicle = CourierVehicleType.eBike;
  int _batchNeighborCount = 2;

  DeliverySpeedTier get selectedTier => _selectedTier;
  UserEcoProfile get ecoProfile => _ecoProfile;
  CourierVehicleType get courierVehicle => _courierVehicle;
  int get batchNeighborCount => _batchNeighborCount;

  double get currentTierAdjustment => _selectedTier.priceAdjustment;
  bool get isEcoSaver => _selectedTier == DeliverySpeedTier.ecoSaver;
  bool get isRush => _selectedTier == DeliverySpeedTier.rush;
  double get co2SavedOnCurrentOrder => _selectedTier.co2SavedGrams;

  void selectTier(DeliverySpeedTier tier) {
    if (_selectedTier != tier) {
      _selectedTier = tier;
      notifyListeners();
    }
  }

  void setCourierVehicle(CourierVehicleType vehicle) {
    _courierVehicle = vehicle;
    notifyListeners();
  }

  void recordCompletedOrder(DeliverySpeedTier tier) {
    final addedGrams = tier.co2SavedGrams;
    final newTotalGrams = _ecoProfile.totalCo2SavedGrams + addedGrams;
    final isEco = tier == DeliverySpeedTier.ecoSaver;

    _ecoProfile = _ecoProfile.copyWith(
      totalOrdersCount: _ecoProfile.totalOrdersCount + 1,
      ecoOrdersCount: _ecoProfile.ecoOrdersCount + (isEco ? 1 : 0),
      totalCo2SavedGrams: newTotalGrams,
      treesPlantedCount: (newTotalGrams / 3000.0).floor(),
    );
    notifyListeners();
  }

  void reset() {
    _selectedTier = DeliverySpeedTier.standard;
    _ecoProfile = const UserEcoProfile();
    _courierVehicle = CourierVehicleType.eBike;
    _batchNeighborCount = 2;
    notifyListeners();
  }
}
