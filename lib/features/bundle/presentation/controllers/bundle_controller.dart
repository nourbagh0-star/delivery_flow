import 'dart:async';
import 'package:flutter/material.dart';
import 'package:delivery_flow/features/bundle/data/models/bundle_store.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class BundleController extends ChangeNotifier {
  static final BundleController _instance = BundleController._internal();
  factory BundleController() => _instance;
  static BundleController get instance => _instance;

  BundleController._internal() {
    _stores = BundleStore.sampleStores;
  }

  late List<BundleStore> _stores;
  List<BundleStore> get stores => List.unmodifiable(_stores);

  BundleSession? _session;
  BundleSession? get session => _session;

  Timer? _tickerTimer;

  bool get isBundleAvailable =>
      _session != null && !_session!.isExpired && !_session!.isAddedToRoute;

  bool get isBundleAdded => _session != null && _session!.isAddedToRoute;

  void startBundleSession({
    required String primaryOrderId,
    required String primaryStoreName,
    int durationSeconds = 600,
    bool autoTick = true,
  }) {
    _tickerTimer?.cancel();
    _session = BundleSession(
      primaryOrderId: primaryOrderId,
      primaryStoreName: primaryStoreName,
      secondaryStore: _stores.isNotEmpty ? _stores.first : null,
      bundleExpiresAt: DateTime.now().add(Duration(seconds: durationSeconds)),
    );

    if (autoTick) {
      _tickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_session == null || _session!.isExpired) {
          timer.cancel();
          notifyListeners();
        } else {
          notifyListeners();
        }
      });
    }

    notifyListeners();
  }

  void stopTicker() {
    _tickerTimer?.cancel();
    _tickerTimer = null;
  }

  void selectStore(BundleStore store) {
    if (_session == null) return;
    if (_session!.secondaryStore?.id != store.id) {
      _session!.secondaryStore = store;
      // Clear previous items from different store to maintain single courier detour
      _session!.selectedItems.clear();
      _session!.itemDetails.clear();
      notifyListeners();
    }
  }

  void addItem(BundleItem item) {
    if (_session == null || _session!.isLocked) return;
    final currentQty = _session!.selectedItems[item.id] ?? 0;
    _session!.selectedItems[item.id] = currentQty + 1;
    _session!.itemDetails[item.id] = item;
    notifyListeners();
  }

  void removeItem(BundleItem item) {
    if (_session == null || _session!.isLocked) return;
    final currentQty = _session!.selectedItems[item.id] ?? 0;
    if (currentQty <= 1) {
      _session!.selectedItems.remove(item.id);
      _session!.itemDetails.remove(item.id);
    } else {
      _session!.selectedItems[item.id] = currentQty - 1;
    }
    notifyListeners();
  }

  void setItemQuantity(BundleItem item, int quantity) {
    if (_session == null || _session!.isLocked) return;
    if (quantity <= 0) {
      _session!.selectedItems.remove(item.id);
      _session!.itemDetails.remove(item.id);
    } else {
      _session!.selectedItems[item.id] = quantity;
      _session!.itemDetails[item.id] = item;
    }
    notifyListeners();
  }

  int getItemQuantity(String itemId) {
    if (_session == null) return 0;
    return _session!.selectedItems[itemId] ?? 0;
  }

  bool confirmBundle() {
    if (_session == null || _session!.selectedItems.isEmpty) return false;

    _session!.isLocked = true;
    _session!.isAddedToRoute = true;
    _tickerTimer?.cancel();

    // Trigger rich Heads-Up Push Alert
    NotificationController.instance.pushNotification(
      title: '🎉 Multi-Store Add-On Confirmed!',
      message:
          'Alex Vance will stop by ${_session!.secondaryStore?.name ?? "Corner Store"} (+${_session!.totalItemsCount} items) on the way to you with \$0 Extra Delivery Fee!',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    notifyListeners();
    return true;
  }

  void cancelBundle() {
    if (_session == null) return;
    _session!.isAddedToRoute = false;
    _session!.isLocked = false;
    _session!.selectedItems.clear();
    _session!.itemDetails.clear();
    notifyListeners();
  }

  String get formattedRemainingTime {
    if (_session == null) return '00:00';
    final dur = _session!.remainingDuration;
    final minutes = dur.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = dur.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  int get remainingSeconds {
    if (_session == null) return 0;
    return _session!.remainingDuration.inSeconds;
  }

  void reset() {
    _tickerTimer?.cancel();
    _tickerTimer = null;
    _session = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    super.dispose();
  }
}
