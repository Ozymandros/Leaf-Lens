import 'package:flutter/material.dart';

/// A circular shutter button for the camera screen.
///
/// Renders a large circular button with a concentric ring design,
/// mimicking a physical camera shutter. Supports disabled state
/// during processing.
final class CameraShutter extends StatelessWidget {
  /// Called when the shutter is pressed.
  final VoidCallback? onPressed;

  /// Whether the shutter accepts input.
  final bool isEnabled;

  const CameraShutter({
    super.key,
    required this.onPressed,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 6),
          color: isEnabled ? Colors.transparent : Colors.white24,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: isEnabled
            ? Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              )
            : const Center(
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
      ),
    );
  }
}
