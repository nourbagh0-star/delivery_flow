import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:delivery_flow/features/notifications/data/models/app_notification.dart';

class CourierTipSheet extends StatefulWidget {
  final String orderId;
  final String courierName;

  const CourierTipSheet({
    super.key,
    required this.orderId,
    required this.courierName,
  });

  @override
  State<CourierTipSheet> createState() => _CourierTipSheetState();
}

class _CourierTipSheetState extends State<CourierTipSheet> {
  double _selectedTip = 3.00;
  final List<double> _tipOptions = [1.00, 2.00, 3.00, 5.00];
  final List<String> _compliments = [
    '⚡ Super Fast Delivery',
    '🍲 Kept Food Hot & Fresh',
    '🌟 Friendly & Polite',
    '📍 Followed Door Instructions',
    '🛡️ Handled with Care',
  ];
  final Set<String> _selectedCompliments = {
    '⚡ Super Fast Delivery',
    '🌟 Friendly & Polite',
  };

  void _submitExtraTip() {
    ReceiptController.instance.addExtraTip(
      widget.orderId,
      _selectedTip,
      _selectedCompliments.toList(),
    );

    NotificationController.instance.pushNotification(
      title: 'Extra Tip Sent! ❤️',
      message:
          'You tipped ${widget.courierName} an extra \$${_selectedTip.toStringAsFixed(2)}. They appreciate it!',
      category: NotificationCategory.order,
      showHeadsUp: true,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sent \$${_selectedTip.toStringAsFixed(2)} tip to ${widget.courierName}!',
        ),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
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
      padding: const EdgeInsets.all(AppDimensions.space24),
      child: SafeArea(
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

            // Courier Avatar & Header
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primaryLight,
                  child: const Icon(
                    Icons.two_wheeler_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tip & Compliment ${widget.courierName}',
                        style: AppTypography.titleMedium,
                      ),
                      const Text(
                        '100% of your tip goes directly to the courier.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Tip Option Buttons
            const Text(
              'Add Extra Tip Amount',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Row(
              children: _tipOptions.map((amount) {
                final isSelected = _selectedTip == amount;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: InkWell(
                      onTap: () => setState(() => _selectedTip = amount),
                      borderRadius: AppDimensions.roundedMedium,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surfaceLight,
                          borderRadius: AppDimensions.roundedMedium,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.borderLight,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '+\$${amount.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Compliment Chips
            const Text(
              'Leave a Courier Compliment',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _compliments.map((comp) {
                final isSelected = _selectedCompliments.contains(comp);
                return FilterChip(
                  label: Text(comp),
                  selected: isSelected,
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceLight,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                  ),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedCompliments.add(comp);
                      } else {
                        _selectedCompliments.remove(comp);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Submit Button
            AppButton(
              label:
                  'Send +\$${_selectedTip.toStringAsFixed(2)} Tip & Compliments',
              icon: const Icon(Icons.favorite_rounded, size: 18),
              onPressed: _submitExtraTip,
            ),
          ],
        ),
      ),
    );
  }
}
