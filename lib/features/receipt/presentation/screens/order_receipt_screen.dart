import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_card.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/receipt/data/models/order_receipt.dart';
import 'package:delivery_flow/features/receipt/presentation/controllers/receipt_controller.dart';
import 'package:delivery_flow/features/receipt/presentation/widgets/courier_tip_sheet.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';
import 'package:delivery_flow/features/bundle/presentation/controllers/bundle_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/safedrop/presentation/widgets/safedrop_photo_modal.dart';
import 'package:delivery_flow/features/eco_dispatch/data/models/eco_delivery_tier.dart';
import 'package:delivery_flow/features/eco_dispatch/presentation/controllers/eco_dispatch_controller.dart';

class OrderReceiptScreen extends StatefulWidget {
  final String orderId;

  const OrderReceiptScreen({super.key, required this.orderId});

  @override
  State<OrderReceiptScreen> createState() => _OrderReceiptScreenState();
}

class _OrderReceiptScreenState extends State<OrderReceiptScreen> {
  final ReceiptController _receiptController = ReceiptController.instance;

  @override
  void initState() {
    super.initState();
    _receiptController.addListener(_onReceiptChanged);
  }

  @override
  void dispose() {
    _receiptController.removeListener(_onReceiptChanged);
    super.dispose();
  }

  void _onReceiptChanged() {
    if (mounted) setState(() {});
  }

