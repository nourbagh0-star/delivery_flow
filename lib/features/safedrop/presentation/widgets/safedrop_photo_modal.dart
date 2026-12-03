import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/theme/app_typography.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/app_button.dart';
import 'package:delivery_flow/features/safedrop/data/models/safedrop_verification.dart';
import 'package:delivery_flow/features/safedrop/presentation/controllers/safedrop_controller.dart';
import 'package:delivery_flow/features/refund/presentation/screens/refund_portal_screen.dart';

class SafeDropPhotoModal extends StatelessWidget {
  final SafeDropVerification verification;

  const SafeDropPhotoModal({super.key, required this.verification});

  static Future<void> show(
    BuildContext context,
    SafeDropVerification verification,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeDropPhotoModal(verification: verification),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timestamp = verification.dropOffTimestamp ?? DateTime.now();
    final timeStr =
        '${timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour >= 12 ? 'PM' : 'AM'}';

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space20,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.statusSuccess,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SafeDrop™ Delivery Proof',
                              style: AppTypography.titleLarge,
                            ),
                            Text(
                              'Contactless photo verification & GPS audit',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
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

          // Body
          Flexible(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.space20,
              ),
              children: [
                // Simulated Camera Viewfinder & Photo Proof Container
                Container(
                  height: 240,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: AppDimensions.roundedLarge,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x20000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Photo Background Graphic
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: AppDimensions.roundedLarge,
                          child: CustomPaint(
                            painter: _DoorstepDeliveryPainter(),
                          ),
                        ),
                      ),

                      // Viewfinder corner marks
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: CustomPaint(
                            painter: _ViewfinderCornersPainter(),
                          ),
                        ),
                      ),

                      // Top Badge: Verified Geofence
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.greenAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.gps_fixed_rounded,
                                size: 12,
                                color: Colors.greenAccent,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'GPS Geofence Verified',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Bottom Metadata Watermark
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 12,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Delivered at $timeStr',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.pin_drop_rounded,
                                        size: 12,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${verification.formattedGps} (±${verification.accuracyMeters}m)',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'SAFEDROP™',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Delivery Audit Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: AppDimensions.roundedMedium,
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      _buildAuditRow(
                        icon: Icons.person_pin_rounded,
                        title: 'Courier',
                        value:
                            '${verification.courierName} (${verification.courierRating} ★)',
                      ),
                      const Divider(height: 16),
                      _buildAuditRow(
                        icon: verification.method.icon,
                        title: 'Delivery Method',
                        value: verification.method.label,
                      ),
                      if (verification.requiresPin) ...[
                        const Divider(height: 16),
                        _buildAuditRow(
                          icon: Icons.pin_outlined,
                          title: 'Handover PIN',
                          value: 'Verified (${verification.handoverPin})',
                        ),
                      ],
                      if (verification.customInstructions != null &&
                          verification.customInstructions!.isNotEmpty) ...[
                        const Divider(height: 16),
                        _buildAuditRow(
                          icon: Icons.notes_rounded,
                          title: 'Drop-off Notes',
                          value: verification.customInstructions!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Pinned Footer Actions
          Container(
            padding: EdgeInsets.fromLTRB(
              AppDimensions.space20,
              12,
              AppDimensions.space20,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.statusError),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDimensions.roundedMedium,
                      ),
                    ),
                    icon: const Icon(
                      Icons.report_problem_outlined,
                      size: 16,
                      color: AppColors.statusError,
                    ),
                    label: const Text(
                      'Report Issue',
                      style: TextStyle(
                        color: AppColors.statusError,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const RefundPortalScreen(orderId: '#DF-8924'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: verification.customerConfirmed
                        ? 'Confirmed ✓'
                        : 'Looks Good! 👍',
                    icon: const Icon(Icons.thumb_up_alt_rounded, size: 16),
                    onPressed: () {
                      SafeDropController.instance.confirmReceipt(
                        verification.orderId,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Delivery receipt confirmed! Thank you.',
                          ),
                          backgroundColor: AppColors.statusSuccess,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _DoorstepDeliveryPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient representing doorstep & porch light
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF334155), Color(0xFF0F172A)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Door frame
    final doorPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.1,
          0,
          size.width * 0.8,
          size.height * 0.85,
        ),
        const Radius.circular(8),
      ),
      doorPaint,
    );

    // Warm ambient light cone
    final lightPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFDE047).withValues(alpha: 0.35),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.5, size.height * 0.45),
              radius: size.width * 0.45,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.45),
      size.width * 0.45,
      lightPaint,
    );

    // Delivery craft paper bag on doorstep
    final bagPaint = Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.fill;
    final bagPath = Path()
      ..moveTo(size.width * 0.38, size.height * 0.42)
      ..lineTo(size.width * 0.62, size.height * 0.42)
      ..lineTo(size.width * 0.65, size.height * 0.82)
      ..lineTo(size.width * 0.35, size.height * 0.82)
      ..close();
    canvas.drawPath(bagPath, bagPaint);

    // Bag fold top
    final foldPaint = Paint()..color = const Color(0xFFB45309);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.37,
        size.height * 0.40,
        size.width * 0.26,
        size.height * 0.05,
      ),
      foldPaint,
    );

    // DeliveryFlow brand logo stamp on bag
    final stampPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.62),
      16,
      stampPaint,
    );
    final innerIconPaint = Paint()..color = const Color(0xFFD97706);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.62),
      10,
      innerIconPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ViewfinderCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    const len = 18.0;

    // Top-Left
    canvas.drawLine(const Offset(0, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);

    // Top-Right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);

    // Bottom-Left
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, size.height - len),
      paint,
    );

    // Bottom-Right
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
