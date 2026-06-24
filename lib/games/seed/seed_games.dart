import 'package:flutter/material.dart';

import '../../core/audio.dart';
import '../../core/util.dart';
import '../../data/models.dart';
import '../../data/seed_data.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../game_runtime.dart';
import '../helpers.dart';
import '../widgets.dart';

/// The free-play working pool (MVP sets POOL = WORDS in free mode).
const List<Word> _pool = seedWords;

// ───────────────────────── 1. LISTEN ─────────────────────────
class ListenGame extends StatefulWidget {
  final GameRuntime rt;
  const ListenGame(this.rt, {super.key});
  @override
  State<ListenGame> createState() => _ListenGameState();
}

class _ListenGameState extends State<ListenGame> {
  static const T = 6;
  int i = 0;
  late Word tg;
  late List<Word> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    tg = rnd(_pool);
    opts = shuffled([tg, ...sample(_pool, 2, tg)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(tg.k);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('어떤 그림일까요?'),
      SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(tg.k)),
      optsWrap([
        for (final w in opts)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              if (w == tg) {
                sfx.good();
                speech.speak(tg.k);
                widget.rt.tally(1);
                i++;
                Future.delayed(const Duration(milliseconds: 720), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'You found them all!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: pic(w.p, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 2. PIC → SOUND ─────────────────────────
class Pic2SoundGame extends StatefulWidget {
  final GameRuntime rt;
  const Pic2SoundGame(this.rt, {super.key});
  @override
  State<Pic2SoundGame> createState() => _Pic2SoundGameState();
}

class _Pic2SoundGameState extends State<Pic2SoundGame> {
  static const T = 8;
  int i = 0;
  late List<Word> set;
  final Set<String> done = {};

  @override
  void initState() {
    super.initState();
    set = shuffled(_pool).take(8).toList();
    widget.rt.setDots(set.length < T ? set.length : T, 0);
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('그림을 눌러 단어를 들어봐요!'),
      optsWrap([
        for (final w in set)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              sfx.tap(600);
              speech.speak(w.k);
              if (!done.contains(w.k)) {
                done.add(w.k);
                widget.rt.tally(1);
                i++;
                final cap = set.length < T ? set.length : T;
                widget.rt.setDots(cap, i);
                if (i >= cap) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted) widget.rt.award(3, 'Nice listening!');
                  });
                }
                return true;
              }
              return true;
            },
            child: pic(w.p, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 3. MEMORY ─────────────────────────
class MemoryGame extends StatefulWidget {
  final GameRuntime rt;
  const MemoryGame(this.rt, {super.key});
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> {
  late List<Word> picks;
  late List<Word> cards; // 6 cards (3 pairs)
  final Set<int> flipped = {};
  final Set<int> matched = {};
  List<int> open = [];
  bool lock = false;
  int m = 0;

  @override
  void initState() {
    super.initState();
    widget.rt.setDots(3, 0);
    picks = sample(_pool, 3);
    cards = shuffled([...picks, ...picks]);
  }

  void _tap(int idx) {
    if (lock || flipped.contains(idx) || matched.contains(idx)) return;
    sfx.tap(520);
    setState(() {
      flipped.add(idx);
      open.add(idx);
    });
    if (open.length == 2) {
      lock = true;
      final a = open[0], b = open[1];
      if (cards[a].k == cards[b].k) {
        Future.delayed(const Duration(milliseconds: 420), () {
          if (!mounted) return;
          sfx.good();
          speech.speak(cards[a].k);
          widget.rt.tally(1);
          setState(() {
            matched.addAll(open);
            open = [];
            lock = false;
            m++;
          });
          widget.rt.setDots(3, m);
          if (m == 3) {
            Future.delayed(const Duration(milliseconds: 550), () {
              if (mounted) widget.rt.award(3, 'All matched!');
            });
          }
        });
      } else {
        sfx.bad();
        Future.delayed(const Duration(milliseconds: 740), () {
          if (!mounted) return;
          setState(() {
            flipped.removeAll(open);
            open = [];
            lock = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('같은 그림을 찾아요'),
      SizedBox(
        width: 300,
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (var idx = 0; idx < cards.length; idx++)
              _card(rt, idx),
          ],
        ),
      ),
    ]);
  }

  Widget _card(GameRuntime rt, int idx) {
    final isUp = flipped.contains(idx) || matched.contains(idx);
    return GestureDetector(
      onTap: () => _tap(idx),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: matched.contains(idx) ? const Color(0xFFEAFBE3) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: chunky(rt.theme.shadow, y: 6),
        ),
        child: Text(isUp ? cards[idx].p : '❓',
            style: const TextStyle(fontSize: 40)),
      ),
    );
  }
}

// ───────────────────────── 4. POP ─────────────────────────
class PopGame extends StatefulWidget {
  final GameRuntime rt;
  const PopGame(this.rt, {super.key});
  @override
  State<PopGame> createState() => _PopGameState();
}

class _PopGameState extends State<PopGame> {
  static const T = 6;
  int i = 0;
  late Word tg;
  late List<Word> set;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    tg = rnd(_pool);
    set = shuffled([tg, ...sample(_pool, 3, tg)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(tg.k);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    const fieldW = 360.0;
    final gap = (fieldW - 88) / (set.length > 1 ? set.length - 1 : 1);
    return gameStage([
      const Prompt('소리 나는 풍선을 터뜨려요!'),
      SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(tg.k)),
      SizedBox(
        width: fieldW,
        height: 280,
        child: Stack(
          children: [
            for (var idx = 0; idx < set.length; idx++)
              Positioned(
                left: 8 + idx * gap,
                top: 30 + (idx % 2) * 120,
                child: _balloon(rt, set[idx], idx),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _balloon(GameRuntime rt, Word w, int idx) {
    final color = AppColors.confetti[idx % AppColors.confetti.length];
    return AnswerButton(
      theme: rt.theme,
      width: 80,
      height: 100,
      radius: 999,
      onPressed: () {
        if (w == tg) {
          sfx.good();
          speech.speak(tg.k);
          widget.rt.tally(1);
          i++;
          Future.delayed(const Duration(milliseconds: 640), () {
            if (!mounted) return;
            i >= T ? widget.rt.award(3, 'Pop pop! Done!') : _round();
          });
          return true;
        }
        sfx.bad();
        return false;
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: Center(child: pic(w.p, size: 42)),
      ),
    );
  }
}

// ───────────────────────── 5. FIND ─────────────────────────
class FindGame extends StatefulWidget {
  final GameRuntime rt;
  const FindGame(this.rt, {super.key});
  @override
  State<FindGame> createState() => _FindGameState();
}

class _FindGameState extends State<FindGame> {
  static const T = 6;
  int i = 0;
  late List<Word> set;
  late Word tg;
  late List<Offset> spots;
  final Set<int> gone = {};

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    set = sample(_pool, 8);
    tg = rnd(set);
    gone.clear();
    const w = 320.0, h = 300.0;
    spots = [];
    for (var s = 0; s < set.length; s++) {
      double x = 0, y = 0;
      var tr = 0;
      do {
        x = 8 + rndDouble() * (w - 56);
        y = 8 + rndDouble() * (h - 56);
        tr++;
      } while (tr < 30 &&
          spots.any((p) => (p.dx - x).abs() < 50 && (p.dy - y).abs() < 50));
      spots.add(Offset(x, y));
    }
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(tg.k);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('숨은 그림을 찾아요!'),
      SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(tg.k)),
      SizedBox(
        width: 320,
        height: 300,
        child: Stack(
          children: [
            for (var idx = 0; idx < set.length; idx++)
              if (!gone.contains(idx))
                Positioned(
                  left: spots[idx].dx,
                  top: spots[idx].dy,
                  child: GestureDetector(
                    onTap: () {
                      if (set[idx] == tg) {
                        sfx.good();
                        speech.speak(tg.k);
                        widget.rt.tally(1);
                        setState(() => gone.add(idx));
                        i++;
                        Future.delayed(const Duration(milliseconds: 640), () {
                          if (!mounted) return;
                          i >= T ? widget.rt.award(3, 'Sharp eyes!') : _round();
                        });
                      } else {
                        sfx.bad();
                      }
                    },
                    child: pic(set[idx].p, size: 44),
                  ),
                ),
          ],
        ),
      ),
    ]);
  }
}

// ───────────────────────── 6. SHADOW ─────────────────────────
class ShadowGame extends StatefulWidget {
  final GameRuntime rt;
  const ShadowGame(this.rt, {super.key});
  @override
  State<ShadowGame> createState() => _ShadowGameState();
}

class _ShadowGameState extends State<ShadowGame> {
  static const T = 6;
  int i = 0;
  late Word tg;
  late List<Word> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    tg = rnd(_pool);
    opts = shuffled([tg, ...sample(_pool, 2, tg)]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('그림자의 친구를 찾아요'),
      // Silhouette of the target.
      ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xFF2B2350), BlendMode.srcATop),
        child: pic(tg.p, size: 88),
      ),
      optsWrap([
        for (final w in opts)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              if (w == tg) {
                sfx.good();
                speech.speak(tg.k);
                widget.rt.tally(1);
                i++;
                Future.delayed(const Duration(milliseconds: 700), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'Great match!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: pic(w.p, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 7. SAY ─────────────────────────
class SayGame extends StatefulWidget {
  final GameRuntime rt;
  const SayGame(this.rt, {super.key});
  @override
  State<SayGame> createState() => _SayGameState();
}

class _SayGameState extends State<SayGame> {
  late List<Word> set;
  int i = 0;

  @override
  void initState() {
    super.initState();
    set = shuffled(_pool).take(6).toList();
    _round();
  }

  void _round() {
    widget.rt.setDots(set.length, i);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) speech.speak(set[i].k);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    final w = set[i];
    return gameStage([
      const Prompt('듣고 따라 말해요'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.k, style: kr(40, color: rt.theme.ink)),
        Text(w.e, style: en(13, color: const Color(0xFFA6C79B), weight: FontWeight.w900)),
      ]),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(w.k)),
          const SizedBox(width: 12),
          ChunkyButton(
            onTap: () {
              sfx.tap(880);
              widget.rt.tally(1);
              i++;
              if (i >= set.length) {
                widget.rt.award(3, 'Nice speaking!');
              } else {
                _round();
              }
            },
            color: AppColors.sun,
            shadowColor: const Color(0xCCD9A300),
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text('따라 말했어요 ⭐', style: kr(20, color: rt.theme.ink)),
          ),
        ],
      ),
    ]);
  }
}

// ───────────────────────── 8. COUNT ─────────────────────────
class CountGame extends StatefulWidget {
  final GameRuntime rt;
  const CountGame(this.rt, {super.key});
  @override
  State<CountGame> createState() => _CountGameState();
}

class _CountGameState extends State<CountGame> {
  static const T = 6;
  int i = 0;
  late int n;
  late String item;
  late NumWord tg;
  late List<NumWord> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    n = 1 + rndInt(5);
    item = rnd(_pool).p;
    tg = seedNums[n - 1];
    opts = shuffled([tg, ...sample(seedNums, 2, tg)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak('$n개');
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('몇 개일까요?'),
      Wrap(
        spacing: 4,
        alignment: WrapAlignment.center,
        children: [for (var k = 0; k < n; k++) pic(item, size: 48)],
      ),
      optsWrap([
        for (final num in opts)
          textOpt(rt, num.k, () {
            if (num == tg) {
              sfx.good();
              speech.speak(tg.k);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, 'Great counting!') : _round();
              });
              return true;
            }
            sfx.bad();
            return false;
          }),
      ]),
    ]);
  }
}

// ───────────────────────── 9. PAINT ─────────────────────────
class PaintGame extends StatefulWidget {
  final GameRuntime rt;
  const PaintGame(this.rt, {super.key});
  @override
  State<PaintGame> createState() => _PaintGameState();
}

class _PaintGameState extends State<PaintGame> {
  late List<PaintColor> seq;
  late Word target;
  int step = 0;
  bool solved = false;
  final List<int?> cellColors = List<int?>.filled(9, null);

  @override
  void initState() {
    super.initState();
    seq = shuffled(seedPaintColors);
    target = rnd(_pool);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _ask();
    });
  }

  void _ask() {
    if (step >= seq.length) {
      setState(() => solved = true);
      sfx.good();
      speech.speak(target.k);
      widget.rt.tally(1);
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) widget.rt.award(3, 'Pretty picture!');
      });
      return;
    }
    speech.speak(seq[step].k);
    setState(() {});
  }

  void _swatch(PaintColor col) {
    if (solved || step >= seq.length) return;
    if (col.k == seq[step].k) {
      // fill up to 2 empty cells
      var filled = 0;
      for (var k = 0; k < cellColors.length && filled < 2; k++) {
        if (cellColors[k] == null) {
          cellColors[k] = col.color;
          filled++;
        }
      }
      sfx.tap(660);
      step++;
      setState(() {});
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _ask();
      });
    } else {
      sfx.bad();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    final cur = step < seq.length ? seq[step].k : '';
    return gameStage([
      const Prompt('들리는 색을 칠해 그림을 완성해요!'),
      SizedBox(
        width: 240,
        height: 240,
        child: solved
            ? Center(child: pic(target.p, size: 120))
            : GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final c in cellColors)
                    Container(
                      decoration: BoxDecoration(
                        color: c == null ? Colors.white : Color(c),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: chunky(rt.theme.shadow, y: 4),
                      ),
                    ),
                ],
              ),
      ),
      if (!solved)
        SpeakButton(label: '🔊 $cur', theme: rt.theme, onTap: () => speech.speak(cur)),
      if (!solved)
        optsWrap([
          for (final col in seedPaintColors)
            GestureDetector(
              onTap: () => _swatch(col),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Color(col.color),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: chunky(rt.theme.shadow, y: 6),
                ),
              ),
            ),
        ]),
    ]);
  }
}

