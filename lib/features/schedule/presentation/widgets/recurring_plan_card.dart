import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/features/schedule/data/models/meal_subscription.dart';
import 'package:delivery_flow/features/schedule/presentation/controllers/schedule_controller.dart';

class RecurringPlanCard extends StatelessWidget {
  final MealSubscriptionPlan plan;

  const RecurringPlanCard({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppDimensions.roundedLarge,
        border: Border.all(
          color: plan.isActive
              ? const Color(0xFFCE93D8)
              : AppColors.borderLight,
          width: plan.isActive ? 1.5 : 1.0,
        ),
        boxShadow: AppDimensions.cardShadow,
      ),
      padding: const EdgeInsets.all(AppDimensions.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E5F5),
                  borderRadius: AppDimensions.roundedMedium,
                ),
                alignment: Alignment.center,
                child: Text(plan.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${plan.restaurantName} • \$${plan.pricePerDelivery.toStringAsFixed(2)} / meal',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: plan.isActive,
                activeTrackColor: const Color(0xFF7B1FA2),
                onChanged: (_) =>
                    ScheduleController.instance.toggleSubscription(plan.id),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            plan.description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 12),

          // Days of week pills and savings badge
          Row(
            children: [
              Wrap(
                spacing: 4,
                children: plan.daysOfWeek.map((day) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: plan.isActive
                          ? const Color(0xFFF3E5F5)
                          : AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: plan.isActive
                            ? const Color(0xFFCE93D8)
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: plan.isActive
                            ? const Color(0xFF7B1FA2)
                            : AppColors.textMuted,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.statusSuccess.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Save ${plan.savingsPercent}%',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.statusSuccess,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                plan.timeSlot,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
