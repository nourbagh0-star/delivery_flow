import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/features/eco_dispatch/data/models/eco_delivery_tier.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';

class DeliverySpeedTierSelector extends StatelessWidget {
  final ValueChanged<DeliverySpeedTier>? onTierChanged;

  const DeliverySpeedTierSelector({super.key, this.onTierChanged});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoDispatchController.instance,
      builder: (context, _) {
        final currentTier = EcoDispatchController.instance.selectedTier;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Delivery Priority & Speed',
                  style: AppTypography.titleMedium,
                ),
                if (currentTier == DeliverySpeedTier.ecoSaver)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          size: 12,
                          color: Color(0xFF16A34A),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Eco Active',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // 3-Card Row
            Row(
              children: [
                Expanded(
                  child: _buildTierCard(
                    tier: DeliverySpeedTier.rush,
                    isSelected: currentTier == DeliverySpeedTier.rush,
                    onTap: () {
                      EcoDispatchController.instance.selectTier(
                        DeliverySpeedTier.rush,
                      );
                      onTierChanged?.call(DeliverySpeedTier.rush);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTierCard(
                    tier: DeliverySpeedTier.standard,
                    isSelected: currentTier == DeliverySpeedTier.standard,
                    onTap: () {
                      EcoDispatchController.instance.selectTier(
                        DeliverySpeedTier.standard,
                      );
                      onTierChanged?.call(DeliverySpeedTier.standard);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTierCard(
                    tier: DeliverySpeedTier.ecoSaver,
                    isSelected: currentTier == DeliverySpeedTier.ecoSaver,
                    onTap: () {
                      EcoDispatchController.instance.selectTier(
                        DeliverySpeedTier.ecoSaver,
                      );
                      onTierChanged?.call(DeliverySpeedTier.ecoSaver);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Dynamic Contextual Explanation Banner
            _buildExplanationBanner(currentTier),
          ],
        );
      },
    );
  }

  Widget _buildTierCard({
    required DeliverySpeedTier tier,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    Color selectedBorder;
    Color selectedBg;
    Color iconColor;

    switch (tier) {
      case DeliverySpeedTier.rush:
        selectedBorder = const Color(0xFFF59E0B);
        selectedBg = const Color(0xFFFFFBEB);
        iconColor = const Color(0xFFD97706);
        break;
      case DeliverySpeedTier.standard:
        selectedBorder = AppColors.primary;
        selectedBg = AppColors.primaryLight.withValues(alpha: 0.35);
        iconColor = AppColors.primary;
        break;
      case DeliverySpeedTier.ecoSaver:
        selectedBorder = const Color(0xFF10B981);
        selectedBg = const Color(0xFFECFDF5);
        iconColor = const Color(0xFF059669);
        break;
    }

    return InkWell(
      borderRadius: AppDimensions.roundedMedium,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.white,
          borderRadius: AppDimensions.roundedMedium,
          border: Border.all(
            color: isSelected ? selectedBorder : AppColors.borderLight,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: selectedBorder.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(tier.icon, size: 22, color: iconColor),
            const SizedBox(height: 6),
            Text(
              tier.shortName,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tier.timeWindow,
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: tier == DeliverySpeedTier.ecoSaver
                    ? const Color(0xFFD1FAE5)
                    : (tier == DeliverySpeedTier.rush
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFF3F4F6)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tier.priceLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: tier == DeliverySpeedTier.ecoSaver
                      ? const Color(0xFF047857)
                      : (tier == DeliverySpeedTier.rush
                            ? const Color(0xFFB45309)
                            : AppColors.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanationBanner(DeliverySpeedTier tier) {
    if (tier == DeliverySpeedTier.ecoSaver) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.energy_savings_leaf_rounded,
              color: Color(0xFF059669),
              size: 18,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Neighbor Batching: Your order pairs with nearby deliveries. Save \$1.50 and reduce ~380g of carbon emissions! 🌱',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF065F46),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (tier == DeliverySpeedTier.rush) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: const Row(
          children: [
            Icon(Icons.bolt_rounded, color: Color(0xFFD97706), size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Rush Priority: Dedicated courier routed straight to your door with zero intermediate stops or detours. ⚡',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF92400E),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}
