import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/features/schedule/data/models/scheduled_order.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';

class ScheduledOrderCard extends StatelessWidget {
  final ScheduledOrder order;

  const ScheduledOrderCard({super.key, required this.order});

  void _showRescheduleDialog(BuildContext context) {
    int selectedDayOffset = 1;
    String selectedSlot = '12:30 PM - 1:00 PM';
    final slots = [
      '12:00 PM - 12:30 PM',
      '12:30 PM - 1:00 PM',
      '1:00 PM - 1:30 PM',
      '6:30 PM - 7:00 PM',
      '7:30 PM - 8:00 PM',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
                    width: 40,
                    height: 4,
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
                    Text(
                      'Reschedule ${order.restaurantName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Choose Date',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Tomorrow'),
                      selected: selectedDayOffset == 1,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selectedDayOffset == 1
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setModalState(() => selectedDayOffset = 1),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('In 2 Days'),
                      selected: selectedDayOffset == 2,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selectedDayOffset == 2
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setModalState(() => selectedDayOffset = 2),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('In 3 Days'),
                      selected: selectedDayOffset == 3,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: selectedDayOffset == 3
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setModalState(() => selectedDayOffset = 3),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose Time Slot',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((s) {
                    final isSel = selectedSlot == s;
                    return ChoiceChip(
                      label: Text(s),
                      selected: isSel,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (_) => setModalState(() => selectedSlot = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedMedium,
                      ),
                    ),
                    onPressed: () {
                      final newDate = DateTime.now().add(
                        Duration(days: selectedDayOffset),
                      );
                      ScheduleController.instance.rescheduleOrder(
                        order.id,
                        newDate,
                        selectedSlot,
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Order rescheduled to $selectedSlot'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      'Confirm Reschedule',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = order.status;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppDimensions.roundedLarge,
        border: Border.all(
          color: order.isRecurring
              ? const Color(0xFFCE93D8)
              : (status == ScheduledOrderStatus.active
                    ? AppColors.statusSuccess.withValues(alpha: 0.5)
                    : AppColors.borderLight),
        ),
        boxShadow: AppDimensions.cardShadow,
      ),
      padding: const EdgeInsets.all(AppDimensions.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Timing & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(status.icon, size: 16, color: status.color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.fullScheduleSummary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (order.reminderMinutesBefore > 0)
                            Text(
                              'Reminder: ${order.reminderMinutesBefore}m prior',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: status.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: status.color,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Restaurant & Address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.restaurantName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.destinationAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${order.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Items Chips
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: order.itemNames.map((name) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),

          // Recurring Savings Badge
          if (order.isRecurring) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E5F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.repeat_rounded,
                    size: 14,
                    color: Color(0xFF7B1FA2),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Recurring Plan (${order.recurringDiscountPercent}% Subscriber Discount Applied)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6A1B9A),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Note: ${order.notes}',
              style: const TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: AppColors.textMuted,
              ),
            ),
          ],

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 8),

          // Quick Action Buttons
          Row(
            children: [
              // Reschedule Button
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Reschedule',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                onPressed: () => _showRescheduleDialog(context),
              ),

              // Pause / Resume Button
              if (status == ScheduledOrderStatus.active ||
                  status == ScheduledOrderStatus.scheduled)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(
                    Icons.pause_circle_outline_rounded,
                    size: 15,
                    color: Color(0xFFFFA000),
                  ),
                  label: const Text(
                    'Pause',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFFA000),
                    ),
                  ),
                  onPressed: () =>
                      ScheduleController.instance.pauseOrder(order.id),
                )
              else if (status == ScheduledOrderStatus.paused)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(
                    Icons.play_circle_outline_rounded,
                    size: 15,
                    color: AppColors.statusSuccess,
                  ),
                  label: const Text(
                    'Resume',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.statusSuccess,
                    ),
                  ),
                  onPressed: () =>
                      ScheduleController.instance.resumeOrder(order.id),
                ),

              // Skip This Week (for recurring)
              if (order.isRecurring && status != ScheduledOrderStatus.skipped)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    size: 15,
                    color: Color(0xFF7B1FA2),
                  ),
                  label: const Text(
                    'Skip Week',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7B1FA2),
                    ),
                  ),
                  onPressed: () =>
                      ScheduleController.instance.skipNextDelivery(order.id),
                ),

              const Spacer(),

              // Cancel button
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.statusError,
                ),
                tooltip: 'Cancel Order',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedLarge,
                      ),
                      title: const Text('Cancel Scheduled Order?'),
                      content: Text(
                        'Cancel upcoming delivery from ${order.restaurantName}?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Keep'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.statusError,
                          ),
                          onPressed: () {
                            ScheduleController.instance.cancelOrder(order.id);
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            'Cancel Order',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
