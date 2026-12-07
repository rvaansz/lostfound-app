import 'package:flutter/material.dart';

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
}

/// Kilau yang bergerak melintasi child (untuk skeleton saat memuat).
/// Child sebaiknya berupa kotak berwarna solid, misalnya [ShimmerBox].
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final highlight = Color.alphaBlend(scheme.surface.withAlpha(160), base);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: [base, highlight, base],
            stops: const [0.1, 0.5, 0.9],
            begin: const Alignment(-1, -0.3),
            end: const Alignment(1, 0.3),
            transform: _SlidingGradientTransform(-1 + 2 * _controller.value),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, this.width, this.height, this.radius = 12});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Kerangka kartu laporan saat data masih dimuat.
class ItemCardSkeleton extends StatelessWidget {
  const ItemCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 16 / 9, child: ShimmerBox(radius: 24)),
          SizedBox(height: 14),
          ShimmerBox(width: 200, height: 18),
          SizedBox(height: 10),
          ShimmerBox(width: 140, height: 14),
          SizedBox(height: 12),
          Row(
            children: [
              ShimmerBox(width: 76, height: 26, radius: 13),
              SizedBox(width: 8),
              ShimmerBox(width: 96, height: 26, radius: 13),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kerangka kartu klaim saat data masih dimuat.
class ClaimCardSkeleton extends StatelessWidget {
  const ClaimCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 64, height: 64, radius: 16),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 180, height: 16),
                SizedBox(height: 10),
                ShimmerBox(width: 120, height: 12),
                SizedBox(height: 10),
                ShimmerBox(width: 96, height: 24, radius: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
