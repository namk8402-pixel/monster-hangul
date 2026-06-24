import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Soft pastel background with four corner blobs (matches the MVP body bg).
class ChunkyBackground extends StatelessWidget {
  final TrackTheme theme;
  final Widget child;
  const ChunkyBackground({super.key, required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: theme.bg,
      child: Stack(
        children: [
          _blob(Alignment.topLeft, theme.bgDots[0]),
          _blob(Alignment.topRight, theme.bgDots[1]),
          _blob(Alignment.bottomRight, theme.bgDots[2]),
          _blob(Alignment.bottomLeft, theme.bgDots[3]),
          child,
        ],
      ),
    );
  }

  Widget _blob(Alignment a, Color c) => Align(
        alignment: a,
        child: Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [c, c.withValues(alpha: 0)],
              stops: const [0.55, 1],
            ),
          ),
        ),
      );
}

/// A button with the chunky 3D bottom shadow that presses down on tap.
class ChunkyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color shadowColor;
  final EdgeInsets padding;
  final double radius;
  final double depth;
  const ChunkyButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.shadowColor = const Color(0x1F2B2350),
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
    this.radius = 999,
    this.depth = 6,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final pressed = _down && widget.onTap != null;
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        transform: Matrix4.translationValues(0, pressed ? widget.depth - 2 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: widget.shadowColor,
              offset: Offset(0, pressed ? 2 : widget.depth),
              blurRadius: 0,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Round icon button (🏠, ←, 👪) from the top bar.
class IconChunkyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color ink;
  const IconChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) {
    return ChunkyButton(
      onTap: onTap,
      radius: 15,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: 46,
        height: 46,
        child: Center(child: Text(label, style: TextStyle(fontSize: 21, color: ink))),
      ),
    );
  }
}

/// Progress dots in the game top bar.
class Dots extends StatelessWidget {
  final int total;
  final int done;
  final Color doneColor;
  const Dots({super.key, required this.total, required this.done, required this.doneColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            margin: const EdgeInsets.only(left: 7),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < done ? doneColor : Colors.white,
              border: i < done
                  ? null
                  : Border.all(color: const Color(0x262B2350), width: 2),
            ),
          ),
      ],
    );
  }
}

/// The white rounded "big card" used to show a picture + word.
class BigCard extends StatelessWidget {
  final List<Widget> children;
  final TrackTheme theme;
  final EdgeInsets padding;
  const BigCard({
    super.key,
    required this.children,
    required this.theme,
    this.padding = const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: chunky(theme.shadow, y: 10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}
