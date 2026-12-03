import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';
import 'package:delivery_flow/features/tracking/data/models/route_telemetry.dart';
import 'package:delivery_flow/features/tracking/presentation/widgets/route_telemetry_hud.dart';

/// A stylized vector-painted map canvas simulating a GPS delivery route
/// with live telemetry, heading rotation, dynamic detour routing, and HUD guidance.
class DeliveryMapMock extends StatefulWidget {
  final double height;
  final VoidCallback? onRecenter;
  final bool autoAnimate;
  final RouteTelemetryController? controller;

  const DeliveryMapMock({
    super.key,
    this.height = 360,
    this.onRecenter,
    this.autoAnimate = true,
    this.controller,
  });

  @override
  State<DeliveryMapMock> createState() => _DeliveryMapMockState();
}

class _DeliveryMapMockState extends State<DeliveryMapMock>
    with SingleTickerProviderStateMixin {
  late RouteTelemetryController _telemetryController;
  AnimationController? _animController;

  @override
  void initState() {
    super.initState();
    _telemetryController =
        widget.controller ?? RouteTelemetryController.instance;
    _telemetryController.addListener(_onTelemetryChange);

    if (widget.autoAnimate) {
      _animController =
          AnimationController(
            vsync: this,
            duration: const Duration(seconds: 14),
          )..addListener(() {
            if (_animController != null) {
              _telemetryController.setProgress(_animController!.value);
            }
          });
      _animController!.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant DeliveryMapMock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller &&
        widget.controller != null) {
      _telemetryController.removeListener(_onTelemetryChange);
      _telemetryController = widget.controller!;
      _telemetryController.addListener(_onTelemetryChange);
    }
  }

  @override
  void dispose() {
    _animController?.stop();
    _animController?.dispose();
    _telemetryController.removeListener(_onTelemetryChange);
    super.dispose();
  }

  void _onTelemetryChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        children: [
          // 1. Background stylized vector map canvas
          Positioned.fill(
            child: CustomPaint(
              painter: _MapCanvasPainter(
                telemetry: _telemetryController.currentTelemetry,
                routePointsRatios: _telemetryController.routePoints,
                driverPositionRatio: _telemetryController.currentDriverPosition,
                headingDegrees:
                    _telemetryController.currentTelemetry.headingDegrees,
                hasDetour: _telemetryController.hasDetour,
              ),
            ),
          ),

          // 2. Top gradient overlay for contrast with status bar & app bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: IgnorePointer(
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
          ),

          // 3. Telemetry HUD Overlay (Speedometer, Compass, Instructions, Controls)
          Positioned.fill(
            child: RouteTelemetryHud(onRecenter: widget.onRecenter),
          ),
        ],
      ),
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  final RouteTelemetry telemetry;
  final List<Offset> routePointsRatios;
  final Offset driverPositionRatio;
  final double headingDegrees;
  final bool hasDetour;

  _MapCanvasPainter({
    required this.telemetry,
    required this.routePointsRatios,
    required this.driverPositionRatio,
    required this.headingDegrees,
    required this.hasDetour,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Map Land Surface
    final bgPaint = Paint()..color = const Color(0xFFF1F4F8);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Draw Green Parks & Landscape features
    final parkPaint = Paint()..color = const Color(0xFFE2EFE5);
    final parkPath1 = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(16, 36, size.width * 0.28, 110),
          const Radius.circular(20),
        ),
      );
    final parkPath2 = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.68, 170, size.width * 0.3, 120),
          const Radius.circular(24),
        ),
      );
    canvas.drawPath(parkPath1, parkPaint);
    canvas.drawPath(parkPath2, parkPaint);

    // 3. Draw Water Canal
    final waterPaint = Paint()..color = const Color(0xFFD4E7FE);
    final waterPath = Path()
      ..moveTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.74,
        size.width * 0.6,
        size.height * 0.90,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // 4. Draw City Grid & Secondary Streets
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

    final road1 = Path()
      ..moveTo(-20, size.height * 0.28)
      ..lineTo(size.width + 20, size.height * 0.28);
    final road2 = Path()
      ..moveTo(size.width * 0.20, -10)
      ..lineTo(size.width * 0.20, size.height + 10);
    final road3 = Path()
      ..moveTo(size.width * 0.55, -10)
      ..lineTo(size.width * 0.55, size.height + 10);
    final road4 = Path()
      ..moveTo(-20, size.height * 0.62)
      ..lineTo(size.width + 20, size.height * 0.62);

    for (final road in [road1, road2, road3, road4]) {
      canvas.drawPath(road, roadBorderPaint);
      canvas.drawPath(road, secondaryRoadPaint);
    }

    // Convert normalized route points to canvas screen coordinates
    final canvasPoints = routePointsRatios
        .map((p) => Offset(p.dx * size.width, p.dy * size.height))
        .toList();

    if (canvasPoints.length >= 2) {
      // 5. Draw Delivery Route Polyline
      final fullPath = Path()
        ..moveTo(canvasPoints.first.dx, canvasPoints.first.dy);
      for (int i = 1; i < canvasPoints.length; i++) {
        fullPath.lineTo(canvasPoints[i].dx, canvasPoints[i].dy);
      }

      // Outer route glow
      final routeGlowPaint = Paint()
        ..color = (hasDetour ? const Color(0xFFFF9800) : AppColors.primary)
            .withValues(alpha: 0.25)
        ..strokeWidth = 12
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      // Active vibrant route stroke
      final routePaint = Paint()
        ..color = hasDetour ? const Color(0xFFF57C00) : AppColors.primary
        ..strokeWidth = 5.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(fullPath, routeGlowPaint);
      canvas.drawPath(fullPath, routePaint);
    }

    // 6. Draw Waypoint Markers
    for (final wp in telemetry.waypoints) {
      final wpPos = Offset(
        wp.positionRatio.dx * size.width,
        wp.positionRatio.dy * size.height,
      );
      _drawWaypointMarker(canvas, wpPos, wp);
    }

    // 7. Draw Courier Marker with Heading Rotation & Radar Signal
    final courierPos = Offset(
      driverPositionRatio.dx * size.width,
      driverPositionRatio.dy * size.height,
    );
    _drawCourierVehicle(canvas, courierPos, headingDegrees);
  }

  void _drawWaypointMarker(Canvas canvas, Offset center, Waypoint wp) {
    // Arrival proximity radius pulse for dropoff point
    if (wp.type == WaypointType.dropoff && telemetry.isNearArrival) {
      canvas.drawCircle(
        center,
        32,
        Paint()..color = AppColors.statusSuccess.withValues(alpha: 0.20),
      );
      canvas.drawCircle(
        center,
        24,
        Paint()..color = AppColors.statusSuccess.withValues(alpha: 0.35),
      );
    }

    // Soft drop shadow
    canvas.drawCircle(
      center + const Offset(0, 3),
      15,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Marker background badge
    canvas.drawCircle(center, 15, Paint()..color = wp.color);

    // Icon glyph
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(wp.icon.codePoint),
        style: TextStyle(
          fontSize: 16,
          fontFamily: wp.icon.fontFamily,
          package: wp.icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  void _drawCourierVehicle(Canvas canvas, Offset pos, double headingDeg) {
    // 1. Radar pulse rings around courier
    canvas.drawCircle(
      pos,
      26,
      Paint()..color = AppColors.primary.withValues(alpha: 0.15),
    );
    canvas.drawCircle(
      pos,
      20,
      Paint()..color = AppColors.primary.withValues(alpha: 0.25),
    );

    // 2. Drop shadow
    canvas.drawCircle(
      pos + const Offset(0, 3),
      16,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // 3. Circular vehicle badge
    canvas.drawCircle(pos, 16, Paint()..color = Colors.white);
    canvas.drawCircle(pos, 14, Paint()..color = AppColors.primary);

    // 4. Directional heading indicator arrow (pointing in driving vector)
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(headingDeg * (math.pi / 180));

    final arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final arrowPath = Path()
      ..moveTo(0, -9) // Arrow tip
      ..lineTo(6, 6)
      ..lineTo(0, 3)
      ..lineTo(-6, 6)
      ..close();

    canvas.drawPath(arrowPath, arrowPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) {
    return oldDelegate.telemetry.progress != telemetry.progress ||
        oldDelegate.telemetry.headingDegrees != telemetry.headingDegrees ||
        oldDelegate.hasDetour != hasDetour ||
        oldDelegate.driverPositionRatio != driverPositionRatio;
  }
}
