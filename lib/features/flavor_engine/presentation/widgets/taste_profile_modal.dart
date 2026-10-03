import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/flavor_engine_controller.dart';
import '../../data/models/taste_profile.dart';

class TasteProfileModal extends StatelessWidget {
  const TasteProfileModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TasteProfileModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = FlavorEngineController.instance;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final profile = controller.tasteProfile;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.space20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD97706), size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('AI Taste Profile', style: AppTypography.titleLarge, overflow: TextOverflow.ellipsis),
                                Text(
                                  'Learned flavor preferences & recommendations',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 20),

              // Scrollable Content
              Flexible(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.space20),
                  children: [
                    // Persona Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: AppDimensions.roundedLarge,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2A7C3AED),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  profile.personaTitle,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                              ),
                              Text(
                                '${profile.aiMatchAccuracy.toStringAsFixed(1)}% Match',
                                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Your Palate Profile',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Trained across ${profile.totalOrdersAnalyzed} past deliveries. We prioritize umami richness, savory depths, and crispy textures in your dish suggestions.',
                            style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Spice Tolerance Slider
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.local_fire_department_rounded, color: Color(0xFFEF4444), size: 20),
                                  SizedBox(width: 8),
                                  Text('Spice Tolerance', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                ],
                              ),
                              Text(
                                _getSpiceLabel(profile.spiceTolerance),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFFEF4444)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFFEF4444),
                              inactiveTrackColor: const Color(0xFFFEE2E2),
                              thumbColor: const Color(0xFFDC2626),
                            ),
                            child: Slider(
                              value: profile.spiceTolerance.toDouble(),
                              min: 1,
                              max: 5,
                              divisions: 4,
                              onChanged: (val) {
                                controller.setSpiceTolerance(val.toInt());
                              },
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('1: Mild', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                              Text('3: Medium 🔥', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                              Text('5: Inferno 🔥🔥🔥', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Preferred Flavor Notes
                    const Text('Preferred Flavor Notes', style: AppTypography.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: FlavorNote.values.map((flavor) {
                        final isSelected = profile.preferredFlavors.contains(flavor);
                        return FilterChip(
                          label: Text(flavor.label),
                          selected: isSelected,
                          selectedColor: const Color(0xFFEDE9FE),
                          checkmarkColor: const Color(0xFF7C3AED),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? const Color(0xFF6D28D9) : AppColors.textPrimary,
                          ),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF8B5CF6) : AppColors.borderLight,
                            ),
                          ),
                          onSelected: (_) {
                            controller.toggleFlavorPreference(flavor);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // AI Safety & Allergy Sync Info Tile
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: Color(0xFF16A34A), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Dietary Sync Active: Recommendations automatically exclude dishes containing your configured allergens.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF166534), height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // Pinned Done Button
              Padding(
                padding: const EdgeInsets.all(AppDimensions.space20),
                child: AppButton(
                  label: 'Done',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getSpiceLabel(int level) {
    switch (level) {
      case 1:
        return 'Level 1: Mild';
      case 2:
        return 'Level 2: Gentle Kick';
      case 3:
        return 'Level 3: Medium Spice 🔥';
      case 4:
        return 'Level 4: Hot & Spicy 🔥🔥';
      case 5:
        return 'Level 5: Inferno 🔥🔥🔥';
      default:
        return 'Medium';
    }
  }
}
