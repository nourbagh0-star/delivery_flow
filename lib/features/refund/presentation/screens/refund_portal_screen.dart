import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/refund/data/models/order_incident.dart';
import 'package:delivery_flow/features/refund/presentation/controllers/refund_controller.dart';
import 'package:delivery_flow/features/refund/presentation/screens/wallet_screen.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/receipt/data/models/order_receipt.dart';

class RefundPortalScreen extends StatefulWidget {
  final String orderId;

  const RefundPortalScreen({super.key, required this.orderId});

  @override
  State<RefundPortalScreen> createState() => _RefundPortalScreenState();
}

class _RefundPortalScreenState extends State<RefundPortalScreen> {
  int _currentStep = 0; // 0: Issue, 1: Items, 2: Proof & Notes, 3: Resolution

  IncidentType _selectedType = IncidentType.missingItems;
  final Map<String, int> _selectedItemQuantities = {};
  bool _hasPhotoAttached = false;
  String? _photoName;
  final TextEditingController _notesController = TextEditingController();
  ResolutionOption _selectedResolution = ResolutionOption.walletCredit;

  late OrderReceipt _receipt;

  @override
  void initState() {
    super.initState();
    _receipt = ReceiptController.instance.getReceipt(widget.orderId);
    // Select first item by default for quick seamless UX
    if (_receipt.items.isNotEmpty) {
      _selectedItemQuantities[_receipt.items.first.name] = 1;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  double get _computedItemsSubtotal {
    double total = 0.0;
    for (final item in _receipt.items) {
      final qty = _selectedItemQuantities[item.name] ?? 0;
      total += qty * item.unitPrice;
    }
    return double.parse(total.toStringAsFixed(2));
  }

  double get _computedBonusCredit {
    if (_selectedResolution == ResolutionOption.walletCredit) {
      return double.parse((_computedItemsSubtotal * 0.10).toStringAsFixed(2));
    }
    return 0.0;
  }

  double get _computedTotalCompensation => double.parse(
    (_computedItemsSubtotal + _computedBonusCredit).toStringAsFixed(2),
  );

  void _onAttachSimulatedPhoto() {
    setState(() {
      _hasPhotoAttached = true;
      _photoName =
          'spilled_meal_proof_${widget.orderId.replaceAll('#', '')}.jpg';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo proof attached successfully! 📷'),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onRemovePhoto() {
    setState(() {
      _hasPhotoAttached = false;
      _photoName = null;
    });
  }

  void _submitIncident() {
    final List<IncidentAffectedItem> affectedList = [];
    for (final item in _receipt.items) {
      final qty = _selectedItemQuantities[item.name] ?? 0;
      if (qty > 0) {
        affectedList.add(
          IncidentAffectedItem(
            name: item.name,
            quantity: qty,
            unitPrice: item.unitPrice,
          ),
        );
      }
    }

    if (affectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one affected item.'),
          backgroundColor: AppColors.statusError,
        ),
      );
      return;
    }

    final incident = RefundController.instance.submitIncident(
      orderId: widget.orderId,
      restaurantName: _receipt.restaurantName,
      type: _selectedType,
      affectedItems: affectedList,
      notes: _notesController.text.trim(),
      hasPhotoAttached: _hasPhotoAttached,
      photoName: _photoName,
      resolution: _selectedResolution,
    );

    _showSuccessDialog(incident);
  }

  void _showSuccessDialog(OrderIncident incident) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.statusSuccess, width: 2),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.statusSuccess,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Incident Resolved!',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              'Case ${incident.id}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  if (incident.resolution == ResolutionOption.walletCredit) ...[
                    Text(
                      '+\$${incident.totalCompensationAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.statusSuccess,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Deposited immediately to your DeliveryFlow Wallet (including 10% apology bonus).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ] else if (incident.resolution ==
                      ResolutionOption.originalPayment) ...[
                    Text(
                      '\$${incident.itemsRefundAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Card refund submitted. Funds will reflect in 3-5 business days.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Priority Express Remake',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'The kitchen is preparing replacement items now. Estimated arrival: 20 mins.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (incident.resolution == ResolutionOption.walletCredit) ...[
            TextButton.icon(
              icon: const Icon(Icons.account_balance_wallet_rounded, size: 16),
              label: const Text('Open Wallet'),
              onPressed: () {
                Navigator.pop(ctx); // Close dialog
                Navigator.pop(context); // Close portal
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WalletScreen()),
                );
              },
            ),
          ],
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text(
              'Done',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(title: const Text('Self-Service Help & Refunds')),
      body: Column(
        children: [
          // Order Header Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            color: AppColors.surfaceLight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _receipt.restaurantName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Order ${_receipt.orderId}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Step ${_currentStep + 1} of 4',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Stepper Progress Indicator
          Container(
            height: 3,
            color: AppColors.borderLight,
            child: Row(
              children: [
                Expanded(
                  flex: _currentStep + 1,
                  child: Container(color: AppColors.primary),
                ),
                Expanded(
                  flex: 4 - (_currentStep + 1),
                  child: const SizedBox.shrink(),
                ),
              ],
            ),
          ),

          // Main Step Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.space20),
              child: _buildCurrentStep(),
            ),
          ),

          // Bottom Navigation Buttons
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDimensions.roundedMedium,
                        ),
                        side: const BorderSide(color: AppColors.borderLight),
                      ),
                      onPressed: () => setState(() => _currentStep--),
                      child: const Text(
                        'Back',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: AppButton(
                      label: _currentStep == 3
                          ? (_selectedResolution ==
                                    ResolutionOption.walletCredit
                                ? 'Claim \$${_computedTotalCompensation.toStringAsFixed(2)} Instant Credit'
                                : 'Submit Resolution Request')
                          : 'Continue',
                      icon: _currentStep == 3
                          ? const Icon(Icons.flash_on_rounded, size: 16)
                          : const Icon(Icons.arrow_forward_rounded, size: 16),
                      onPressed: () {
                        if (_currentStep < 3) {
                          if (_currentStep == 1 &&
                              _computedItemsSubtotal == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please select at least 1 affected item to continue.',
                                ),
                                backgroundColor: AppColors.statusError,
                              ),
                            );
                            return;
                          }
                          setState(() => _currentStep++);
                        } else {
                          _submitIncident();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1IssueType();
      case 1:
        return _buildStep2ItemPicker();
      case 2:
        return _buildStep3ProofAndNotes();
      case 3:
      default:
        return _buildStep4Resolution();
    }
  }

  Widget _buildStep1IssueType() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What went wrong with your order?',
          style: AppTypography.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'Select the issue that best matches your delivery experience.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        ...IncidentType.values.map((type) {
          final isSelected = _selectedType == type;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => setState(() => _selectedType = type),
              borderRadius: AppDimensions.roundedMedium,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryLight
                      : AppColors.surfaceLight,
                  borderRadius: AppDimensions.roundedMedium,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.borderLight,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.backgroundLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIconForType(type),
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.borderLight,
                          width: isSelected ? 6 : 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  IconData _getIconForType(IncidentType type) {
    switch (type) {
      case IncidentType.missingItems:
        return Icons.search_off_rounded;
      case IncidentType.damagedPackaging:
        return Icons.inventory_2_outlined;
      case IncidentType.wrongItems:
        return Icons.swap_horiz_rounded;
      case IncidentType.arrivedColdOrLate:
        return Icons.ac_unit_rounded;
      case IncidentType.qualityIssue:
        return Icons.thumb_down_alt_outlined;
    }
  }

  Widget _buildStep2ItemPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Which items were affected?',
          style: AppTypography.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'Select the specific dish or beverage that was missing, incorrect, or damaged.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        ..._receipt.items.map((item) {
          final currentQty = _selectedItemQuantities[item.name] ?? 0;
          final isSelected = currentQty > 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selectedItemQuantities[item.name] = 1;
                        } else {
                          _selectedItemQuantities[item.name] = 0;
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '\$${item.unitPrice.toStringAsFixed(2)} each • Ordered ${item.quantity}x',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quantity incrementer if item was ordered > 1
                  if (item.quantity > 1 && isSelected) ...[
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 20,
                          ),
                          onPressed: currentQty > 1
                              ? () => setState(
                                  () => _selectedItemQuantities[item.name] =
                                      currentQty - 1,
                                )
                              : null,
                        ),
                        Text(
                          '$currentQty',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          onPressed: currentQty < item.quantity
                              ? () => setState(
                                  () => _selectedItemQuantities[item.name] =
                                      currentQty + 1,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      '\$${item.unitPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        // Live Subtotal Computation
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: AppDimensions.roundedMedium,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Selected Item Value:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                '\$${_computedItemsSubtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3ProofAndNotes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add Proof & Context', style: AppTypography.titleLarge),
        const SizedBox(height: 6),
        const Text(
          'Adding a photo expedites automatic approval and instant credit disbursement.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        // Photo Upload Box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: AppDimensions.roundedLarge,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: _hasPhotoAttached
              ? Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.image_rounded,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _photoName ?? 'incident_photo.jpg',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const Text(
                                '1.8 MB • Verified JPEG',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.statusError,
                          ),
                          onPressed: _onRemovePhoto,
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 40,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No photo attached yet',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Take a clear photo of the packaging, spill, or dish label.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                      label: const Text('Attach Photo Proof'),
                      onPressed: _onAttachSimulatedPhoto,
                    ),
                  ],
                ),
        ),

        const SizedBox(height: 24),

        // Notes Input
        const Text(
          'Additional Notes (Optional)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText:
                'e.g., Driver was polite, but the bag had a torn seal and sauce leaked all over the fries.',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: AppDimensions.roundedMedium,
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep4Resolution() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Choose Your Resolution', style: AppTypography.titleLarge),
        const SizedBox(height: 6),
        const Text(
          'Select how you would like DeliveryFlow to compensate for this issue.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        // Option 1: Instant Wallet Credit (Highlighted with 10% bonus)
        _buildResolutionCard(
          option: ResolutionOption.walletCredit,
          isRecommended: true,
          amountText: '+\$${_computedTotalCompensation.toStringAsFixed(2)}',
          bonusText:
              'Includes 10% apology bonus (+\$${_computedBonusCredit.toStringAsFixed(2)})',
        ),

        const SizedBox(height: 12),

        // Option 2: Original Payment Card
        _buildResolutionCard(
          option: ResolutionOption.originalPayment,
          isRecommended: false,
          amountText: '\$${_computedItemsSubtotal.toStringAsFixed(2)}',
        ),

        const SizedBox(height: 12),

        // Option 3: Priority Express Redelivery
        _buildResolutionCard(
          option: ResolutionOption.priorityRedelivery,
          isRecommended: false,
          amountText: 'FREE Redelivery',
        ),

        const SizedBox(height: 20),

        // Trust badge
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: AppDimensions.roundedMedium,
            border: Border.all(
              color: AppColors.statusSuccess.withValues(alpha: 0.4),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                color: AppColors.statusSuccess,
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '100% DeliveryFlow Happiness Guarantee • Instant approvals for verified accounts.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.statusSuccess,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResolutionCard({
    required ResolutionOption option,
    required bool isRecommended,
    required String amountText,
    String? bonusText,
  }) {
    final isSelected = _selectedResolution == option;

    return InkWell(
      onTap: () => setState(() => _selectedResolution = option),
      borderRadius: AppDimensions.roundedLarge,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? (isRecommended
                    ? const Color(0xFFF0FDF4)
                    : AppColors.primaryLight)
              : AppColors.surfaceLight,
          borderRadius: AppDimensions.roundedLarge,
          border: Border.all(
            color: isSelected
                ? (isRecommended ? AppColors.statusSuccess : AppColors.primary)
                : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isRecommended
                            ? AppColors.statusSuccess
                            : AppColors.textPrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        option.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    if (isRecommended) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'RECOMMENDED',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  amountText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isRecommended
                        ? AppColors.statusSuccess
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              option.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              option.description,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            if (bonusText != null) ...[
              const SizedBox(height: 6),
              Text(
                bonusText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.statusSuccess,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
