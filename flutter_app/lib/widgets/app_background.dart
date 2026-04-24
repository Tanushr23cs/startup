import 'dart:math';
import 'package:flutter/material.dart';

class AppBackground extends StatefulWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF05071E), Color(0xFF140D3D), Color(0xFF2A1361)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              CustomPaint(
                size: Size.infinite,
                painter: _BlobPainter(_controller.value),
              ),
              widget.child,
            ],
          ),
        );
      },
    );
  }
}

class _BlobPainter extends CustomPainter {
  final double t;
  _BlobPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = const Color(0xFF2D7FF9).withValues(alpha: 0.14);
    final p2 = Paint()..color = const Color(0xFFA855F7).withValues(alpha: 0.13);
    final p3 = Paint()..color = const Color(0xFF22D3EE).withValues(alpha: 0.08);

    final cx = size.width * (0.25 + 0.1 * sin(2 * pi * t));
    final cy = size.height * (0.22 + 0.08 * cos(2 * pi * t));
    canvas.drawCircle(Offset(cx, cy), size.width * 0.25, p1);

    final cx2 = size.width * (0.72 + 0.08 * cos(2 * pi * t));
    final cy2 = size.height * (0.3 + 0.09 * sin(2 * pi * t));
    canvas.drawCircle(Offset(cx2, cy2), size.width * 0.23, p2);

    final cx3 = size.width * (0.5 + 0.07 * sin(2 * pi * t));
    final cy3 = size.height * (0.75 + 0.04 * cos(2 * pi * t));
    canvas.drawCircle(Offset(cx3, cy3), size.width * 0.28, p3);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) => oldDelegate.t != t;
}

