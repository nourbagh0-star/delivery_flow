import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool hasShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.space16),
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surfaceLight,
        borderRadius: AppDimensions.roundedLarge,
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: hasShadow ? AppDimensions.cardShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppDimensions.roundedLarge,
        child: InkWell(
          borderRadius: AppDimensions.roundedLarge,
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppDimensions.space16),
            child: child,
          ),
        ),
      ),
    );
  }
}
