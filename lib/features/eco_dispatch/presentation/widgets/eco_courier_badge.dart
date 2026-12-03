import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/features/eco_dispatch/data/models/eco_delivery_tier.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/widgets/sustainability_impact_sheet.dart';

class EcoCourierBadge extends StatelessWidget {
  const EcoCourierBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoDispatchController.instance,
      builder: (context, _) {
        final controller = EcoDispatchController.instance;
        final tier = controller.selectedTier;
        final vehicle = controller.courierVehicle;

        final isEco = tier == DeliverySpeedTier.ecoSaver;
        final isRush = tier == DeliverySpeedTier.rush;

        final Color bgColor = isEco
            ? const Color(0xFFECFDF5)
            : (isRush ? const Color(0xFFFFFBEB) : const Color(0xFFF0FDF4));
        final Color borderColor = isEco
            ? const Color(0xFFA7F3D0)
            : (isRush ? const Color(0xFFFDE68A) : const Color(0xFFBBF7D0));
        final Color iconColor = isEco
            ? const Color(0xFF059669)
            : (isRush ? const Color(0xFFD97706) : const Color(0xFF16A34A));

        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => SustainabilityImpactSheet.show(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isRush
                        ? Icons.bolt_rounded
                        : Icons.energy_savings_leaf_rounded,
                    color: iconColor,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            isRush
                                ? 'Rush Direct Dispatch'
                                : 'Eco-Smart Dispatch',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: iconColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: borderColor),
                            ),
                            child: Text(
                              vehicle.badgeText,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isRush
                            ? 'Zero intermediate stops • Direct priority route'
                            : (isEco
                                  ? 'Batched with 2 neighbors • ~380g CO2 saved'
                                  : 'Standard delivery route • Green efficiency'),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 10,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