// ───────────────────────── 10. ODD ONE OUT ─────────────────────────
class OddGame extends StatefulWidget {
  final GameRuntime rt;
  const OddGame(this.rt, {super.key});
  @override
  State<OddGame> createState() => _OddGameState();
}

class _OddGameState extends State<OddGame> {
  static const T = 6;
  int i = 0;
  late Word diff;
  late List<Word> cells;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    final base = rnd(_pool);
    var d = rnd(_pool);
    var g = 0;
    while (d == base && g < 10) {
      d = rnd(_pool);
      g++;
    }
    diff = d;
    cells = shuffled([base, base, base, diff]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('다른 그림은 어느 거예요?'),
      optsWrap([
        for (final w in cells)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              if (w == diff) {
                sfx.good();
                speech.speak(diff.k);
                widget.rt.tally(1);
                i++;
                Future.delayed(const Duration(milliseconds: 700), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'Good eyes!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: pic(w.p, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 11. SORT ─────────────────────────
class SortGame extends StatefulWidget {
  final GameRuntime rt;
  const SortGame(this.rt, {super.key});
  @override
  State<SortGame> createState() => _SortGameState();
}

class _SortGameState extends State<SortGame> {
  static const T = 6;
  static const aT = '동물';
  static const bT = '음식';
  int i = 0;
  late List<Word> items;
  late Word w;

  @override
  void initState() {
    super.initState();
    items = [...seedByTheme(aT), ...seedByTheme(bT)];
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(items);
    speech.speak(w.k);
    setState(() {});
  }

  void _answer(String theme) {
    if (theme == w.t) {
      sfx.good();
      speech.speak(w.k);
      widget.rt.tally(1);
      i++;
      Future.delayed(const Duration(milliseconds: 550), () {
        if (!mounted) return;
        i >= T ? widget.rt.award(3, 'Well sorted!') : _round();
      });
    } else {
      sfx.bad();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('어디에 넣을까요?'),
      BigCard(theme: rt.theme, children: [pic(w.p, size: 84)]),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _bin(rt, '🐾', '동물', () => _answer(aT)),
          const SizedBox(width: 16),
          _bin(rt, '🍎', '음식', () => _answer(bT)),
        ],
      ),
    ]);
  }

  Widget _bin(GameRuntime rt, String em, String label, VoidCallback onTap) =>
      ChunkyButton(
        onTap: onTap,
        radius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shadowColor: rt.theme.shadow,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(em, style: const TextStyle(fontSize: 30)),
            Text(label, style: kr(18, color: rt.theme.ink)),
          ],
        ),
      );
}

// ───────────────────────── 12. SEQUENCE ─────────────────────────
class SequenceGame extends StatefulWidget {
  final GameRuntime rt;
  const SequenceGame(this.rt, {super.key});
  @override
  State<SequenceGame> createState() => _SequenceGameState();
}

class _SequenceGameState extends State<SequenceGame> {
  late List<RoutineStep> seq;
  late List<RoutineStep> order;
  int placed = 0;
  final Set<int> used = {};

