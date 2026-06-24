import 'package:flutter/material.dart';

import '../core/audio.dart';
import '../core/util.dart';
import '../data/units.dart';
import '../theme/tokens.dart';

int _syllableCount(String w) {
  var n = 0;
  for (final c in w.runes) {
    if (c >= 0xAC00 && c <= 0xD7A3) n++;
  }
  return n;
}

/// M3 — drag word/phrase cards into ordered slots to build a sentence.
class DragOrderGame extends StatefulWidget {
  final List<String> parts; // correct order, already personalized
  final TrackTheme theme;
  final VoidCallback onComplete;
  final void Function(String) onSpeak;
  const DragOrderGame({
    super.key,
    required this.parts,
    required this.theme,
    required this.onComplete,
    required this.onSpeak,
  });

  @override
  State<DragOrderGame> createState() => _DragOrderGameState();
}

class _DragOrderGameState extends State<DragOrderGame> {
  int idx = 0;
  late List<int> bag = shuffled(List.generate(widget.parts.length, (i) => i));
  final Set<int> used = {};

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final done = idx >= widget.parts.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.parts.length; i++) _slot(i, t),
        if (!done) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final b in bag)
                if (!used.contains(b)) _card(b, t),
            ],
          ),
        ],
      ],
    );
  }

  Widget _slot(int i, TrackTheme t) {
    final filled = i < idx;
    final active = i == idx;
    final box = Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      width: 320,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFFEAFBE3) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: filled
              ? AppColors.lime
              : active
                  ? AppColors.orange
                  : const Color(0xFFB8D9AC),
          width: 3,
        ),
      ),
      child: Text(
        filled ? widget.parts[i] : (active ? '여기에 놓아요' : '${i + 1}'),
        style: kr(filled ? 20 : 16,
            color: filled ? t.ink : const Color(0xFFB8D9AC)),
      ),
    );
    if (!active) return box;
    return DragTarget<int>(
      onAcceptWithDetails: (d) {
        if (widget.parts[d.data] == widget.parts[idx]) {
          sfx.good();
          widget.onSpeak(widget.parts[idx]);
          setState(() {
            used.add(d.data);
            idx++;
          });
          if (idx >= widget.parts.length) widget.onComplete();
        } else {
          sfx.bad();
        }
      },
      builder: (ctx, cand, rej) => Opacity(opacity: cand.isNotEmpty ? 0.7 : 1, child: box),
    );
  }

  Widget _card(int b, TrackTheme t) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: chunky(t.shadow, y: 6),
      ),
      child: Text(widget.parts[b], style: kr(20, color: t.ink)),
    );
    return Draggable<int>(
      data: b,
      feedback: Material(
        type: MaterialType.transparency,
        child: Transform.scale(scale: 1.1, child: chip),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: chip),
      child: chip,
    );
  }
}

/// M5 — syllable clap: tap once per syllable (안-녕 = 2 taps). Multi-round.
class SyllableClapGame extends StatefulWidget {
  final List<String> words;
  final TrackTheme theme;
  final VoidCallback onComplete;
  final void Function(String) onSpeak;
  const SyllableClapGame({
    super.key,
    required this.words,
    required this.theme,
    required this.onComplete,
    required this.onSpeak,
  });

  @override
  State<SyllableClapGame> createState() => _SyllableClapGameState();
}

class _SyllableClapGameState extends State<SyllableClapGame> {
  int wi = 0;
  int taps = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final word = widget.words[wi];
    final need = _syllableCount(word);
    final syl = word.split('');
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('👏 음절 박수  ${wi + 1}/${widget.words.length}',
            style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 6),
        Text('글자 수만큼 박수!', style: kr(20, color: t.ink)),
        const Spacer(),
        // syllables, highlighting how many tapped
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < syl.length; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: i < taps ? const Color(0xFFEAFBE3) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: i < taps ? AppColors.lime : const Color(0xFFB8D9AC), width: 3),
                ),
                child: Text(syl[i], style: kr(36, color: t.ink)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () {
            if (taps >= need) return;
            sfx.tap(440 + taps * 80);
            setState(() => taps++);
            if (taps >= need) {
              sfx.good();
              widget.onSpeak(word);
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                if (wi < widget.words.length - 1) {
                  setState(() {
                    wi++;
                    taps = 0;
                  });
                } else {
                  widget.onComplete();
                }
              });
            }
          },
          child: Container(
            width: 130,
            height: 130,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.primary,
              shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Color(0xFF46A52B), offset: Offset(0, 6))],
            ),
            child: const Text('👏', style: TextStyle(fontSize: 56)),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

/// M7 — listen & catch: phrases scattered as bubbles, tap the spoken one. Multi-round.
class CatchGame extends StatefulWidget {
  final List<ComprehendItem> items;
  final TrackTheme theme;
  final String Function(String) fill;
  final void Function(String) onSpeak;
  final void Function(String exprId) onCorrect;
  final VoidCallback onComplete;
  const CatchGame({
    super.key,
    required this.items,
    required this.theme,
    required this.fill,
    required this.onSpeak,
    required this.onCorrect,
    required this.onComplete,
  });

  @override
  State<CatchGame> createState() => _CatchGameState();
}

