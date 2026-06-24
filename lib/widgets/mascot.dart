import 'package:flutter/material.dart';

/// The Monster Hangul mascot, ported from the MVP's inline SVG to CustomPaint.
class Mascot extends StatelessWidget {
  final double size;
  final Color color;
  const Mascot({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 105 / 100,
      child: CustomPaint(painter: _MascotPainter(color)),
    );
  }
}

class _MascotPainter extends CustomPainter {
  final Color color;
  _MascotPainter(this.color);

  static const ink = Color(0xFF2B2350);

  @override
  void paint(Canvas canvas, Size size) {
    // The original artwork is authored on a 100 x 105 viewBox.
    canvas.scale(size.width / 100, size.height / 105);

    final shadow = Paint()..color = const Color(0x1A2B2350);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(50, 98), width: 48, height: 10),
        shadow);

    final accent = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(30, 28), const Offset(25, 14), accent);
    canvas.drawLine(const Offset(70, 28), const Offset(75, 14), accent);

    final accentFill = Paint()..color = color;
    canvas.drawCircle(const Offset(25, 13), 4, accentFill);
    canvas.drawCircle(const Offset(75, 13), 4, accentFill);

    // Body blob: M18 56 Q18 24 50 24 Q82 24 82 56 Q82 90 50 90 Q18 90 18 56Z
    final body = Path()
      ..moveTo(18, 56)
      ..quadraticBezierTo(18, 24, 50, 24)
      ..quadraticBezierTo(82, 24, 82, 56)
      ..quadraticBezierTo(82, 90, 50, 90)
      ..quadraticBezierTo(18, 90, 18, 56)
      ..close();
    canvas.drawPath(body, accentFill);

    final white = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(40, 54), 12, white);
    canvas.drawCircle(const Offset(62, 54), 12, white);

    final pupil = Paint()..color = ink;
    canvas.drawCircle(const Offset(42, 56), 6, pupil);
    canvas.drawCircle(const Offset(64, 56), 6, pupil);

    canvas.drawCircle(const Offset(44.5, 53.5), 2, white);
    canvas.drawCircle(const Offset(66.5, 53.5), 2, white);

    final smile = Paint()
      ..color = ink
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final smilePath = Path()
      ..moveTo(43, 72)
      ..quadraticBezierTo(50, 79, 57, 72);
    canvas.drawPath(smilePath, smile);

    final cheek = Paint()..color = const Color(0xFFFF5C9A).withValues(alpha: 0.5);
    canvas.drawCircle(const Offset(30, 70), 4.5, cheek);
    canvas.drawCircle(const Offset(70, 70), 4.5, cheek);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) => old.color != color;
}

/// Gentle up/down bob animation wrapper (matches the CSS .bob keyframes).
class Bob extends StatefulWidget {
  final Widget child;
  const Bob({super.key, required this.child});

  @override
  State<Bob> createState() => _BobState();
}

class _BobState extends State<Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.translate(offset: Offset(0, -9 * t), child: child);
      },
      child: widget.child,
    );
  }
}
