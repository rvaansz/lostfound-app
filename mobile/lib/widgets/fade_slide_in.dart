import 'package:flutter/material.dart';

/// Memunculkan child dengan efek fade dan geser halus.
/// Jeda ([delay]) dihitung di dalam satu animasi, tanpa Timer, sehingga aman untuk tes.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offset = const Offset(0, 0.08),
    this.keepAlive = false,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;

  /// Pakai true untuk item di dalam daftar agar tidak beranimasi ulang saat digulir.
  final bool keepAlive;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  bool get wantKeepAlive => widget.keepAlive;

  @override
  void initState() {
    super.initState();

    final delayMs = widget.delay.inMilliseconds;
    final totalMs = widget.duration.inMilliseconds + delayMs;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _progress = _controller.drive(
      CurveTween(
        curve: Interval(delayMs / totalMs, 1, curve: Curves.easeOutCubic),
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FadeTransition(
      opacity: _progress,
      child: SlideTransition(
        position: _progress.drive(
          Tween<Offset>(begin: widget.offset, end: Offset.zero),
        ),
        child: widget.child,
      ),
    );
  }
}