  @override
  void initState() {
    super.initState();
    seq = seedRoutine.take(4).toList();
    order = shuffled(seq);
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('하루 순서대로 눌러요!'),
      // Filled slots so far.
      SizedBox(
        height: 80,
        child: optsWrap([
          for (var k = 0; k < placed; k++)
            Container(
              width: 70,
              height: 70,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEAFBE3),
                borderRadius: BorderRadius.circular(18),
                boxShadow: chunky(rt.theme.shadow, y: 5),
              ),
              child: pic(seq[k].p, size: 36),
            ),
        ]),
      ),
      optsWrap([
        for (var idx = 0; idx < order.length; idx++)
          if (!used.contains(idx))
            AnswerButton(
              theme: rt.theme,
              width: 80,
              height: 80,
              onPressed: () {
                if (order[idx] == seq[placed]) {
                  sfx.tap(660);
                  speech.speak(order[idx].k);
                  setState(() {
                    used.add(idx);
                    placed++;
                  });
                  if (placed >= seq.length) {
                    sfx.good();
                    widget.rt.tally(1);
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted) widget.rt.award(3, 'Perfect order!');
                    });
                  }
                  return true;
                }
                sfx.bad();
                return false;
              },
              child: pic(order[idx].p, size: 40),
            ),
      ]),
    ]);
  }
}

