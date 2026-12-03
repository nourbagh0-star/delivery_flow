import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/features/safedrop/data/models/safedrop_verification.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';

class DropOffPreferenceSelector extends StatefulWidget {
  const DropOffPreferenceSelector({super.key});

  @override
  State<DropOffPreferenceSelector> createState() =>
      _DropOffPreferenceSelectorState();
}

class _DropOffPreferenceSelectorState extends State<DropOffPreferenceSelector> {
  final SafeDropController _controller = SafeDropController.instance;

  late DropOffMethod _selectedMethod;
  late bool _requiresPin;
  late bool _doNotRingBell;
  late TextEditingController _gateCodeController;
  late TextEditingController _instructionsController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    final session = _controller.currentSession;
    _selectedMethod = session.method;
    _requiresPin = session.requiresPin;
    _doNotRingBell = session.doNotRingBell;
    _gateCodeController = TextEditingController(text: session.gateCode ?? '');
    _instructionsController = TextEditingController(
      text: session.customInstructions ?? '',
    );
  }

  @override
  void dispose() {
    _gateCodeController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _syncState() {
    _controller.updatePreferences(
      method: _selectedMethod,
      requiresPin: _requiresPin,
      doNotRingBell: _doNotRingBell,
      gateCode: _gateCodeController.text.trim().isEmpty
          ? null
          : _gateCodeController.text.trim(),
      customInstructions: _instructionsController.text.trim().isEmpty
          ? null
          : _instructionsController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SafeDrop™ Delivery Options',
                        style: AppTypography.titleMedium,
                      ),
                      Text(
                        'Contactless proof & secure drop-off',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                child: Text(
                  _isExpanded ? 'Collapse' : 'Customize',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Active Summary Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundLight,
              borderRadius: AppDimensions.roundedMedium,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                Icon(_selectedMethod.icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_selectedMethod.label}${_requiresPin ? " • PIN Required" : ""}${_doNotRingBell ? " • Silent Drop" : ""}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (!_isExpanded)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.statusSuccess,
                    size: 16,
                  ),
              ],
            ),
          ),

          if (_isExpanded) ...[
            const SizedBox(height: 16),
            const Text(
              'Drop-Off Location',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            const SizedBox(height: 8),

            // DropOffMethod Cards using collection-for
            for (final method in DropOffMethod.values) _buildMethodCard(method),

            const SizedBox(height: 8),

            // PIN Verification Switch
            Row(
              children: [
                const Icon(
                  Icons.pin_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Require 4-Digit Handover PIN',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Courier must enter your code to complete delivery',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _requiresPin,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() => _requiresPin = val);
                    _syncState();
                  },
                ),
              ],
            ),
            const Divider(height: 20),

            // Silent Drop-Off Switch
            Row(
              children: [
                const Icon(
                  Icons.notifications_off_outlined,
                  size: 20,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Silent Drop-off (Do Not Knock/Ring)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Quiet drop-off for sleeping children or pets',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _doNotRingBell,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() => _doNotRingBell = val);
                    _syncState();
                  },
                ),
              ],
            ),
            const Divider(height: 20),

            // Gate Code & Drop-off Notes TextFields
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _gateCodeController,
                    decoration: InputDecoration(
                      labelText: 'Gate / Entry Code',
                      hintText: '#4012',
                      prefixIcon: const Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    onChanged: (_) => _syncState(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _instructionsController,
                    decoration: InputDecoration(
                      labelText: 'Delivery Notes',
                      hintText: 'Leave on porch bench',
                      prefixIcon: const Icon(Icons.notes_rounded, size: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    onChanged: (_) => _syncState(),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMethodCard(DropOffMethod method) {
    final isSelected = _selectedMethod == method;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          setState(() {
            _selectedMethod = method;
            if (method == DropOffMethod.handToMeWithPin) {
              _requiresPin = true;
            }
          });
          _syncState();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryLight.withValues(alpha: 0.4)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderLight,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                method.icon,
                size: 20,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      method.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected ? AppColors.primary : AppColors.borderLight,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
