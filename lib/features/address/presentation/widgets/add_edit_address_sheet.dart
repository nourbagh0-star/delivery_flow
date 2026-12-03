import 'dart:math';
import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/address/data/models/delivery_address.dart';
import 'package:delivery_flow/features/address/presentation/controllers/address_controller.dart';

class AddEditAddressSheet extends StatefulWidget {
  final DeliveryAddress? initialAddress;

  const AddEditAddressSheet({super.key, this.initialAddress});

  static Future<void> show(
    BuildContext context, {
    DeliveryAddress? initialAddress,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddEditAddressSheet(initialAddress: initialAddress),
    );
  }

  @override
  State<AddEditAddressSheet> createState() => _AddEditAddressSheetState();
}

class _AddEditAddressSheetState extends State<AddEditAddressSheet> {
  late AddressType _selectedType;
  late TextEditingController _labelController;
  late TextEditingController _streetController;
  late TextEditingController _unitController;
  late TextEditingController _gateCodeController;
  late TextEditingController _instructionsController;
  late DropOffPreference _selectedPreference;
  late bool _requirePhotoProof;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    final addr = widget.initialAddress;
    _selectedType = addr?.type ?? AddressType.home;
    _labelController = TextEditingController(
      text: addr?.label ?? _selectedType.label,
    );
    _streetController = TextEditingController(text: addr?.streetAddress ?? '');
    _unitController = TextEditingController(text: addr?.unitOrApt ?? '');
    _gateCodeController = TextEditingController(text: addr?.gateCode ?? '');
    _instructionsController = TextEditingController(
      text: addr?.instructions ?? '',
    );
    _selectedPreference =
        addr?.dropOffPreference ?? DropOffPreference.leaveAtDoor;
    _requirePhotoProof = addr?.requirePhotoProof ?? true;
    _isDefault = addr?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _unitController.dispose();
    _gateCodeController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _save() {
    final street = _streetController.text.trim();
    if (street.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a street address.'),
          backgroundColor: AppColors.statusError,
        ),
      );
      return;
    }

    final id =
        widget.initialAddress?.id ?? 'addr-${Random().nextInt(90000) + 10000}';
    final label = _labelController.text.trim().isEmpty
        ? _selectedType.label
        : _labelController.text.trim();

    final newAddress = DeliveryAddress(
      id: id,
      label: label,
      type: _selectedType,
      streetAddress: street,
      unitOrApt: _unitController.text.trim(),
      city: 'Metro City',
      gateCode: _gateCodeController.text.trim().isEmpty
          ? null
          : _gateCodeController.text.trim(),
      dropOffPreference: _selectedPreference,
      requirePhotoProof: _requirePhotoProof,
      instructions: _instructionsController.text.trim(),
      isDefault: _isDefault,
    );

    if (widget.initialAddress == null) {
      AddressController.instance.addAddress(newAddress);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address "$label" added successfully!'),
          backgroundColor: AppColors.statusSuccess,
        ),
      );
    } else {
      AddressController.instance.updateAddress(newAddress);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Address "$label" updated successfully!'),
          backgroundColor: AppColors.statusSuccess,
        ),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialAddress != null;

    return Material(
      color: AppColors.surfaceLight,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        padding: EdgeInsets.only(
          top: 20,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Address' : 'Add New Address',
                    style: AppTypography.titleLarge,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Address Type Selector Chips
              const Text(
                'Location Type',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                children: AddressType.values.map((type) {
                  final isSelected = _selectedType == type;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedType = type;
                            if (!isEditing || _labelController.text.isEmpty) {
                              _labelController.text = type.label;
                            }
                          });
                        },
                        borderRadius: AppDimensions.roundedMedium,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryLight
                                : AppColors.backgroundLight,
                            borderRadius: AppDimensions.roundedMedium,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.borderLight,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                type.iconEmoji,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                type.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryDark
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Label
              const Text(
                'Address Label',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _labelController,
                decoration: _inputDecoration('e.g. Home, Office, Beach House'),
              ),

              const SizedBox(height: 14),

              // Street Address
              const Text(
                'Street Address',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _streetController,
                decoration: _inputDecoration('e.g. 102 Sunset Boulevard'),
              ),

              const SizedBox(height: 14),

              // Unit/Apt & Gate Code Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Apt / Suite / Floor',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _unitController,
                          decoration: _inputDecoration('e.g. Apt 4B'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gate / Buzzer Code',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _gateCodeController,
                          decoration: _inputDecoration('e.g. #4029'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Drop-Off Preference Chips
              const Text(
                'Drop-Off Preference',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DropOffPreference.values.map((pref) {
                  final isSelected = _selectedPreference == pref;
                  return ChoiceChip(
                    label: Text('${pref.badge} • ${pref.label}'),
                    selected: isSelected,
                    selectedColor: AppColors.primaryLight,
                    backgroundColor: AppColors.backgroundLight,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedPreference = pref);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),

              // Photo proof switch
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Require Drop-Off Photo Proof 📸',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                subtitle: const Text(
                  'Courier must take and upload a timestamped photo upon drop-off.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                value: _requirePhotoProof,
                activeTrackColor: AppColors.primary,
                onChanged: (val) => setState(() => _requirePhotoProof = val),
              ),

              const SizedBox(height: 8),

              // Delivery instructions
              const Text(
                'Courier Instructions',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _instructionsController,
                maxLines: 2,
                decoration: _inputDecoration(
                  'e.g. Leave package on welcome mat, ring bell once.',
                ),
              ),

              const SizedBox(height: 12),

              // Set as default checkbox
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Set as default delivery address',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                value: _isDefault,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _isDefault = val ?? false),
              ),

              const SizedBox(height: 16),

              // Save Button
              AppButton(
                label: isEditing ? 'Save Changes' : 'Add Address',
                icon: const Icon(Icons.check_rounded, size: 18),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.backgroundLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: AppDimensions.roundedMedium,
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppDimensions.roundedMedium,
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppDimensions.roundedMedium,
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