// ───────────────────────── 13. SONG BLANK ─────────────────────────
class SongGame extends StatefulWidget {
  final GameRuntime rt;
  const SongGame(this.rt, {super.key});
  @override
  State<SongGame> createState() => _SongGameState();
}

class _SongGameState extends State<SongGame> {
  static const T = 5;
  int i = 0;
  late Word tg;
  late List<Word> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    tg = rnd(_pool);
    opts = shuffled([tg, ...sample(_pool, 2, tg)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(tg.k);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('🎵 노래의 빠진 말을 골라요'),
      BigCard(theme: rt.theme, children: [
        pic(tg.p, size: 84),
        Text('🎵 ___ 🎵', style: kr(34, color: rt.theme.ink)),
      ]),
      SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(tg.k)),
      optsWrap([
        for (final w in opts)
          textOpt(rt, w.k, () {
            if (w == tg) {
              sfx.good();
              speech.speak(tg.k);
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, 'La la la!') : _round();
              });
              return true;
            }
            sfx.bad();
            return false;
          }),
      ]),
    ]);
  }
}

// ───────────────────────── 14. SOUND MATCH ─────────────────────────
class SoundMatchGame extends StatefulWidget {
  final GameRuntime rt;
  const SoundMatchGame(this.rt, {super.key});
  @override
  State<SoundMatchGame> createState() => _SoundMatchGameState();
}

