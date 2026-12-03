import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/cart/presentation/controllers/cart_controller.dart';
import 'package:delivery_flow/features/dietary/data/models/dietary_profile.dart';
import 'package:delivery_flow/features/dietary/presentation/controllers/dietary_controller.dart';
import 'package:delivery_flow/features/dietary/presentation/widgets/allergen_preference_sheet.dart';

class AllergenSafetyBanner extends StatefulWidget {
  final bool initiallyExpanded;

  const AllergenSafetyBanner({super.key, this.initiallyExpanded = true});

  @override
  State<AllergenSafetyBanner> createState() => _AllergenSafetyBannerState();
}

class _AllergenSafetyBannerState extends State<AllergenSafetyBanner> {
  final DietaryController _dietary = DietaryController.instance;
  final CartController _cart = CartController();

  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _dietary.addListener(_onChanged);
    _cart.addListener(_onChanged);
  }

  @override
  void dispose() {
    _dietary.removeListener(_onChanged);
    _cart.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_dietary.hasGuardrailsActive) {
      return _buildNoGuardrailsCard();
    }

    final conflicts = _dietary.checkCartConflicts(_cart.items);

    if (conflicts.isEmpty) {
      return _buildAllClearCard();
    }

    return _buildConflictWarningCard(conflicts);
  }

  Widget _buildNoGuardrailsCard() {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.health_and_safety_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dietary & Allergen Guardrails',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  'Set allergies to receive automatic safety alerts',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () => AllergenPreferenceSheet.show(context),
            child: const Text(
              'Setup',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllClearCard() {
    final allergens = _dietary.activeAllergens.map((a) => a.label).toList();
    final tags = _dietary.activeDietaryTags.map((t) => t.label).toList();
    final summary = [...allergens, ...tags].join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: AppDimensions.roundedMedium,
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF16A34A),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Allergen Safe • 0 Conflicts',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Color(0xFF15803D),
                  ),
                ),
                Text(
                  'Cart verified against: $summary',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF166534),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
            ),
            onPressed: () => AllergenPreferenceSheet.show(context),
            child: const Text(
              'Edit',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF15803D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConflictWarningCard(List<DietaryConflict> conflicts) {
    final hasCritical = conflicts.any(
      (c) => c.severity == ConflictSeverity.critical,
    );
    final borderColor = hasCritical
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFFCD34D);
    final bgColor = hasCritical
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFFBEB);
    final iconColor = hasCritical
        ? AppColors.statusError
        : const Color(0xFFD97706);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppDimensions.roundedLarge,
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Top Bar
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: iconColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              hasCritical
                                  ? '⚠️ Allergen Warning'
                                  : '⚡ Dietary Alert',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: iconColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: iconColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${conflicts.length} ${conflicts.length == 1 ? "item" : "items"}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Conflicts detected with your profile preferences',
                          style: TextStyle(
                            fontSize: 11,
                            color: iconColor.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _isExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: iconColor,
                      size: 22,
                    ),
                    onPressed: () => setState(() => _isExpanded = !_isExpanded),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),

          if (_isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...conflicts.map(
                    (conflict) => _buildConflictItemRow(conflict),
                  ),
                  const SizedBox(height: 10),

                  // Actions row: One-Tap Copy Kitchen Note & Manage Preferences
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 8,
                            ),
                            side: BorderSide(color: borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: AppColors.textPrimary,
                          ),
                          label: const Text(
                            'Copy Kitchen Note',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          onPressed: () {
                            final note = _dietary.generateChefAllergyNotes(
                              _cart.items,
                            );
                            Clipboard.setData(ClipboardData(text: note));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Chef kitchen allergy notes copied to clipboard!',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 10,
                          ),
                          side: BorderSide(color: borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        label: const Text(
                          'Preferences',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        onPressed: () => AllergenPreferenceSheet.show(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConflictItemRow(DietaryConflict conflict) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  conflict.itemName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  ...conflict.detectedAllergens.map(
                    (a) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        a.chipText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statusError,
                        ),
                      ),
                    ),
                  ),
                  ...conflict.violatedTags.map(
                    (t) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${t.emoji} Not ${t.label}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Suggested Note: ${conflict.suggestedChefNote}',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
          if (conflict.recommendedSubstitutions.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Text(
              '1-Tap Safe Substitutions:',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: conflict.recommendedSubstitutions.take(3).map((sub) {
                return ActionChip(
                  avatar: const Icon(
                    Icons.add_task_rounded,
                    size: 12,
                    color: AppColors.primary,
                  ),
                  label: Text(sub),
                  labelStyle: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                  backgroundColor: AppColors.primaryLight,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onPressed: () {
                    final applied = _dietary.applySafeSubstitution(
                      conflict.itemId,
                      sub,
                    );
                    if (applied) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Applied substitution: "$sub"'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: AppColors.statusSuccess,
                        ),
                      );
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
