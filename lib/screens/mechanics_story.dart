import 'package:flutter/material.dart';

import '../core/audio.dart';
import '../core/util.dart';
import '../data/units.dart';
import '../theme/tokens.dart';

/// Story-tied mechanics (test set) — see docs/learning-design-05.

/// 분진 닦기 — wipe 묵묵's forgetting-dust off a word to reveal it.
class DustWipeGame extends StatefulWidget {
  final String emoji;
  final String word;
  final TrackTheme theme;
  final VoidCallback onComplete;
  final void Function(String) onSpeak;
  const DustWipeGame({
    super.key,
    required this.emoji,
    required this.word,
    required this.theme,
    required this.onComplete,
    required this.onSpeak,
  });
  @override
  State<DustWipeGame> createState() => _DustWipeGameState();
}

class _DustWipeGameState extends State<DustWipeGame> {
  double dust = 1.0;
  bool done = false;

  void _wipe() {
    if (done) return;
    sfx.tap(300 + (1 - dust) * 400);
    setState(() => dust = (dust - 0.16).clamp(0.0, 1.0));
    if (dust <= 0 && !done) {
      done = true;
      sfx.good();
      widget.onSpeak(widget.word);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) widget.onComplete();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return Column(
      children: [
        const SizedBox(height: 36),
        Text(done ? '✨ 글자를 되찾았다!' : '🧹 묵묵의 분진을 닦아내!',
            style: kr(22, color: t.ink)),
        Text(done ? '잘했어!' : '쓱쓱 문질러요!',
            style: en(14, color: const Color(0xFF5C7A52))),
        const Spacer(),
        GestureDetector(
          onTap: _wipe,
          onPanUpdate: (_) => _wipe(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 240,
                height: 200,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: chunky(t.shadow, y: 8),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(widget.emoji, style: const TextStyle(fontSize: 70)),
                  Text(widget.word, style: kr(40, color: t.ink)),
                ]),
              ),
              IgnorePointer(
                child: Container(
                  width: 240,
                  height: 200,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E2E2).withValues(alpha: dust),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: dust > 0.3
                      ? const Text('🌫️', style: TextStyle(fontSize: 64))
                      : null,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

/// 묵묵 막기 — push the approaching 묵묵 back with the correct jamo.
class DefendGame extends StatefulWidget {
  final String targetJamo;
  final List<String> options;
  final int needed;
  final TrackTheme theme;
  final VoidCallback onComplete;
  const DefendGame({
    super.key,
    required this.targetJamo,
    required this.options,
    required this.theme,
    required this.onComplete,
    this.needed = 3,
  });
  @override
  State<DefendGame> createState() => _DefendGameState();
}

class _DefendGameState extends State<DefendGame> {
  int safe = 0;
  bool won = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final mukAlpha = (1 - safe / widget.needed).clamp(0.0, 1.0);
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('🛡️ 묵묵을 막아!', style: kr(22, color: t.ink)),
        Text('맞는 자모로 글자를 지켜요', style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 20),
        // 묵묵 (fades as you defend) → 지킬 글자
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            won
                ? const Text('😱', style: TextStyle(fontSize: 44))
                : Opacity(
                    opacity: 0.25 + 0.75 * mukAlpha,
                    child: const Text('😈', style: TextStyle(fontSize: 44))),
            const SizedBox(width: 8),
            Text(won ? '💨' : '⚡', style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: chunky(t.shadow, y: 6),
                border: Border.all(color: AppColors.blue, width: 4),
              ),
              child: Text(widget.targetJamo, style: kr(48, color: t.ink)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.needed; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(i < safe ? '🛡️' : '▫️', style: const TextStyle(fontSize: 26)),
              ),
          ],
        ),
        const Spacer(),
        if (won)
          Text('묵묵이 도망갔다! 🎉', style: kr(24, color: t.ink))
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final o in widget.options)
                GestureDetector(
                  onTap: () {
                    if (o == widget.targetJamo) {
                      sfx.good();
                      setState(() => safe++);
                      if (safe >= widget.needed) {
                        setState(() => won = true);
                        Future.delayed(const Duration(milliseconds: 800), () {
                          if (mounted) widget.onComplete();
                        });
                      }
                    } else {
                      sfx.bad();
                    }
                  },
                  child: Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: chunky(t.shadow, y: 6)),
                    child: Text(o, style: kr(40, color: t.ink)),
                  ),
                ),
            ],
          ),
        const Spacer(),
      ],
    );
  }
}

/// 친구 짝맞추기 — flip cards to match monster pairs (도감 수집).
class MemoryMatchGame extends StatefulWidget {
  final List<String> faces;
  final TrackTheme theme;
  final VoidCallback onComplete;
  const MemoryMatchGame(
      {super.key, required this.faces, required this.theme, required this.onComplete});
  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  late List<String> deck = shuffled([...widget.faces, ...widget.faces]);
  final List<int> open = [];
  final Set<int> matched = {};
  bool lock = false;