class _SoundMatchGameState extends State<SoundMatchGame> {
  static const T = 6;
  int i = 0;
  late AnimalSound tg;
  late List<AnimalSound> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    tg = rnd(seedSounds);
    opts = shuffled([tg, ...sample(seedSounds, 2, tg)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(tg.s);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('누구 소리일까요?'),
      SpeakButton(label: '🔊 "${tg.s}"', theme: rt.theme, onTap: () => speech.speak(tg.s)),
      optsWrap([
        for (final s in opts)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              if (s == tg) {
                sfx.good();
                speech.speak(tg.k);
                widget.rt.tally(1);
                i++;
                Future.delayed(const Duration(milliseconds: 700), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'Good ears!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: pic(s.p, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 15. ASSOC ─────────────────────────
class AssocGame extends StatefulWidget {
  final GameRuntime rt;
  const AssocGame(this.rt, {super.key});
  @override
  State<AssocGame> createState() => _AssocGameState();
}

class _AssocGameState extends State<AssocGame> {
  static const T = 6;
  int i = 0;
  late AssocPair pr;
  late List<AssocPair> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    pr = rnd(seedPairs);
    opts = shuffled([pr, ...sample(seedPairs, 2, pr)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak(pr.ak);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('짝꿍을 찾아요!'),
      BigCard(theme: rt.theme, children: [
        pic(pr.a, size: 84),
        Text(pr.ak, style: kr(34, color: rt.theme.ink)),
      ]),
      optsWrap([
        for (final p in opts)
          AnswerButton(
            theme: rt.theme,
            width: 92,
            height: 92,
            onPressed: () {
              if (p == pr) {
                sfx.good();
                speech.speak('${pr.ak}하고 ${pr.bk}');
                widget.rt.tally(1);
                i++;
                Future.delayed(const Duration(milliseconds: 750), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'Good pairs!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: pic(p.b, size: 44),
          ),
      ]),
    ]);
  }
}

// ───────────────────────── 16. COMPARE ─────────────────────────
class CompareGame extends StatefulWidget {
  final GameRuntime rt;
  const CompareGame(this.rt, {super.key});
  @override
  State<CompareGame> createState() => _CompareGameState();
}

class _CompareGameState extends State<CompareGame> {
  static const T = 6;
  int i = 0;
  late String item;
  late int a;
  late int b;
  late String more; // 'L' or 'R'

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    item = rnd(_pool).p;
    a = 1 + rndInt(5);
    b = 1 + rndInt(5);
    while (b == a) {
      b = 1 + rndInt(5);
    }
    more = a > b ? 'L' : 'R';
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak('어느 쪽이 더 많아요?');
    });
    setState(() {});
  }

  void _answer(String side) {
    if (side == more) {
      sfx.good();
      speech.speak('많아요');
      widget.rt.tally(1);
      i++;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        i >= T ? widget.rt.award(3, 'Smart!') : _round();
      });
    } else {
      sfx.bad();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('어느 쪽이 더 많아요?'),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _group(rt, a, 'L'),
          const SizedBox(width: 16),
          _group(rt, b, 'R'),
        ],
      ),
    ]);
  }

  Widget _group(GameRuntime rt, int count, String side) => AnswerButton(
        theme: rt.theme,
        width: 150,
        height: 150,
        padding: const EdgeInsets.all(10),
        onPressed: () {
          _answer(side);
          return side == more;
        },
        child: Wrap(
          spacing: 2,
          runSpacing: 2,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [for (var k = 0; k < count; k++) pic(item, size: 30)],
        ),
      );
}

// ───────────────────────── 17. PUZZLE ─────────────────────────
class PuzzleGame extends StatefulWidget {
  final GameRuntime rt;
  const PuzzleGame(this.rt, {super.key});
  @override
  State<PuzzleGame> createState() => _PuzzleGameState();
}

class _PuzzleGameState extends State<PuzzleGame> {
  static const double sz = 220;
  late Word w;
  late List<int> order; // order[pos] = original quadrant index
  int sel = -1;
  bool solved = false;

