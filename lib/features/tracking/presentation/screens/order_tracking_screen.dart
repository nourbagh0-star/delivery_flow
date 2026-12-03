import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/core/widgets/pulse_indicator.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/tracking/data/models/order_status.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/delivery_map_mock.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/driver_card.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_timeline_stepper.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_items_summary.dart';
import 'package:delivery_flow/features/tracking/presentation/screens/courier_chat_screen.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_review_sheet.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/order_help_sheet.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/bundle/presentation/widgets/multi_store_addon_card.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/safedrop_status_card.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/eco_courier_badge.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late DeliveryOrder _order;

  @override
  void initState() {
    super.initState();
    _order = DeliveryOrder.sampleActiveOrder;
    if (BundleController.instance.session == null) {
      BundleController.instance.startBundleSession(
        primaryOrderId: _order.id,
        primaryStoreName: _order.restaurantName,
      );
    }
  }

  @override
  void dispose() {
    BundleController.instance.stopTicker();
    RouteTelemetryController.instance.pauseSimulation();
    super.dispose();
  }

  void _cycleNextStatus() {
    setState(() {
      final nextIndex =
          (_order.currentStatus.index + 1) % OrderStepStatus.values.length;
      final newStatus = OrderStepStatus.values[nextIndex];
      _order = DeliveryOrder(
        id: _order.id,
        restaurantName: _order.restaurantName,
        restaurantAddress: _order.restaurantAddress,
        destinationAddress: _order.destinationAddress,
        deliveryNotes: _order.deliveryNotes,
        orderTime: _order.orderTime,
        estimatedMinutes: newStatus == OrderStepStatus.delivered ? 0 : 12,
        currentStatus: newStatus,
        courier: _order.courier,
        items: _order.items,
        deliveryFee: _order.deliveryFee,
        serviceFee: _order.serviceFee,
        tip: _order.tip,
      );

      // Sync map telemetry progress with order status
      switch (newStatus) {
        case OrderStepStatus.placed:
        case OrderStepStatus.confirmed:
          RouteTelemetryController.instance.setProgress(0.0);
          break;
        case OrderStepStatus.preparing:
          RouteTelemetryController.instance.setProgress(0.15);
          break;
        case OrderStepStatus.onTheWay:
          RouteTelemetryController.instance.setProgress(0.65);
          break;
        case OrderStepStatus.delivered:
          RouteTelemetryController.instance.setProgress(1.0);
          SafeDropController.instance.simulateCourierDropOff(
            orderId: _order.id,
          );
          break;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Simulated Status Updated: ${_order.currentStatus.title}',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }

  void _showDriverCallDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLarge),
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk_rounded, color: AppColors.statusSuccess),
            SizedBox(width: 8),
            Text('Call Courier'),
          ],
        ),
        content: Text(
          'Calling ${_order.courier.name} at ${_order.courier.phone}...',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusSuccess,
              minimumSize: const Size(90, 40),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Dial'),
          ),
        ],
      ),
    );
  }

  void _openCourierChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourierChatScreen(
          courier: _order.courier,
          eta: '${_order.estimatedMinutes} mins',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Stylized GPS Map View Background
          DeliveryMapMock(
            height: 380,
            onRecenter: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recycled view centered on courier'),
                ),
              );
            },
          ),

          // 2. Interactive Draggable Content Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.62,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: AppDimensions.elevatedShadow,
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.space20,
                  ),
                  children: [
                    // Sheet Grab Handle
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 12, bottom: 16),
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.borderLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // ETA Header Banner
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _order.currentStatus ==
                                        OrderStepStatus.delivered
                                    ? 'Order Delivered'
                                    : 'Estimated Arrival',
                                style: AppTypography.bodyMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _order.currentStatus ==
                                        OrderStepStatus.delivered
                                    ? 'Delivered at 7:45 PM'
                                    : '${_order.estimatedMinutes - 2}-${_order.estimatedMinutes + 5} mins',
                                style: AppTypography.displayMedium.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Simulate Next State Badge
                        ActionChip(
                          avatar: const Icon(
                            Icons.bolt_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Simulate Next',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          backgroundColor: AppColors.textPrimary,
                          onPressed: _cycleNextStatus,
                        ),
                      ],
                    ),

                    const SizedBox(height: AppDimensions.space16),

                    if (_order.currentStatus == OrderStepStatus.delivered) ...[
                      AppCard(
                        backgroundColor: const Color(0xFFFFF7ED),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'How was your order?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Rate the food & driver to earn rewards',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size(72, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: () =>
                                  OrderReviewSheet.show(context, order: _order),
                              child: const Text(
                                'Review',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.space16),
                    ],

                    // Courier Info Card
                    DriverCard(
                      courier: _order.courier,
                      onCall: _showDriverCallDialog,
                      onChat: _openCourierChat,
                    ),

                    const SizedBox(height: AppDimensions.space16),

                    // Delivery Timeline Stepper Card
                    AppCard(
                      padding: const EdgeInsets.all(AppDimensions.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              PulseIndicator(size: 8, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text(
                                'Live Status Tracker',
                                style: AppTypography.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.space16),
                          OrderTimelineStepper(
                            currentStatus: _order.currentStatus,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.space16),

                    // SafeDrop Delivery Verification Card
                    SafeDropStatusCard(
                      isDelivered:
                          _order.currentStatus == OrderStepStatus.delivered,
                      orderId: _order.id,
                    ),

                    // Multi-Store Add-On DoubleDash Card (when not delivered)
                    if (_order.currentStatus != OrderStepStatus.delivered) ...[
                      const MultiStoreAddOnCard(),
                      const SizedBox(height: AppDimensions.space16),
                    ],

                    // Eco-Smart Courier Fleet Dispatch Badge
                    const EcoCourierBadge(),

                    const SizedBox(height: AppDimensions.space16),

                    // Delivery Address Card
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Delivery Location',
                                style: AppTypography.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _order.destinationAddress,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _order.deliveryNotes,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.space16),

                    // Order Items & Pricing Card
                    OrderItemsSummary(order: _order),

                    const SizedBox(height: AppDimensions.space24),

                    // Need Help / Support button
                    AppButton(
                      label: 'Need Help with your Order?',
                      variant: ButtonVariant.outline,
                      icon: const Icon(Icons.help_outline_rounded, size: 18),
                      onPressed: () {
                        OrderHelpSheet.show(
                          context,
                          order: _order,
                          onOrderCancelled: () {
                            setState(() {
                              _order = DeliveryOrder(
                                id: _order.id,
                                restaurantName: _order.restaurantName,
                                restaurantAddress: _order.restaurantAddress,
                                destinationAddress: _order.destinationAddress,
                                deliveryNotes: _order.deliveryNotes,
                                orderTime: _order.orderTime,
                                estimatedMinutes: 0,
                                currentStatus: OrderStepStatus.placed,
                                courier: _order.courier,
                                items: _order.items,
                                deliveryFee: _order.deliveryFee,
                                serviceFee: _order.serviceFee,
                              );
                            });
                          },
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.space40),
                  ],
                ),
              );
            },
          ),

          // 3. Top Floating App Bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: AppDimensions.space16,
            right: AppDimensions.space16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circularIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () {},
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: AppDimensions.roundedFull,
                    boxShadow: AppDimensions.cardShadow,
                  ),
                  child: Text(
                    _order.id,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _circularIconButton(
                  icon: Icons.share_outlined,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tracking link copied to clipboard!'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circularIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        shape: BoxShape.circle,
        boxShadow: AppDimensions.cardShadow,
      ),
      child: IconButton(
        icon: Icon(icon, size: 18, color: AppColors.textPrimary),
        onPressed: onTap,
      ),
    );
  }
}
