import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';

class TipSelector extends StatelessWidget {
  final double currentTip;
  final ValueChanged<double> onTipSelected;

  const TipSelector({
    super.key,
    required this.currentTip,
    required this.onTipSelected,
  });

  @override
  Widget build(BuildContext context) {
    final presetTips = [0.0, 2.0, 3.50, 5.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.volunteer_activism_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            SizedBox(width: 8),
            Text(
              'Courier Tip',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          '100% of your tip goes directly to your delivery partner.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            ...presetTips.map((tip) {
              final isSelected = (currentTip - tip).abs() < 0.01;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: InkWell(
                    borderRadius: AppDimensions.roundedMedium,
                    onTap: () => onTipSelected(tip),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 10),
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
                        boxShadow: isSelected ? AppDimensions.cardShadow : null,
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tip == 0
                                ? 'None'
                                : '\$${tip.toStringAsFixed(tip.truncateToDouble() == tip ? 0 : 2)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                          if (tip == 3.50) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Liked',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}
