import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

/// A widget that pulses its opacity to simulate a loading state.
class PulseAnimate extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const PulseAnimate({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<PulseAnimate> createState() => _PulseAnimateState();
}

class _PulseAnimateState extends State<PulseAnimate>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: widget.child,
    );
  }
}

/// Skeleton for the Immersive Feed (Single Page)
class ImmersiveLoadingSkeleton extends StatelessWidget {
  const ImmersiveLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // Determine screen dimensions for better estimation
    final size = MediaQuery.of(context).size;

    return Container(
      width: size.width,
      height: size.height,
      color: Colors.black,
      child: Stack(
        children: [
          // Background Placeholder
          PulseAnimate(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.grey[900],
            ),
          ),

          // Right Sidebar Actions
          Positioned(
            right: 16,
            bottom: 120, // Approx height of bottom sheet + padding
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(4, (index) => _buildCirclePlaceholder()),
            ),
          ),

          // Bottom Info Area
          Positioned(
            left: 16,
            right: 80, // Leave space for sidebar
            bottom: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextPlaceholder(width: size.width * 0.5, height: 24),
                const SizedBox(height: 8),
                _buildTextPlaceholder(width: size.width * 0.3, height: 16),
                const SizedBox(height: 8),
                _buildTextPlaceholder(width: size.width * 0.7, height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCirclePlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: PulseAnimate(
        child: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildTextPlaceholder(
      {required double width, required double height}) {
    return PulseAnimate(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

/// Skeleton for the Waterfall Feed (Grid)
class WaterfallLoadingSkeleton extends StatelessWidget {
  const WaterfallLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      padding: EdgeInsets.zero,
      itemCount: 10, // Show enough items to fill screen
      itemBuilder: (context, index) {
        // Randomize height slightly to mimic waterfall effect
        final height = 200.0 + (index % 3) * 50.0;
        return _buildCardItem(context, height);
      },
    );
  }

  Widget _buildCardItem(BuildContext context, double height) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image Placeholder
          PulseAnimate(
            child: Container(
              height: height,
              color: Colors.grey[800],
            ),
          ),
          // Text/Author Placeholder
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PulseAnimate(
                  child: Container(
                    width: 80,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                PulseAnimate(
                  child: Container(
                    width: 40,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