  @override
  void initState() {
    super.initState();
    w = rnd(_pool);
    do {
      order = shuffled([0, 1, 2, 3]);
    } while (_sorted(order));
  }

  bool _sorted(List<int> o) {
    for (var k = 0; k < o.length; k++) {
      if (o[k] != k) return false;
    }
    return true;
  }

  void _tap(int pos) {
    if (solved) return;
    if (sel == -1) {
      setState(() => sel = pos);
    } else if (sel == pos) {
      setState(() => sel = -1);
    } else {
      final tmp = order[sel];
      order[sel] = order[pos];
      order[pos] = tmp;
      sfx.tap(520);
      setState(() => sel = -1);
      if (_sorted(order)) {
        solved = true;
        sfx.good();
        speech.speak(w.k);
        widget.rt.tally(1);
        Future.delayed(const Duration(milliseconds: 550), () {
          if (mounted) widget.rt.award(3, 'You did it!');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    const ts = sz / 2;
    return gameStage([
      const Prompt('조각을 눌러 바꿔 그림을 맞춰요!'),
      SizedBox(
        width: sz,
        height: sz,
        child: solved
            ? Center(child: pic(w.p, size: sz * 0.78))
            : GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children: [
                  for (var pos = 0; pos < 4; pos++)
                    _tile(rt, pos, order[pos], ts),
                ],
              ),
      ),
      SpeakButton(label: '🔊 힌트', theme: rt.theme, onTap: () => speech.speak(w.k)),
    ]);
  }

  Widget _tile(GameRuntime rt, int pos, int quad, double ts) {
    // quadrant -> source row/col in the full emoji.
    final col = quad % 2;
    final row = quad ~/ 2;
    return GestureDetector(
      onTap: () => _tap(pos),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: sel == pos ? AppColors.orange : const Color(0xFFB8D9AC),
            width: 3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ClipRect(
          child: OverflowBox(
            maxWidth: sz,
            maxHeight: sz,
            alignment: Alignment(col == 0 ? -1 : 1, row == 0 ? -1 : 1),
            child: SizedBox(
              width: sz,
              height: sz,
              child: Center(
                child: Text(w.p,
                    style: TextStyle(fontSize: sz * 0.78, height: 1)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── dispatcher ─────────────────────────
Widget buildSeedGame(String id, GameRuntime rt) {
  switch (id) {
    case 'listen':
      return ListenGame(rt);
    case 'pic2sound':
      return Pic2SoundGame(rt);
    case 'memory':
      return MemoryGame(rt);
    case 'pop':
      return PopGame(rt);
    case 'find':
      return FindGame(rt);
    case 'shadow':
      return ShadowGame(rt);
    case 'say':
      return SayGame(rt);
    case 'count':
      return CountGame(rt);
    case 'paint':
      return PaintGame(rt);
    case 'odd':
      return OddGame(rt);
    case 'sort':
      return SortGame(rt);
    case 'sequence':
      return SequenceGame(rt);
    case 'song':
      return SongGame(rt);
    case 'soundmatch':
      return SoundMatchGame(rt);
    case 'assoc':
      return AssocGame(rt);
    case 'compare':
      return CompareGame(rt);
    case 'puzzle':
      return PuzzleGame(rt);
    default:
      return const SizedBox.shrink();
  }
}