  void _downloadInvoice() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading Tax Invoice PDF for ${widget.orderId}...'),
        backgroundColor: AppColors.statusSuccess,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _emailReceipt(String email) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Itemized receipt sent to $email'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openTipSheet(OrderReceipt receipt) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CourierTipSheet(
        orderId: receipt.orderId,
        courierName: receipt.courierName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receiptController.getReceipt(widget.orderId);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Receipt ${receipt.orderId}'),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            icon: const Icon(
              Icons.picture_as_pdf_outlined,
              color: AppColors.primary,
            ),
            onPressed: _downloadInvoice,
          ),
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Receipt link copied to clipboard'),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          children: [
            // The Digital Paper Receipt Card
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: AppDimensions.roundedLarge,
                border: Border.all(color: AppColors.borderLight, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Merchant Header Section
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              color: AppColors.primary,
                              size: 28,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          receipt.restaurantName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          receipt.storeAddress,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'VAT Reg: ${receipt.vatNumber}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Paid Status Stamp
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.statusSuccess,
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.statusSuccess,
                                size: 14,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'PAID IN FULL',
                                style: TextStyle(
                                  color: AppColors.statusSuccess,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Perforated Jagged Divider Line
                  _buildPerforatedDivider(),

                  // Order & Dispatch Meta
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.space20),
                    child: Column(
                      children: [
                        _buildMetaRow('Order Reference', receipt.orderId),
                        const SizedBox(height: 8),
                        _buildMetaRow(
                          'Date & Time',
                          '${receipt.orderDate.month}/${receipt.orderDate.day}/${receipt.orderDate.year} • ${receipt.orderDate.hour}:${receipt.orderDate.minute.toString().padLeft(2, '0')}',
                        ),
                        const SizedBox(height: 8),
                        _buildMetaRow('Payment Card', receipt.paymentMethod),
                        const SizedBox(height: 8),
                        _buildMetaRow('Courier', '${receipt.courierName} 🛵'),
                        const SizedBox(height: 8),
                        _buildMetaRow(
                          'Delivered To',
                          receipt.deliveryAddress,
                          isMultiLine: true,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'SafeDrop™ Proof',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                final session =
                                    SafeDropController.instance.getSession(
                                      widget.orderId,
                                    ) ??
                                    SafeDropController.instance.currentSession;
                                SafeDropPhotoModal.show(context, session);
                              },
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.camera_alt_outlined,
                                    size: 14,
                                    color: Color(0xFF16A34A),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified Photo 📸',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF16A34A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildMetaRow(
                          'Dispatch Priority',
                          EcoDispatchController.instance.selectedTier.label,
                        ),
                        if (EcoDispatchController.instance.isEcoSaver) ...[
                          const SizedBox(height: 8),
                          _buildMetaRow(
                            'Eco Carbon Impact',
                            '380g CO2 Prevented 🌱',
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Perforated Divider
                  _buildPerforatedDivider(),

                  // Itemized List
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ITEMIZED ORDER DETAILS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...receipt.items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundLight,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: AppColors.borderLight,
                                    ),
                                  ),
                                  child: Text(
                                    '${item.quantity}x',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (item.modifiers.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.modifiers.join(', '),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Text(
                                  '\$${item.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        if (BundleController.instance.isBundleAdded &&
                            BundleController.instance.session?.primaryOrderId ==
                                widget.orderId) ...[
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    BundleController
                                            .instance
                                            .session
                                            ?.secondaryStore
                                            ?.emoji ??
                                        '🏪',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'BUNDLED ADD-ON (${BundleController.instance.session?.secondaryStore?.name.toUpperCase()})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.statusSuccess.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '\$0.00 Delivery',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.statusSuccess,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...BundleController
                              .instance
                              .session!
                              .selectedItems
                              .entries
                              .map((entry) {
                                final item = BundleController
                                    .instance
                                    .session!
                                    .itemDetails[entry.key];
                                if (item == null) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundLight,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: AppColors.borderLight,
                                          ),
                                        ),
                                        child: Text(
                                          '${entry.value}x',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '\$${(item.price * entry.value).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                        ],
                      ],
                    ),
                  ),

                  // Perforated Divider
                  _buildPerforatedDivider(),

                  // Financial Breakdown
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.space20),
                    child: Column(
                      children: [
                        _buildFeeRow(
                          'Items Subtotal',
                          '\$${receipt.subtotal.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 6),
                        _buildFeeRow(
                          'Delivery Fee',
                          receipt.deliveryFee == 0
                              ? 'FREE'
                              : '\$${receipt.deliveryFee.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 6),
                        _buildFeeRow(
                          'Estimated Taxes (5% VAT)',
                          '\$${receipt.totalTax.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 6),
                        _buildFeeRow(
                          'Service & Operations Fee',
                          '\$${receipt.serviceFee.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 6),
                        _buildFeeRow(
                          'Courier Tip',
                          '\$${receipt.tip.toStringAsFixed(2)}',
                        ),
                        if (receipt.extraCourierTip > 0) ...[
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Post-Delivery Extra Tip ❤️',
                            '+\$${receipt.extraCourierTip.toStringAsFixed(2)}',
                            highlightColor: AppColors.primary,
                          ),
                        ],
                        if (receipt.discount > 0) ...[
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Voucher Discount',
                            '-\$${receipt.discount.toStringAsFixed(2)}',
                            isDiscount: true,
                          ),
                        ],
                        if (EcoDispatchController.instance.isEcoSaver) ...[
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Eco-Saver Neighbor Discount 🌱',
                            '-\$1.50',
                            isDiscount: true,
                          ),
                        ],
                        if (EcoDispatchController.instance.isRush) ...[
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Direct Rush Priority ⚡',
                            '+\$2.49',
                            highlightColor: const Color(0xFFD97706),
                          ),
                        ],
                        if (BundleController.instance.isBundleAdded &&
                            BundleController.instance.session?.primaryOrderId ==
                                widget.orderId) ...[
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Multi-Store Add-On Items',
                            '+\$${BundleController.instance.session!.subtotal.toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: 6),
                          _buildFeeRow(
                            'Add-On Delivery Fee',
                            'FREE (\$0.00)',
                            highlightColor: AppColors.statusSuccess,
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Grand Total Paid',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '\$${receipt.grandTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Perforated Divider
                  _buildPerforatedDivider(),

                  // Barcode & Footer
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.space20),
                    child: Column(
                      children: [
                        _buildBarcodeGraphics(),
                        const SizedBox(height: 8),
                        Text(
                          '${receipt.orderId}-STORE#12-TAX-VERIFIED',
                          style: const TextStyle(
                            fontSize: 10,
                            letterSpacing: 2.0,
                            fontFamily: 'Courier',
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Official Electronic Receipt generated by DeliveryFlow. For customer support or tax invoice adjustments, visit Help Center.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Courier Appreciation / Post-Delivery Tip Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.thumb_up_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Courier: ${receipt.courierName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              receipt.extraCourierTip > 0
                                  ? 'Extra tip of \$${receipt.extraCourierTip.toStringAsFixed(2)} was sent!'
                                  : 'Show extra gratitude for great service',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => _openTipSheet(receipt),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            receipt.extraCourierTip > 0
                                ? 'Add More'
                                : 'Add Tip',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (receipt.courierCompliments.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: receipt.courierCompliments.map((comp) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.statusSuccess.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Text(
                            comp,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.statusSuccess,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    variant: ButtonVariant.outline,
                    icon: const Icon(Icons.email_outlined, size: 16),
                    label: 'Email Invoice',
                    onPressed: () => _emailReceipt('customer@example.com'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Download PDF',
                    icon: const Icon(Icons.download_rounded, size: 16),
                    onPressed: _downloadInvoice,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RefundPortalScreen(orderId: widget.orderId),
                  ),
                );
              },
              borderRadius: AppDimensions.roundedMedium,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: AppDimensions.roundedMedium,
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.report_problem_outlined,
                      size: 16,
                      color: AppColors.statusError,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Report Issue or Request Refund',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statusError,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value, {bool isMultiLine = false}) {
    return Row(
      crossAxisAlignment: isMultiLine
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildFeeRow(
    String label,
    String value, {
    bool isDiscount = false,
    Color? highlightColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isDiscount
                ? AppColors.statusSuccess
                : (highlightColor ?? AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildPerforatedDivider() {
    return Row(
      children: [
        Container(
          width: 12,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const dashWidth = 5.0;
              const dashSpace = 4.0;
              final dashCount =
                  (constraints.constrainWidth() / (dashWidth + dashSpace))
                      .floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(dashCount, (_) {
                  return const SizedBox(
                    width: dashWidth,
                    height: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: AppColors.borderLight),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        Container(
          width: 12,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildBarcodeGraphics() {
    // Generate realistic looking barcode bars
    final barWidths = [
      3,
      1,
      2,
      4,
      1,
      3,
      2,
      1,
      4,
      2,
      3,
      1,
      2,
      3,
      4,
      1,
      2,
      3,
      1,
      4,
      2,
      1,
      3,
      2,
      4,
      1,
      2,
      3,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: barWidths.map((w) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Container(
            width: w.toDouble(),
            height: 38,
            color: AppColors.textPrimary,
          ),
        );
      }).toList(),
    );
  }
}
