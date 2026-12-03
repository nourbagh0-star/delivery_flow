import 'package:flutter/material.dart';
import 'package:delivery_flow/features/address/data/models/delivery_address.dart';

class AddressController extends ChangeNotifier {
  static final AddressController _instance = AddressController._internal();
  factory AddressController() => _instance;
  static AddressController get instance => _instance;

  AddressController._internal() {
    _initDefaults();
  }

  final List<DeliveryAddress> _addresses = [];
  String _activeAddressId = 'addr-home';

  List<DeliveryAddress> get addresses => List.unmodifiable(_addresses);

  DeliveryAddress get activeAddress {
    try {
      return _addresses.firstWhere((a) => a.id == _activeAddressId);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : _fallbackAddress;
    }
  }

  DeliveryAddress get defaultAddress {
    try {
      return _addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return activeAddress;
    }
  }

  static const DeliveryAddress _fallbackAddress = DeliveryAddress(
    id: 'addr-fallback',
    label: 'Home',
    type: AddressType.home,
    streetAddress: '102 Sunset Boulevard',
    unitOrApt: 'Apt 4B',
    city: 'Metro City',
    dropOffPreference: DropOffPreference.leaveAtDoor,
    instructions: 'Leave at front door',
  );

  void _initDefaults() {
    _addresses.clear();
    _addresses.addAll([
      const DeliveryAddress(
        id: 'addr-home',
        label: 'Home',
        type: AddressType.home,
        streetAddress: '102 Sunset Boulevard',
        unitOrApt: 'Apt 4B',
        city: 'Metro City',
        gateCode: '#4029',
        dropOffPreference: DropOffPreference.leaveAtDoor,
        requirePhotoProof: true,
        instructions:
            'Ring buzzer #402, leave package outside apartment door on mat.',
        isDefault: true,
        latitude: 37.7749,
        longitude: -122.4194,
      ),
      const DeliveryAddress(
        id: 'addr-work',
        label: 'Work Office',
        type: AddressType.work,
        streetAddress: 'Tech Park, Tower B',
        unitOrApt: '14th Floor, Suite 1402',
        city: 'Metro City',
        gateCode: '#8821',
        dropOffPreference: DropOffPreference.meetInLobby,
        requirePhotoProof: false,
        instructions:
            'Call when arriving at security gate. Meet in reception lobby.',
        isDefault: false,
        latitude: 37.7833,
        longitude: -122.4167,
      ),
      const DeliveryAddress(
        id: 'addr-gym',
        label: 'Fitness Club',
        type: AddressType.gym,
        streetAddress: '88 Olympic Way',
        unitOrApt: 'Main Entrance',
        city: 'Metro City',
        dropOffPreference: DropOffPreference.leaveWithConcierge,
        requirePhotoProof: false,
        instructions: 'Leave with front desk staff under name Nour.',
        isDefault: false,
        latitude: 37.7690,
        longitude: -122.4467,
      ),
    ]);
    _activeAddressId = 'addr-home';
  }

  void resetForTesting() {
    _initDefaults();
    notifyListeners();
  }

  void setActiveAddress(String id) {
    if (_addresses.any((a) => a.id == id)) {
      _activeAddressId = id;
      notifyListeners();
    }
  }

  void addAddress(DeliveryAddress address) {
    if (address.isDefault) {
      _unsetDefault();
    }
    _addresses.add(address);
    if (_addresses.length == 1 || address.isDefault) {
      _activeAddressId = address.id;
    }
    notifyListeners();
  }

  void updateAddress(DeliveryAddress updated) {
    final index = _addresses.indexWhere((a) => a.id == updated.id);
    if (index != -1) {
      if (updated.isDefault) {
        _unsetDefault();
      }
      _addresses[index] = updated;
      notifyListeners();
    }
  }

  void deleteAddress(String id) {
    _addresses.removeWhere((a) => a.id == id);
    if (_activeAddressId == id && _addresses.isNotEmpty) {
      _activeAddressId = _addresses.first.id;
    }
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    _unsetDefault();
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index != -1) {
      _addresses[index] = _addresses[index].copyWith(isDefault: true);
      _activeAddressId = id;
      notifyListeners();
    }
  }

  void _unsetDefault() {
    for (int i = 0; i < _addresses.length; i++) {
      if (_addresses[i].isDefault) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
  }
}
