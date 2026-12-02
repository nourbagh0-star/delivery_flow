import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:delivery_flow/core/theme/theme_controller.dart';
import 'package:delivery_flow/features/address/presentation/controllers/address_controller.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';
import 'package:delivery_flow/features/group_order/presentation/controllers/group_order_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/refund/presentation/controllers/refund_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';

/// Picked up automatically by `flutter test` for every test in this folder.
///
/// All app controllers are global singletons, so state would otherwise leak
/// from one test into the next. This resets every controller before each test.
/// Per-file setUp blocks still run afterwards and can customise state further.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(resetAllControllers);
  await testMain();
}

void resetAllControllers() {
  ThemeController().reset();
  CartController().reset();
  NotificationController.instance.reset();
  GroupOrderController.instance.reset();
  ReceiptController.instance.reset();
  AddressController.instance.resetForTesting();
  RefundController.instance.resetForTesting();
  SafeDropController.instance.reset();
  DietaryController.instance.reset();
  BundleController.instance.reset();
  EcoDispatchController.instance.reset();
  ScheduleController.instance.reset();
  RouteTelemetryController.instance.reset();
}
