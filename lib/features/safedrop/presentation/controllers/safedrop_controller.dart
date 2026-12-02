import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:delivery_flow/features/safedrop/data/models/safedrop_verification.dart';

class SafeDropController extends ChangeNotifier {
  static final SafeDropController _instance = SafeDropController._internal();
  factory SafeDropController() => _instance;
  static SafeDropController get instance => _instance;

  SafeDropController._internal() {
    _activeSession = _defaultSampleSession();
    _verifications[_activeSession!.orderId] = _activeSession!;
  }

  SafeDropVerification? _activeSession;
  final Map<String, SafeDropVerification> _verifications = {};

  SafeDropVerification get currentSession =>
      _activeSession ?? _defaultSampleSession();

  SafeDropVerification? getSession(String orderId) =>
      _verifications[orderId] ??
      (_activeSession?.orderId == orderId ? _activeSession : null);

  String generatePin() {
    final rand = Random();
    final pin = 1000 + rand.nextInt(9000);
    return pin.toString();
  }

  SafeDropVerification initSession({
    required String orderId,
    DropOffMethod method = DropOffMethod.leaveAtDoor,
    bool requiresPin = false,
    String? gateCode,
    String? customInstructions,
    bool doNotRingBell = true,
    String? courierName,
  }) {
    final pin = generatePin();
    final session = SafeDropVerification(
      orderId: orderId,
      method: method,
      handoverPin: pin,
      requiresPin: requiresPin,
      gateCode: gateCode,
      customInstructions: customInstructions,
      doNotRingBell: doNotRingBell,
      courierName: courierName ?? 'Alex Vance',
      isDelivered: false,
    );

    _activeSession = session;
    _verifications[orderId] = session;
    notifyListeners();
    return session;
  }

  void updatePreferences({
    DropOffMethod? method,
    bool? requiresPin,
    String? gateCode,
    String? customInstructions,
    bool? doNotRingBell,
  }) {
    if (_activeSession == null) return;

    _activeSession = _activeSession!.copyWith(
      method: method,
      requiresPin: requiresPin,
      gateCode: gateCode,
      customInstructions: customInstructions,
      doNotRingBell: doNotRingBell,
    );

    _verifications[_activeSession!.orderId] = _activeSession!;
    notifyListeners();
  }

  bool verifyPin(String orderId, String inputPin) {
    final session = getSession(orderId);
    if (session == null) return false;
    final isMatch = session.handoverPin == inputPin.trim();
    if (isMatch) {
      simulateCourierDropOff(orderId: orderId);
    }
    return isMatch;
  }

  void simulateCourierDropOff({
    required String orderId,
    String? photoProofUrl,
  }) {
    final session = getSession(orderId) ?? currentSession;
    final updated = session.copyWith(
      isDelivered: true,
      dropOffTimestamp: DateTime.now(),
      photoProofUrl: photoProofUrl ?? 'assets/images/safedrop_sample.jpg',
    );

    _activeSession = updated;
    _verifications[orderId] = updated;
    notifyListeners();
  }

  void confirmReceipt(String orderId) {
    final session = getSession(orderId);
    if (session == null) return;

    final updated = session.copyWith(customerConfirmed: true);
    if (_activeSession?.orderId == orderId) {
      _activeSession = updated;
    }
    _verifications[orderId] = updated;
    notifyListeners();
  }

  void reset() {
    _verifications.clear();
    _activeSession = _defaultSampleSession();
    _verifications[_activeSession!.orderId] = _activeSession!;
    notifyListeners();
  }

  SafeDropVerification _defaultSampleSession() {
    return const SafeDropVerification(
      orderId: '#DF-8924',
      method: DropOffMethod.leaveAtDoor,
      handoverPin: '7492',
      requiresPin: false,
      gateCode: '#4012',
      customInstructions: 'Please leave on porch bench. Do not ring doorbell.',
      doNotRingBell: true,
      isDelivered: false,
      courierName: 'Alex Vance',
      courierRating: 4.95,
    );
  }
}
