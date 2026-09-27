import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/pulse_indicator.dart';

/// A stylized vector-painted map canvas simulating a GPS delivery route.
class DeliveryMapMock extends StatefulWidget {
  final double height;
  final VoidCallback? onRecenter;

  const DeliveryMapMock({
    super.key,
    this.height = 360,
    this.onRecenter,
  });

  @override
  State<DeliveryMapMock> createState() => _DeliveryMapMockState();
}

class _DeliveryMapMockState extends State<DeliveryMapMock> with SingleTickerProviderStateMixin {
  late AnimationController _carController;

  @override
  void initState() {
    super.initState();
    _carController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _carController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        children: [
          // Background stylized map canvas
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _carController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _MapCanvasPainter(
                    progress: _carController.value,
                  ),
                );
              },
            ),
          ),

          // Top gradient overlay for smooth blend into app bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Recenter / Map Controls
          Positioned(
            right: AppDimensions.space16,
            bottom: AppDimensions.space20,
            child: FloatingActionButton.small(
              heroTag: 'recenter_map',
              backgroundColor: AppColors.surfaceLight,
              foregroundColor: AppColors.textPrimary,
              elevation: 4,
              onPressed: widget.onRecenter,
              child: const Icon(Icons.my_location_rounded, size: 20),
            ),
          ),

          // Live Route Distance Badge
          Positioned(
            left: AppDimensions.space16,
            top: 54,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: AppDimensions.roundedFull,
                boxShadow: AppDimensions.elevatedShadow,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PulseIndicator(size: 8, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    '1.8 km away • Arriving in ~14 mins',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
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
}

class _MapCanvasPainter extends CustomPainter {
  final double progress;

  _MapCanvasPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Map Land Surface
    final bgPaint = Paint()..color = const Color(0xFFF1F4F8);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Draw Parks / Green areas
    final parkPaint = Paint()..color = const Color(0xFFE2EFE5);
    final parkPath1 = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 40, size.width * 0.28, 120),
        const Radius.circular(24),
      ));
    final parkPath2 = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.68, 180, size.width * 0.3, 130),
        const Radius.circular(28),
      ));
    canvas.drawPath(parkPath1, parkPaint);
    canvas.drawPath(parkPath2, parkPaint);

    // 3. Draw Water Canal
    final waterPaint = Paint()..color = const Color(0xFFD4E7FE);
    final waterPath = Path()
      ..moveTo(0, size.height * 0.8)
      ..cubicTo(size.width * 0.3, size.height * 0.72, size.width * 0.6, size.height * 0.88, size.width, size.height * 0.78)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // 4. Draw Secondary Roads
    final secondaryRoadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadBorderPaint = Paint()
      ..color = const Color(0xFFE5E9F0)
      ..strokeWidth = 18
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Road 1 (Cross)
    final road1 = Path()
      ..moveTo(-20, 100)
      ..lineTo(size.width + 20, 100);
    // Road 2 (Diagonal)
    final road2 = Path()
      ..moveTo(size.width * 0.2, 0)
      ..lineTo(size.width * 0.2, size.height);
    // Road 3 (Horizontal mid)
    final road3 = Path()
      ..moveTo(-20, 220)
      ..lineTo(size.width + 20, 220);

    canvas.drawPath(road1, roadBorderPaint);
    canvas.drawPath(road1, secondaryRoadPaint);

    canvas.drawPath(road2, roadBorderPaint);
    canvas.drawPath(road2, secondaryRoadPaint);

    canvas.drawPath(road3, roadBorderPaint);
    canvas.drawPath(road3, secondaryRoadPaint);

    // 5. Draw Active Delivery Route Polyline
    final startPt = Offset(size.width * 0.2, 100);
    final midPt1 = Offset(size.width * 0.55, 100);
    final midPt2 = Offset(size.width * 0.55, 220);
    final destPt = Offset(size.width * 0.82, 220);

    final routePath = Path()
      ..moveTo(startPt.dx, startPt.dy)
      ..lineTo(midPt1.dx, midPt1.dy)
      ..lineTo(midPt2.dx, midPt2.dy)
      ..lineTo(destPt.dx, destPt.dy);

    // Route shadow / outer glow
    final routeGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Route main line
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(routePath, routeGlowPaint);
    canvas.drawPath(routePath, routePaint);

    // 6. Draw Restaurant Pin
    _drawMarker(
      canvas,
      startPt,
      Icons.storefront_rounded,
      const Color(0xFF374151),
      Colors.white,
    );

    // 7. Draw Destination Pin (User home)
    _drawMarker(
      canvas,
      destPt,
      Icons.home_rounded,
      AppColors.primary,
      Colors.white,
    );

    // 8. Calculate Driver Car Position along route
    final carPos = _calculatePositionOnRoute(
      [startPt, midPt1, midPt2, destPt],
      0.35 + (progress * 0.45),
    );

    // Draw Courier Marker
    _drawCourierPin(canvas, carPos);
  }

  Offset _calculatePositionOnRoute(List<Offset> points, double t) {
    if (points.isEmpty) return Offset.zero;
    if (points.length == 1) return points[0];

    // Compute total distance
    double totalDist = 0;
    List<double> dists = [];
    for (int i = 0; i < points.length - 1; i++) {
      final d = (points[i + 1] - points[i]).distance;
      dists.add(d);
      totalDist += d;
    }

    double targetDist = totalDist * t.clamp(0.0, 1.0);
    double accumulated = 0;

    for (int i = 0; i < dists.length; i++) {
      if (accumulated + dists[i] >= targetDist) {
        double segT = (targetDist - accumulated) / dists[i];
        return Offset.lerp(points[i], points[i + 1], segT)!;
      }
      accumulated += dists[i];
    }
    return points.last;
  }

  void _drawMarker(Canvas canvas, Offset center, IconData icon, Color bg, Color fg) {
    // Circle shadow
    canvas.drawCircle(
      center + const Offset(0, 3),
      16,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Outer circle
    canvas.drawCircle(center, 16, Paint()..color = bg);
    canvas.drawCircle(center, 13, Paint()..color = bg);

    // Draw Icon text
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 16,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: fg,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  void _drawCourierPin(Canvas canvas, Offset pos) {
    // Halo glow
    canvas.drawCircle(
      pos,
      22,
      Paint()..color = AppColors.primary.withValues(alpha: 0.2),
    );

    // Solid white badge with primary icon
    canvas.drawCircle(
      pos + const Offset(0, 3),
      15,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawCircle(pos, 15, Paint()..color = Colors.white);
    canvas.drawCircle(
      pos,
      13,
      Paint()..color = AppColors.primary,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.delivery_dining_rounded.codePoint),
        style: TextStyle(
          fontSize: 17,
          fontFamily: Icons.delivery_dining_rounded.fontFamily,
          package: Icons.delivery_dining_rounded.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      pos - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
