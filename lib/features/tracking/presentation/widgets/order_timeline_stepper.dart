import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/pulse_indicator.dart';
import 'package:delivery_flow/features/tracking/data/models/order_status.dart';

class OrderTimelineStepper extends StatelessWidget {
  final OrderStepStatus currentStatus;

  const OrderTimelineStepper({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    const steps = OrderStepStatus.values;
    final currentIndex = currentStatus.index;

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left indicator column with connecting line
            SizedBox(
              width: 36,
              child: Column(
                children: [
                  _buildStepNode(isCompleted, isCurrent, step),
                  if (!isLast)
                    Container(
                      width: 2.5,
                      height: 38,
                      color: isCompleted
                          ? AppColors.statusSuccess
                          : AppColors.borderLight,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.space12),

            // Step details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          step.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isCurrent
                                ? FontWeight.w700
                                : (isCompleted
                                      ? FontWeight.w600
                                      : FontWeight.w500),
                            color: isCurrent
                                ? AppColors.primary
                                : (isCompleted
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted),
                          ),
                        ),
                        if (isCompleted)
                          const Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.statusSuccess,
                            ),
                          )
                        else if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: AppDimensions.roundedFull,
                            ),
                            child: const Text(
                              'In Progress',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      step.subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStepNode(
    bool isCompleted,
    bool isCurrent,
    OrderStepStatus step,
  ) {
    if (isCompleted) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: AppColors.statusSuccess,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
      );
    }

    if (isCurrent) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        alignment: Alignment.center,
        child: const PulseIndicator(size: 10, color: AppColors.primary),
      );
    }

    // Pending / Upcoming
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.borderLight, width: 2),
      ),
      child: Icon(step.icon, size: 14, color: AppColors.textMuted),
    );
  }
}
