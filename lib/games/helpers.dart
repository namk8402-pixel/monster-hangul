import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'game_runtime.dart';
import 'widgets.dart';

/// Centered, scrollable stage column with even spacing between children.
Widget gameStage(List<Widget> children) {
  final spaced = <Widget>[];
  for (var i = 0; i < children.length; i++) {
    if (i > 0) spaced.add(const SizedBox(height: 14));
    spaced.add(children[i]);
  }
  return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: spaced,
      ),
    ),
  );
}

/// An emoji "picture".
Widget pic(String emoji, {double size = 88}) =>
    Text(emoji, style: TextStyle(fontSize: size, height: 1));

/// Wrapped, centered row of answer options.
Widget optsWrap(List<Widget> children) => Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );

/// Square jamo answer tile.
AnswerButton jamoOpt(GameRuntime rt, String jamo, AnswerCheck onPressed) =>
    AnswerButton(
      theme: rt.theme,
      width: 92,
      height: 92,
      onPressed: onPressed,
      child: Text(jamo, style: kr(46, color: rt.theme.ink)),
    );

/// A text answer tile (word/sentence option) with the chunky 3D look.
AnswerButton textOpt(
  GameRuntime rt,
  String text,
  AnswerCheck onPressed, {
  double fontSize = 24,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
}) =>
    AnswerButton(
      theme: rt.theme,
      radius: 18,
      padding: padding,
      onPressed: onPressed,
      child: Text(text, style: kr(fontSize, color: rt.theme.ink)),
    );