  void _tap(int i) {
    if (lock || open.contains(i) || matched.contains(i)) return;
    sfx.tap();
    setState(() => open.add(i));
    if (open.length == 2) {
      lock = true;
      final same = deck[open[0]] == deck[open[1]];
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          if (same) {
            matched.addAll(open);
            sfx.good();
          } else {
            sfx.bad();
          }
          open.clear();
          lock = false;
        });
        if (matched.length == deck.length) {
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) widget.onComplete();
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('🃏 친구 짝 맞추기', style: kr(22, color: t.ink)),
        Text('같은 친구를 찾아요', style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [for (var i = 0; i < deck.length; i++) _card(i, t)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(int i, TrackTheme t) {
    final shown = open.contains(i) || matched.contains(i);
    return GestureDetector(
      onTap: () => _tap(i),
      child: Container(
        width: 84,
        height: 84,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: matched.contains(i)
              ? const Color(0xFFEAFBE3)
              : (shown ? Colors.white : t.accent),
          borderRadius: BorderRadius.circular(16),
          boxShadow: chunky(t.shadow, y: 5),
        ),
        child: Text(shown ? deck[i] : '❓', style: const TextStyle(fontSize: 40)),
      ),
    );
  }
}

/// 몬스터 추적 — each correct answer hops one stone toward the fled monster.
class ChaseGame extends StatefulWidget {
  final List<ComprehendItem> items;
  final TrackTheme theme;
  final String Function(String) fill;
  final void Function(String) onSpeak;
  final void Function(String exprId) onCorrect;
  final VoidCallback onComplete;
  const ChaseGame({
    super.key,
    required this.items,
    required this.theme,
    required this.fill,
    required this.onSpeak,
    required this.onCorrect,
    required this.onComplete,
  });
  @override
  State<ChaseGame> createState() => _ChaseGameState();
}

class _ChaseGameState extends State<ChaseGame> {
  int pos = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final item = widget.items[pos];
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('🏃 도망친 몬스터를 쫓아!', style: kr(22, color: t.ink)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i <= widget.items.length; i++) ...[
              Text(i == pos ? '🦸' : (i == widget.items.length ? '👾' : '🪨'),
                  style: const TextStyle(fontSize: 26)),
              if (i < widget.items.length) Text('·', style: en(16, color: t.ink)),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Text(widget.fill(item.promptKo),
            textAlign: TextAlign.center, style: kr(20, color: t.ink)),
        const Spacer(),
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
          for (final c in item.choices)
            GestureDetector(
              onTap: () {
                if (c.correct) {
                  sfx.good();
                  widget.onCorrect(item.exprId);
                  widget.onSpeak(widget.fill(c.text));
                  setState(() => pos++);
                  if (pos >= widget.items.length) {
                    Future.delayed(const Duration(milliseconds: 600), () {
                      if (mounted) widget.onComplete();
                    });
                  }
                } else {
                  sfx.bad();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: chunky(t.shadow, y: 6)),
                child: Text(widget.fill(c.text), style: kr(20, color: t.ink)),
              ),
            ),
        ]),
        const Spacer(),
      ],
    );
  }
}

/// 가온 메아리 — listen to the order, then tap the syllables back (echo/Simon).
class EchoGame extends StatefulWidget {
  final List<String> sequence;
  final TrackTheme theme;
  final VoidCallback onComplete;
  final void Function(String) onSpeak;
  const EchoGame({
    super.key,
    required this.sequence,
    required this.theme,
    required this.onComplete,
    required this.onSpeak,
  });
  @override
  State<EchoGame> createState() => _EchoGameState();
}

class _EchoGameState extends State<EchoGame> {
  int inputIdx = 0;
  bool playing = true;
  String? nowPlaying;
  late List<String> buttons = shuffled(widget.sequence);

  @override
  void initState() {
    super.initState();
    _playSequence();
  }

  void _playSequence() async {
    if (mounted) {
      setState(() {
        playing = true;
        inputIdx = 0;
      });
    }
    for (var i = 0; i < widget.sequence.length; i++) {
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() => nowPlaying = widget.sequence[i]);
      widget.onSpeak(widget.sequence[i]);
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => nowPlaying = null);
    }
    if (mounted) setState(() => playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return Column(
      children: [
        const SizedBox(height: 36),
        Text('🎤 가온 메아리', style: kr(22, color: t.ink)),
        Text(playing ? '잘 들어봐! 👂' : '들은 순서대로 눌러!',
            style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () {
            if (!playing) _playSequence();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
                color: playing ? const Color(0xFFB0C4D8) : t.accent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [BoxShadow(color: Color(0xCC2487DB), offset: Offset(0, 5))]),
            child: Text(playing ? '🔊 듣는 중...' : '🔊 다시 듣기', style: kr(18, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.sequence.length; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < inputIdx ? t.primary : Colors.white,
                  border: i < inputIdx ? null : Border.all(color: const Color(0x33000000)),
                ),
              ),
          ],
        ),
        const Spacer(),
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
          for (final b in buttons)
            GestureDetector(
              onTap: () {
                if (playing) return;
                if (b == widget.sequence[inputIdx]) {
                  sfx.good();
                  widget.onSpeak(b);
                  setState(() => inputIdx++);
                  if (inputIdx >= widget.sequence.length) {
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted) widget.onComplete();
                    });
                  }
                } else {
                  sfx.bad();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: nowPlaying == b ? t.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: chunky(t.shadow, y: 6)),
                child: Text(b,
                    style: kr(38, color: nowPlaying == b ? Colors.white : t.ink)),
              ),
            ),
        ]),
        const Spacer(),
      ],
    );
  }
}
