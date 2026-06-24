import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Result of an answer tap, so the button knows whether to celebrate or shake.
typedef AnswerCheck = bool Function();

/// A tappable answer tile that flashes green when correct or shakes when wrong.
/// The game's [onPressed] callback handles sound + advancing; it returns whether
/// the answer was correct so this widget can render the feedback.
class AnswerButton extends StatefulWidget {
  final Widget child;
  final AnswerCheck onPressed;
  final TrackTheme theme;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final double radius;
  const AnswerButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.theme,
    this.width,
    this.height,
    this.padding,
    this.radius = 22,
  });

  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  bool _good = false;
  bool _down = false;

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _tap() {
    if (_good) return;
    final ok = widget.onPressed();
    if (ok) {
      setState(() => _good = true);
    } else {
      _shake.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final good = _good;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      transform: Matrix4.translationValues(0, _down && !good ? 4 : 0, 0),
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: good ? const Color(0xFFEAFBE3) : Colors.white,
        borderRadius: BorderRadius.circular(widget.radius),
        boxShadow: [
          BoxShadow(
            color: good ? AppColors.lime : widget.theme.shadow,
            offset: Offset(0, _down && !good ? 3 : 7),
            blurRadius: 0,
          ),
        ],
      ),
      child: widget.child,
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _shake,
        builder: (_, child) {
          final dx = _shake.isAnimating
              ? 8 * (1 - _shake.value) * _sign(_shake.value)
              : 0.0;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: box,
      ),
    );
  }

  double _sign(double v) {
    final phase = (v * 4).floor();
    return phase.isEven ? -1 : 1;
  }
}

/// A jamo slot in an assemble/order row (dashed when empty, solid when filled).
class JamoSlot extends StatelessWidget {
  final String text;
  final bool filled;
  final bool current;
  final TrackTheme theme;
  final double width;
  const JamoSlot({
    super.key,
    required this.text,
    required this.filled,
    required this.current,
    required this.theme,
    this.width = 54,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = filled
        ? AppColors.lime
        : current
            ? AppColors.orange
            : const Color(0xFFB8D9AC);
    return Container(
      width: width,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFFEAFBE3) : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: borderColor,
          width: 3,
          style: filled ? BorderStyle.solid : BorderStyle.solid,
        ),
        boxShadow: current
            ? [const BoxShadow(color: Color(0x33FF7A3D), blurRadius: 6)]
            : null,
      ),
      child: Text(
        text,
        style: kr(36, color: filled ? theme.ink : const Color(0xFFCFE3C4)),
      ),
    );
  }
}

/// The blue "speak / listen again" pill button.
class SpeakButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final TrackTheme theme;
  const SpeakButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
        decoration: BoxDecoration(
          color: theme.accent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(color: Color(0xCC2487DB), offset: Offset(0, 6)),
          ],
        ),
        child: Text(label, style: kr(22, color: Colors.white)),
      ),
    );
  }
}

/// Section prompt text above a game stage.
class Prompt extends StatelessWidget {
  final String text;
  const Prompt(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: en(17, color: const Color(0xFF5C7A52)),
      );
}
