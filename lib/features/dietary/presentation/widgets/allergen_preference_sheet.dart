import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/dietary/data/models/dietary_profile.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';

class AllergenPreferenceSheet extends StatefulWidget {
  const AllergenPreferenceSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AllergenPreferenceSheet(),
    );
  }

  @override
  State<AllergenPreferenceSheet> createState() =>
      _AllergenPreferenceSheetState();
}

class _AllergenPreferenceSheetState extends State<AllergenPreferenceSheet> {
  final DietaryController _controller = DietaryController.instance;

  late Set<AllergenType> _selectedAllergens;
  late Set<DietaryTag> _selectedTags;
  late bool _strictSanitization;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _selectedAllergens = Set<AllergenType>.from(_controller.activeAllergens);
    _selectedTags = Set<DietaryTag>.from(_controller.activeDietaryTags);
    _strictSanitization = _controller.strictSanitizationNotice;
    _notesController = TextEditingController(
      text: _controller.customAllergyNotes ?? '',
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    _controller.updateProfile(
      UserDietaryProfile(
        allergens: _selectedAllergens,
        dietaryTags: _selectedTags,
        strictSanitizationNotice: _strictSanitization,
        customAllergyNotes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dietary guardrails updated'),
        backgroundColor: AppColors.statusSuccess,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
              width: 40,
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space20,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dietary Guardrails',
                          style: AppTypography.titleLarge,
                        ),
                        Text(
                          'Safety filters & kitchen alert notes',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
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
              padding: EdgeInsets.fromLTRB(
                AppDimensions.space20,
                0,
                AppDimensions.space20,
                bottomInset + AppDimensions.space20,
              ),
              children: [
                // Info Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: AppDimensions.roundedMedium,
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: Color(0xFF16A34A),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'We actively scan cart items and menu recipes against your declared sensitivities to keep every meal safe.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF15803D),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Allergens Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Declared Allergens',
                      style: AppTypography.titleSmall,
                    ),
                    if (_selectedAllergens.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _selectedAllergens.clear()),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Critical warnings will trigger if any menu ingredient conflicts.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AllergenType.values.map((allergen) {
                    final isSelected = _selectedAllergens.contains(allergen);
                    return FilterChip(
                      selected: isSelected,
                      label: Text(allergen.chipText),
                      selectedColor: const Color(0xFFFFEBEE),
                      checkmarkColor: AppColors.statusError,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.statusError
                            : AppColors.textPrimary,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.statusError
                            : AppColors.borderLight,
                      ),
                      backgroundColor: AppColors.surfaceLight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAllergens.add(allergen);
                          } else {
                            _selectedAllergens.remove(allergen);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Dietary Preferences Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Lifestyle & Dietary Tags',
                      style: AppTypography.titleSmall,
                    ),
                    if (_selectedTags.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _selectedTags.clear()),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Preference warnings and automated substitute recommendations.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DietaryTag.values.map((tag) {
                    final isSelected = _selectedTags.contains(tag);
                    return FilterChip(
                      selected: isSelected,
                      label: Text(tag.chipText),
                      selectedColor: AppColors.primaryLight,
                      checkmarkColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.borderLight,
                      ),
                      backgroundColor: AppColors.surfaceLight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Kitchen Sanitization Notice Switch
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.cleaning_services_rounded,
                          color: Color(0xFFD97706),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Strict Cross-Contamination Alert',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Request chefs sanitize cutting boards and utensils',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _strictSanitization,
                        activeTrackColor: AppColors.primary,
                        onChanged: (val) =>
                            setState(() => _strictSanitization = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Custom Note Field
                const Text(
                  'Custom Chef Instructions (Optional)',
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText:
                        'e.g., Severe airborne peanut allergy, carry EpiPen...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(
                        color: AppColors.borderLight,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppDimensions.roundedMedium,
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Pinned Bottom Save Button
          Container(
            padding: EdgeInsets.fromLTRB(
              AppDimensions.space20,
              12,
              AppDimensions.space20,
              bottomInset + 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: AppButton(
              label: 'Save Dietary Guardrails',
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}
