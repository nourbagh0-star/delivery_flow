import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/tracking/data/models/delivery_order.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';

class OrderHelpSheet extends StatelessWidget {
  final DeliveryOrder order;
  final VoidCallback? onOrderCancelled;

  const OrderHelpSheet({super.key, required this.order, this.onOrderCancelled});

  static Future<void> show(
    BuildContext context, {
    required DeliveryOrder order,
    VoidCallback? onOrderCancelled,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          OrderHelpSheet(order: order, onOrderCancelled: onOrderCancelled),
    );
  }

  void _showCancelConfirmation(BuildContext context) {
    int selectedReason = 0;
    final reasons = [
      'Placed order by mistake',
      'Delivery time is taking too long',
      'Need to change delivery address',
      'Ordered wrong menu items',
      'Other reason',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: AppDimensions.roundedLarge,
            ),
            title: const Text('Cancel Order?', style: AppTypography.titleLarge),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Are you sure you want to cancel? 100% of your payment (\$${'48.50'}) will be refunded to your original payment method.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Select reason:', style: AppTypography.titleSmall),
                const SizedBox(height: 8),
                ...List.generate(reasons.length, (index) {
                  return InkWell(
                    onTap: () => setDialogState(() => selectedReason = index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedReason == index
                                    ? AppColors.statusError
                                    : AppColors.borderLight,
                                width: selectedReason == index ? 5 : 2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              reasons[index],
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Keep Order'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.statusError,
                  minimumSize: const Size(120, 40),
                ),
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Close sheet
                  onOrderCancelled?.call();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Order cancelled successfully. Full refund initiated.',
                      ),
                      backgroundColor: AppColors.statusError,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text(
                  'Confirm Cancel',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showUpdateInstructions(BuildContext context) {
    final controller = TextEditingController(text: order.deliveryNotes);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery Instructions',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Update notes for your courier Alex Vance.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 2,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.backgroundLight,
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.roundedMedium,
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Save Instructions',
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Delivery instructions updated!'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(AppDimensions.space20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order Help & Support',
                style: AppTypography.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Order ${order.id} • ${order.restaurantName}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // Option 1: Update notes
          _buildActionTile(
            icon: Icons.edit_note_rounded,
            title: 'Update Delivery Instructions',
            subtitle: 'Change notes or gate codes for courier',
            onTap: () => _showUpdateInstructions(context),
          ),
          const SizedBox(height: 10),

          // Option 2: Live Support Chat
          _buildActionTile(
            icon: Icons.support_agent_rounded,
            title: 'Chat with 24/7 Support',
            subtitle: 'Average wait time: Under 1 minute',
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connected to Priority Customer Care agent'),
                ),
              );
            },
          ),
          const SizedBox(height: 10),

          // Option 3: Report Incident / Refund Portal
          _buildActionTile(
            icon: Icons.receipt_long_rounded,
            title: 'Report Issue & Instant Refund',
            subtitle: 'Missing, cold, or damaged food items',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RefundPortalScreen(orderId: order.id),
                ),
              );
            },
          ),
          const SizedBox(height: 10),

          // Option 4: Cancel Order
          _buildActionTile(
            icon: Icons.cancel_outlined,
            title: 'Cancel Order',
            subtitle: 'Eligible for 100% full refund',
            isDestructive: true,
            onTap: () => _showCancelConfirmation(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDestructive
                  ? const Color(0xFFFEE2E2)
                  : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isDestructive ? AppColors.statusError : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDestructive
                        ? AppColors.statusError
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