class _CatchGameState extends State<CatchGame> {
  int idx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakTarget(widget.items[idx]);
    });
  }

  // fractional scatter positions by bubble count
  static const _layouts = {
    2: [Offset(0.18, 0.30), Offset(0.58, 0.58)],
    3: [Offset(0.12, 0.18), Offset(0.55, 0.40), Offset(0.28, 0.68)],
    4: [Offset(0.10, 0.15), Offset(0.55, 0.22), Offset(0.20, 0.60), Offset(0.60, 0.66)],
  };

  void _speakTarget(ComprehendItem item) {
    final c = item.choices.firstWhere((x) => x.correct);
    widget.onSpeak(widget.fill(c.text));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final item = widget.items[idx];
    final pos = _layouts[item.choices.length] ?? _layouts[3]!;
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('👂 듣고 잡기  ${idx + 1}/${widget.items.length}',
            style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        Text(widget.fill(item.promptKo),
            textAlign: TextAlign.center, style: kr(20, color: t.ink)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _speakTarget(item),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: t.accent,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [BoxShadow(color: Color(0xCC2487DB), offset: Offset(0, 5))],
            ),
            child: Text('🔊 다시 듣기', style: kr(18, color: Colors.white)),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, cons) {
              final w = cons.maxWidth, h = cons.maxHeight;
              return Stack(
                children: [
                  for (var i = 0; i < item.choices.length; i++)
                    Positioned(
                      left: pos[i].dx * w,
                      top: pos[i].dy * h,
                      child: _bubble(item, item.choices[i], t),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _bubble(ComprehendItem item, Choice c, TrackTheme t) {
    return GestureDetector(
      onTap: () {
        if (c.correct) {
          sfx.good();
          widget.onCorrect(item.exprId);
          Future.delayed(const Duration(milliseconds: 550), () {
            if (!mounted) return;
            if (idx < widget.items.length - 1) {
              setState(() => idx++);
              _speakTarget(widget.items[idx]);
            } else {
              widget.onComplete();
            }
          });
        } else {
          sfx.bad();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: chunky(t.shadow, y: 6),
        ),
        child: Text(widget.fill(c.text), style: kr(22, color: t.ink)),
      ),
    );
  }
}

/// One draggable jamo monster option for the letter-recovery mechanic.
class RecoverOption {
  final String jamo;
  final String asset;
  final bool correct;
  const RecoverOption(this.jamo, this.asset, this.correct);
}

/// M2 (signature) — drag the right jamo monster onto the gray sign to restore
/// its color. Learning meets the world: 회색 → 색.
class LetterRecoverGame extends StatefulWidget {
  final String signWord;
  final List<RecoverOption> options;
  final TrackTheme theme;
  final VoidCallback onSolved;
  const LetterRecoverGame({
    super.key,
    required this.signWord,
    required this.options,
    required this.theme,
    required this.onSolved,
  });

  @override
  State<LetterRecoverGame> createState() => _LetterRecoverGameState();
}

class _LetterRecoverGameState extends State<LetterRecoverGame> {
  bool solved = false;
  String? solvedAsset;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('회색 간판을 되살려줘! 자모를 끌어다 놔요',
            textAlign: TextAlign.center, style: kr(18, color: t.ink)),
        const SizedBox(height: 14),
        // the sign
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          decoration: BoxDecoration(
            color: solved ? const Color(0xFFFFF6D6) : const Color(0xFFE8E8E8),
            borderRadius: BorderRadius.circular(18),
            boxShadow: chunky(t.shadow, y: 6),
            border: Border.all(
                color: solved ? AppColors.sun : const Color(0xFFCBCBCB), width: 4),
          ),
          child: Text(
            widget.signWord,
            style: kr(48,
                color: solved ? t.primary : const Color(0xFFB0B0B0)),
          ),
        ),
        const SizedBox(height: 16),
        // drop slot
        DragTarget<String>(
          onWillAcceptWithDetails: (_) => !solved,
          onAcceptWithDetails: (d) {
            final opt = widget.options.firstWhere((o) => o.jamo == d.data);
            if (opt.correct) {
              sfx.ding();
              setState(() {
                solved = true;
                solvedAsset = opt.asset;
              });
              Future.delayed(const Duration(milliseconds: 500), widget.onSolved);
            } else {
              sfx.bad();
            }
          },
          builder: (ctx, cand, rej) => Container(
            width: 110,
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cand.isNotEmpty ? const Color(0xFFEAFBE3) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: solved ? AppColors.lime : AppColors.orange,
                width: 4,
              ),
            ),
            child: solved && solvedAsset != null
                ? Image.asset(solvedAsset!, width: 90, height: 90, fit: BoxFit.contain)
                : Text('?', style: kr(40, color: const Color(0xFFCFE3C4))),
          ),
        ),
        const SizedBox(height: 18),
        if (!solved)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final o in widget.options) _draggable(o),
            ],
          ),
      ],
    );
  }

  Widget _draggable(RecoverOption o) {
    final img = Image.asset(o.asset, width: 76, height: 76, fit: BoxFit.contain);
    return Draggable<String>(
      data: o.jamo,
      feedback: Material(
        type: MaterialType.transparency,
        child: Image.asset(o.asset, width: 96, height: 96, fit: BoxFit.contain),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: img),
      child: img,
    );
  }
}
