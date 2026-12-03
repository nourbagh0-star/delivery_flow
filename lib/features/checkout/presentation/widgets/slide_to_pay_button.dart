import 'package:flutter/material.dart';
import 'package:delivery_flow/core/theme/app_colors.dart';
import 'package:delivery_flow/core/constants/app_dimensions.dart';

class SlideToPayButton extends StatefulWidget {
  final Future<void> Function() onConfirmed;
  final String label;

  const SlideToPayButton({
    super.key,
    required this.onConfirmed,
    this.label = 'Slide to Place Order',
  });

  @override
  State<SlideToPayButton> createState() => _SlideToPayButtonState();
}

class _SlideToPayButtonState extends State<SlideToPayButton>
    with SingleTickerProviderStateMixin {
  double _dragPosition = 0.0;
  bool _isConfirmed = false;
  bool _isLoading = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (_isConfirmed || _isLoading) return;
    setState(() {
      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onDragEnd(DragEndDetails details, double maxDrag) async {
    if (_isConfirmed || _isLoading) return;

    if (_dragPosition >= maxDrag * 0.85) {
      // Completed slide!
      setState(() {
        _dragPosition = maxDrag;
        _isConfirmed = true;
        _isLoading = true;
      });

      await widget.onConfirmed();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      // Spring back
      _resetAnimation =
          Tween<double>(begin: _dragPosition, end: 0.0).animate(
            CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
          )..addListener(() {
            setState(() {
              _dragPosition = _resetAnimation.value;
            });
          });
      _resetController.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double height = 56.0;
    const double thumbSize = 48.0;
    const double padding = 4.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxDrag = constraints.maxWidth - thumbSize - (padding * 2);

        return Container(
          height: height,
          decoration: BoxDecoration(
            color: _isConfirmed
                ? AppColors.statusSuccess
                : AppColors.textPrimary,
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: AppDimensions.cardShadow,
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Center Label & Arrow Hint
              Center(
                child: Opacity(
                  opacity: (1.0 - (_dragPosition / maxDrag)).clamp(0.0, 1.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),

              // Sliding Fill Background
              Container(
                width: _dragPosition + thumbSize + (padding * 2),
                height: height,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),

              // Draggable Thumb Button
              Positioned(
                left: padding + _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onDragUpdate(details, maxDrag),
                  onHorizontalDragEnd: (details) =>
                      _onDragEnd(details, maxDrag),
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          )
                        : Icon(
                            _isConfirmed
                                ? Icons.check_rounded
                                : Icons.keyboard_double_arrow_right_rounded,
                            color: _isConfirmed
                                ? AppColors.statusSuccess
                                : AppColors.primary,
                            size: 26,
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
