import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A burst of falling confetti, ported from the MVP's confetti() helper.
/// Mount it in a Stack; it auto-removes its visuals when the animation ends.
class Confetti extends StatefulWidget {
  final int count;
  const Confetti({super.key, this.count = 60});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _Piece {
  final double x; // 0..1 of width
  final Color color;
  final double rot;
  final double delay; // 0..0.3 of progress
  final double sway;
  _Piece(this.x, this.color, this.rot, this.delay, this.sway);
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final r = Random();
    _pieces = List.generate(widget.count, (_) {
      return _Piece(
        r.nextDouble(),
        AppColors.confetti[r.nextInt(AppColors.confetti.length)],
        r.nextDouble() * pi,
        r.nextDouble() * 0.25,
        (r.nextDouble() - 0.5) * 40,
      );
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          if (_c.isCompleted) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_pieces, _c.value),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double t;
  _ConfettiPainter(this.pieces, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final x = p.x * size.width + sin(local * pi * 2) * p.sway;
      final y = -16 + local * (size.height + 32);
      paint.color = p.color;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rot + local * 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5.5, -8, 11, 16),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
