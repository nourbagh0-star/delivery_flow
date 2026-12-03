import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';
import 'package:delivery_flow/features/schedule/presentation/widgets/scheduled_order_card.dart';
import 'package:delivery_flow/features/schedule/presentation/widgets/recurring_plan_card.dart';

class ScheduledDeliveriesHubScreen extends StatefulWidget {
  const ScheduledDeliveriesHubScreen({super.key});

  @override
  State<ScheduledDeliveriesHubScreen> createState() =>
      _ScheduledDeliveriesHubScreenState();
}

class _ScheduledDeliveriesHubScreenState
    extends State<ScheduledDeliveriesHubScreen> {
  final ScheduleController _controller = ScheduleController.instance;
  int _selectedTabIndex = 0; // 0: Upcoming, 1: Recurring Plans, 2: All
  int _selectedDayIndex = 0; // 0 to 6 days

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onUpdate);
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = _controller.upcomingOrders;
    final recurring = _controller.recurringOrders;
    final subscriptions = _controller.subscriptions;
    final all = _controller.scheduledOrders;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Scheduled & Subscriptions',
          style: AppTypography.titleLarge,
        ),
        backgroundColor: AppColors.surfaceLight,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Schedule',
            onPressed: () {
              _controller.reset();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Schedules reset to defaults')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Horizontal 7-Day Mini Calendar Strip
          Container(
            color: AppColors.surfaceLight,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Delivery Calendar',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${upcoming.length} upcoming deliveries',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(7, (i) {
                      final date = DateTime.now().add(Duration(days: i));
                      final dayNames = [
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat',
                        'Sun',
                      ];
                      final dayName = dayNames[date.weekday - 1];
                      final isSelected = _selectedDayIndex == i;

                      // Check if any order is scheduled for this date
                      final hasOrder = all.any(
                        (o) =>
                            o.scheduledDate.year == date.year &&
                            o.scheduledDate.month == date.month &&
                            o.scheduledDate.day == date.day,
                      );

                      return GestureDetector(
                        onTap: () => setState(() => _selectedDayIndex = i),
                        child: Container(
                          width: 50,
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.backgroundLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.borderLight,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                dayName,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white70
                                      : AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${date.day}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasOrder
                                      ? (isSelected
                                            ? Colors.white
                                            : AppColors.primary)
                                      : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 2. Segmented Filter Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: AppDimensions.roundedMedium,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  _buildTabButton(0, 'Upcoming (${upcoming.length})'),
                  _buildTabButton(1, 'Plans (${subscriptions.length})'),
                  _buildTabButton(2, 'All (${all.length})'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 3. Tab Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (_selectedTabIndex == 0) ...[
                  if (upcoming.isEmpty)
                    _buildEmptyState('No upcoming deliveries scheduled')
                  else
                    ...upcoming.map((o) => ScheduledOrderCard(order: o)),
                ] else if (_selectedTabIndex == 1) ...[
                  // Recurring Meal Subscription Plans
                  ...subscriptions.map((plan) => RecurringPlanCard(plan: plan)),

                  const SizedBox(height: 8),

                  if (recurring.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'Active Recurring Orders',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    ...recurring.map((o) => ScheduledOrderCard(order: o)),
                  ],
                ] else ...[
                  if (all.isEmpty)
                    _buildEmptyState('No scheduled orders found')
                  else
                    ...all.map((o) => ScheduledOrderCard(order: o)),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSel = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSel ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
              color: isSel ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_rounded,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Schedule hot meals in advance or set up weekly auto-delivery.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
