import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../controllers/flavor_engine_controller.dart';
import '../../data/models/taste_profile.dart';

class ContextualTimeBanner extends StatelessWidget {
  const ContextualTimeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: FlavorEngineController.instance,
      builder: (context, _) {
        final currentContext = FlavorEngineController.instance.currentContextTime;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: AppDimensions.roundedMedium,
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(currentContext.icon, color: Colors.amber, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        currentContext.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  PopupMenuButton<MealContextTime>(
                    icon: const Icon(Icons.tune_rounded, color: Colors.white70, size: 18),
                    tooltip: 'Change Time Context',
                    onSelected: (val) {
                      FlavorEngineController.instance.setContextTime(val);
                    },
                    itemBuilder: (ctx) => MealContextTime.values.map((time) {
                      return PopupMenuItem(
                        value: time,
                        child: Row(
                          children: [
                            Icon(time.icon, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                time.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                currentContext.subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
              ),
            ],
          ),
        );
      },
    );
  }
}
