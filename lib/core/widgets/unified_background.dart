import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class UnifiedBackground extends StatelessWidget {
  final Widget child;

  const UnifiedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Native Immersive Setup:
    // This widget now manages the "Split Screen" look.
    // The top part is the brand color, the bottom is the content area.
    // However, for maximum flexibility in LoginScreen (which uses Stack),
    // we simply provide a container that paints the top header background.

    return Container(
      color: AppColors.background,
      child: Stack(
        children: [
          // 1. Top Brand Header Area (Fixed Height)
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
            ),
            child: Stack(
              children: [
                // Subtle Pattern Overlay (Circles)
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  left: -30,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Content
          // Note: The child (LoginScreen) is responsible for creating
          // the "White Sheet" that overlaps this background.
          child,
        ],
      ),
    );
  }
}
