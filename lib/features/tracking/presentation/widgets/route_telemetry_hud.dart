import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';
import 'package:delivery_flow/core/widgets/pulse_indicator.dart';
import 'package:delivery_flow/features/tracking/presentation/controllers/route_telemetry_controller.dart';

class RouteTelemetryHud extends StatefulWidget {
  final VoidCallback? onRecenter;

  const RouteTelemetryHud({super.key, this.onRecenter});

  @override
  State<RouteTelemetryHud> createState() => _RouteTelemetryHudState();
}

class _RouteTelemetryHudState extends State<RouteTelemetryHud> {
  final RouteTelemetryController _controller =
      RouteTelemetryController.instance;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onUpdate);
  }

  @override
  void dispose() {
    _controller.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final telemetry = _controller.currentTelemetry;

    return Stack(
      children: [
        // 1. Top Turn Instruction & Route Progress Bar
        Positioned(
          top: 12,
          left: AppDimensions.space16,
          right: AppDimensions.space16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Turn Instruction Card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: AppDimensions.roundedMedium,
                  boxShadow: AppDimensions.cardShadow,
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    // Turn Icon Circle
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        telemetry.instruction.icon,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Instruction text & street name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            telemetry.instruction.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                telemetry.instruction.streetName,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: AppColors.textMuted,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${telemetry.instruction.distanceMeters}m',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Live Speedometer Chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.speed_rounded,
                                size: 12,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${telemetry.currentSpeedKmh.round()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            'km/h',
                            style: TextStyle(
                              fontSize: 8,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Rotating Bearing Compass Needle
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Transform.rotate(
                        angle: telemetry.headingDegrees * (math.pi / 180),
                        child: const Icon(
                          Icons.navigation_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Detour badge or ETA / Traffic row
              Row(
                children: [
                  // Distance & ETA badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: AppDimensions.roundedFull,
                      boxShadow: AppDimensions.cardShadow,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PulseIndicator(size: 6, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          '${telemetry.formattedRemainingDistance} • ${telemetry.formattedEta}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Traffic Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: telemetry.traffic.color.withValues(alpha: 0.15),
                      borderRadius: AppDimensions.roundedFull,
                      border: Border.all(
                        color: telemetry.traffic.color.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.traffic_rounded,
                          size: 11,
                          color: telemetry.traffic.color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          telemetry.traffic.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: telemetry.traffic.color,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // DoubleDash Detour badge if active
                  if (_controller.hasDetour) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: AppDimensions.roundedFull,
                        border: Border.all(color: const Color(0xFFFFB74D)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_basket_rounded,
                            size: 11,
                            color: Color(0xFFE65100),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Detour Stop Active',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        // 2. Proximity Arrival Geofence Banner (when approaching user door)
        if (telemetry.isNearArrival)
          Positioned(
            bottom: 68,
            left: AppDimensions.space16,
            right: AppDimensions.space16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.statusSuccess,
                borderRadius: AppDimensions.roundedMedium,
                boxShadow: AppDimensions.elevatedShadow,
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Courier is approaching your door / intercom!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // 3. Interactive Floating Simulation & Map Telemetry Controls
        Positioned(
          right: AppDimensions.space16,
          bottom: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Speed Multiplier toggle (1x / 2x)
              InkWell(
                onTap: () {
                  final next = _controller.speedMultiplier == 1.0
                      ? 2.0
                      : (_controller.speedMultiplier == 2.0 ? 4.0 : 1.0);
                  _controller.setSpeedMultiplier(next);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppDimensions.cardShadow,
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Text(
                    '${_controller.speedMultiplier.toStringAsFixed(0)}x',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Play / Pause Simulation toggle
              FloatingActionButton.small(
                heroTag: 'toggle_simulation_play',
                backgroundColor: _controller.isPlaying
                    ? AppColors.primary
                    : AppColors.surfaceLight,
                foregroundColor: _controller.isPlaying
                    ? Colors.white
                    : AppColors.textPrimary,
                elevation: 3,
                onPressed: () => _controller.togglePlayPause(),
                child: Icon(
                  _controller.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 20,
                ),
              ),

              const SizedBox(width: 6),

              // Camera Recenter / Follow Driver button
              FloatingActionButton.small(
                heroTag: 'recenter_map',
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.textPrimary,
                elevation: 3,
                onPressed: () {
                  _controller.recenterCamera();
                  widget.onRecenter?.call();
                },
                child: const Icon(Icons.my_location_rounded, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
