import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentEmail;
  final String currentPhone;

  const EditProfileScreen({
    super.key,
    this.currentName = 'Nour Developer',
    this.currentEmail = 'nour@example.com',
    this.currentPhone = '+1 (555) 019-2834',
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  final Set<String> _selectedDietary = {'Halal 🥩', 'No Peanuts 🥜'};

  final List<String> _dietaryOptions = [
    'Halal 🥩',
    'Vegetarian 🥗',
    'Vegan 🌱',
    'Gluten-Free 🌾',
    'No Peanuts 🥜',
    'Dairy-Free 🥛',
    'Low Carb 🥑',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _emailController = TextEditingController(text: widget.currentEmail);
    _phoneController = TextEditingController(text: widget.currentPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    Navigator.pop(context, {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'dietary': _selectedDietary.toList(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile details & dietary preferences saved!'),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.space20),
        children: [
          // Avatar Picker
          Center(
            child: Stack(
              children: [
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    'N',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.textPrimary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Personal Info Form
          const Text('Personal Information', style: AppTypography.titleMedium),
          const SizedBox(height: 12),

          _buildInputField(
            'Full Name',
            _nameController,
            Icons.person_outline_rounded,
          ),
          const SizedBox(height: 14),
          _buildInputField(
            'Email Address',
            _emailController,
            Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _buildInputField(
            'Phone Number',
            _phoneController,
            Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 28),

          // Dietary Preferences & Allergies
          const Text(
            'Dietary Preferences & Allergens',
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'We will prioritize dishes and restaurants matching your preferences.',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: 12),

          AppCard(
            padding: const EdgeInsets.all(AppDimensions.space16),
            child: Wrap(
              spacing: 8,
              runSpacing: 10,
              children: _dietaryOptions.map((opt) {
                final isSelected = _selectedDietary.contains(opt);
                return FilterChip(
                  label: Text(opt),
                  selected: isSelected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderLight,
                    ),
                  ),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedDietary.add(opt);
                      } else {
                        _selectedDietary.remove(opt);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 32),

          AppButton(label: 'Save Changes', onPressed: _saveProfile),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: AppDimensions.roundedMedium,
            border: Border.all(color: AppColors.borderLight),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
