import 'package:flutter/material.dart';

import '../../core/audio.dart';
import '../../core/hangul.dart';
import '../../core/util.dart';
import '../../data/models.dart';
import '../../data/sprout_data.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../game_runtime.dart';
import '../helpers.dart';
import '../widgets.dart';

/// Distractor jamo of a given type, excluding the correct one.
List<String> distractJ(String correct, JamoType t, int n) {
  final pool = (t == JamoType.v
          ? kVowelSet
          : t == JamoType.b
              ? kBatchimSet
              : kConsonantSet)
      .where((x) => x != correct)
      .toList();
  return shuffled(pool).take(n).toList();
}

// ───────────────────────── 1. ASSEMBLE ─────────────────────────
class AssembleGame extends StatefulWidget {
  final GameRuntime rt;
  const AssembleGame(this.rt, {super.key});
  @override
  State<AssembleGame> createState() => _AssembleGameState();
}

class _AssembleGameState extends State<AssembleGame> {
  late Word w;
  late List<Jamo> seq;
  int idx = 0;
  List<String> tiles = [];
  bool done = false;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    w = rnd(sproutWords);
    seq = decomposeTyped(w.k);
    idx = 0;
    done = false;
    _refill();
    speech.speak(w.k);
  }

  void _refill() {
    final need = seq.map((s) => s.j).toSet();
    final extra = distractJ(seq[idx].j, seq[idx].t, 2);
    tiles = shuffled({...need, ...extra}.toList());
  }

  void _place() {
    idx++;
    if (idx >= seq.length) {
      setState(() => done = true);
      speech.speak(w.k);
      widget.rt.tally(w.k.length);
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) widget.rt.award(3, 'You built it!');
      });
    } else {
      _refill();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('자모를 순서대로 놓아 글자를 만들어요'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 90),
        Text(w.k, style: kr(46, color: rt.theme.ink)),
      ]),
      if (done)
        Text(w.k, style: kr(72, color: rt.theme.ink))
      else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < seq.length; i++)
              JamoSlot(
                theme: rt.theme,
                text: i < idx ? seq[i].j : '',
                filled: i < idx,
                current: i == idx,
              ),
          ],
        ),
      if (!done)
        optsWrap([
          for (final j in tiles)
            jamoOpt(rt, j, () {
              if (j == seq[idx].j) {
                sfx.good();
                _place();
                return true;
              }
              sfx.bad();
              return false;
            }),
        ]),
    ]);
  }
}

// ───────────────────────── 2. ADD BATCHIM ─────────────────────────
class AddBatchimGame extends StatefulWidget {
  final GameRuntime rt;
  const AddBatchimGame(this.rt, {super.key});
  @override
  State<AddBatchimGame> createState() => _AddBatchimGameState();
}

class _AddBatchimGameState extends State<AddBatchimGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late String base;
  late String cor;
  late List<String> opts;
  String filled = '?';

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(singleChar(batchimWords()));
    final d = decompose(w.k)!;
    base = compose(d[0], d[1], '');
    cor = d[2];
    opts = shuffled([cor, ...distractJ(cor, JamoType.b, 2)]);
    filled = '?';
    speech.speak(w.k);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('받침을 붙여 단어를 완성해요!'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.e, style: en(13, color: const Color(0xFFA6C79B), weight: FontWeight.w900)),
      ]),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          JamoSlot(theme: rt.theme, text: base, filled: true, current: false, width: 70),
          const SizedBox(width: 8),
          JamoSlot(
              theme: rt.theme,
              text: filled,
              filled: filled != '?',
              current: filled == '?'),
        ],
      ),
      optsWrap([
        for (final j in opts)
          jamoOpt(rt, j, () {
            if (j == cor) {
              sfx.good();
              setState(() => filled = cor);
              speech.speak(compose(decompose(w.k)![0], decompose(w.k)![1], cor));
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 750), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, '받침 master!') : _round();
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

// ───────────────────────── 3. CLOZE ─────────────────────────
class ClozeGame extends StatefulWidget {
  final GameRuntime rt;
  const ClozeGame(this.rt, {super.key});
  @override
  State<ClozeGame> createState() => _ClozeGameState();
}

class _ClozeGameState extends State<ClozeGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late List<Jamo> seq;
  late int bi;
  late List<String> opts;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(sproutWords);
    seq = decomposeTyped(w.k);
    bi = rndInt(seq.length);
    opts = shuffled([seq[bi].j, ...distractJ(seq[bi].j, seq[bi].t, 2)]);
    revealed = false;
    speech.speak(w.k);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('빠진 자모를 채워요'),
      BigCard(theme: rt.theme, children: [pic(w.p, size: 84)]),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var k = 0; k < seq.length; k++)
            JamoSlot(
              theme: rt.theme,
              text: (k == bi && !revealed) ? '?' : seq[k].j,
              filled: k != bi || revealed,
              current: k == bi && !revealed,
            ),
        ],
      ),
      optsWrap([
        for (final j in opts)
          jamoOpt(rt, j, () {
            if (j == seq[bi].j) {
              sfx.good();
              setState(() => revealed = true);
              speech.speak(w.k);
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, 'Nice!') : _round();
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

// ───────────────────────── 4. ORDER ─────────────────────────
class OrderGame extends StatefulWidget {
  final GameRuntime rt;
  const OrderGame(this.rt, {super.key});
  @override
  State<OrderGame> createState() => _OrderGameState();
}

class _OrderGameState extends State<OrderGame> {
  late Word w;
  late List<Jamo> seq;
  int idx = 0;
  late List<String> bag;
  Set<int> usedTiles = {};

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    w = rnd(singleChar(sproutWords));
    seq = decomposeTyped(w.k);
    idx = 0;
    usedTiles = {};
    bag = shuffled(seq.map((s) => s.j).toList());
    speech.speak(w.k);
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('자모를 순서대로 눌러요'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.k, style: kr(40, color: rt.theme.ink)),
      ]),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < seq.length; i++)
            JamoSlot(
              theme: rt.theme,
              text: i < idx ? seq[i].j : '',
              filled: i < idx,
              current: i == idx,
            ),
        ],
      ),
      optsWrap([
        for (var t = 0; t < bag.length; t++)
          if (!usedTiles.contains(t))
            jamoOpt(rt, bag[t], () {
              if (bag[t] == seq[idx].j) {
                sfx.good();
                setState(() {
                  usedTiles.add(t);
                  idx++;
                });
                if (idx >= seq.length) {
                  speech.speak(w.k);
                  widget.rt.tally(w.k.length);
                  Future.delayed(const Duration(milliseconds: 650), () {
                    if (mounted) widget.rt.award(3, 'Perfect order!');
                  });
                }
                return true;
              }
              sfx.bad();
              return false;
            }),
      ]),
    ]);
  }
}

// ───────────────────────── 5. DICTATION ─────────────────────────
class DictationGame extends StatefulWidget {
  final GameRuntime rt;
  const DictationGame(this.rt, {super.key});
  @override
  State<DictationGame> createState() => _DictationGameState();
}

class _DictationGameState extends State<DictationGame> {
  late Word w;
  late List<Jamo> seq;
  int idx = 0;
  List<String> tiles = [];
  bool done = false;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    final pool = singleChar([...byStage(1), ...byStage(2)]);
    w = rnd(pool);
    seq = decomposeTyped(w.k);
    idx = 0;
    done = false;
    _refill();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) speech.speak(w.k);
    });
  }

  void _refill() {
    final need = seq.map((s) => s.j).toSet();
    final extra = distractJ(seq[idx].j, seq[idx].t, 2);
    tiles = shuffled({...need, ...extra}.toList());
  }

  void _place() {
    idx++;
    if (idx >= seq.length) {
      setState(() => done = true);
      speech.speak(w.k);
      widget.rt.tally(w.k.length);
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) widget.rt.award(3, 'Great writing!');
      });
    } else {
      _refill();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('잘 듣고 글자를 만들어요'),
      SpeakButton(label: '🔊 다시 듣기', theme: rt.theme, onTap: () => speech.speak(w.k)),
      if (done)
        Text(w.k, style: kr(72, color: rt.theme.ink))
      else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < seq.length; i++)
              JamoSlot(
                theme: rt.theme,
                text: i < idx ? seq[i].j : '',
                filled: i < idx,
                current: i == idx,
              ),
          ],
        ),
      if (!done)
        optsWrap([
          for (final j in tiles)
            jamoOpt(rt, j, () {
              if (j == seq[idx].j) {
                sfx.good();
                _place();
                return true;
              }
              sfx.bad();
              return false;
            }),
        ]),
    ]);
  }
}

// ───────────────────────── 6. SOUND → JAMO ─────────────────────────
class SoundGame extends StatefulWidget {
  final GameRuntime rt;
  const SoundGame(this.rt, {super.key});
  @override
  State<SoundGame> createState() => _SoundGameState();
}

class _SoundGameState extends State<SoundGame> {
  static const T = 6;
  int i = 0;
  late JamoInfo j;
  late List<JamoInfo> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    j = rnd(kJamoFriends);
    opts = shuffled([j, ...sample(kJamoFriends, 2, j)]);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) speech.speak('${j.name}. ${j.sound}');
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('소리 나는 자모를 골라요'),
      SpeakButton(
          label: '🔊 "${j.sound}"',
          theme: rt.theme,
          onTap: () => speech.speak('${j.name}. ${j.sound}')),
      optsWrap([
        for (final x in opts)
          jamoOpt(rt, x.l, () {
            if (x == j) {
              sfx.good();
              speech.speak(j.name);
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
          }),
      ]),
    ]);
  }
}

// ───────────────────────── 7. FIRST CHO ─────────────────────────
class FirstChoGame extends StatefulWidget {
  final GameRuntime rt;
  const FirstChoGame(this.rt, {super.key});
  @override
  State<FirstChoGame> createState() => _FirstChoGameState();
}

class _FirstChoGameState extends State<FirstChoGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late String cor;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(singleChar(sproutWords));
    cor = choOf(w.k);
    opts = shuffled([cor, ...distractJ(cor, JamoType.c, 2)]);
    speech.speak(w.k);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('첫소리는 무엇일까요?'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.k, style: kr(40, color: rt.theme.ink)),
      ]),
      optsWrap([
        for (final j in opts)
          jamoOpt(rt, j, () {
            if (j == cor) {
              sfx.good();
              speech.speak(w.k);
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, '초성 master!') : _round();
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

// ───────────────────────── 8. FIND BATCHIM ─────────────────────────
class FindBatchimGame extends StatefulWidget {
  final GameRuntime rt;
  const FindBatchimGame(this.rt, {super.key});
  @override
  State<FindBatchimGame> createState() => _FindBatchimGameState();
}

class _FindBatchimGameState extends State<FindBatchimGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late String cor;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(singleChar(batchimWords()));
    cor = jongOf(w.k);
    opts = shuffled([cor, ...distractJ(cor, JamoType.b, 2)]);
    speech.speak(w.k);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('받침은 무엇일까요?'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.k, style: kr(40, color: rt.theme.ink)),
      ]),
      optsWrap([
        for (final j in opts)
          jamoOpt(rt, j, () {
            if (j == cor) {
              sfx.good();
              speech.speak(w.k);
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, '받침 master!') : _round();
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

// ───────────────────────── 9. VOWEL SWAP ─────────────────────────
class VowelSwapGame extends StatefulWidget {
  final GameRuntime rt;
  const VowelSwapGame(this.rt, {super.key});
  @override
  State<VowelSwapGame> createState() => _VowelSwapGameState();
}

class _VowelSwapGameState extends State<VowelSwapGame> {
  static const T = 5;
  int i = 0;
  late MinPair mp;
  late List<String> opts;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    mp = rnd(sproutMinPairs);
    opts = shuffled([mp.v, ...distractJ(mp.v, JamoType.v, 2)]);
    revealed = false;
    speech.speak(mp.f);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('모음을 바꿔 새 단어를 만들어요!'),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(mp.f, style: kr(56, color: rt.theme.ink)),
          Text(' → ', style: kr(34, color: const Color(0xFFA6C79B))),
          JamoSlot(
              theme: rt.theme,
              text: revealed ? mp.t : '?',
              filled: revealed,
              current: !revealed,
              width: 70),
        ],
      ),
      Prompt('${mp.fp} → ${mp.tp} (${mp.t})'),
      optsWrap([
        for (final j in opts)
          jamoOpt(rt, j, () {
            if (j == mp.v) {
              sfx.good();
              setState(() => revealed = true);
              speech.speak('${mp.f}... ${mp.t}');
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 800), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, 'Smart swap!') : _round();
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

// ───────────────────────── 10. SORT BY BATCHIM ─────────────────────────
class SortBGame extends StatefulWidget {
  final GameRuntime rt;
  const SortBGame(this.rt, {super.key});
  @override
  State<SortBGame> createState() => _SortBGameState();
}

class _SortBGameState extends State<SortBGame> {
  static const T = 6;
  int i = 0;
  late List<Word> items;
  late Word w;
  late bool has;

  @override
  void initState() {
    super.initState();
    items = [...singleChar(byStage(0)), ...singleChar(batchimWords())];
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(items);
    has = hasBatchim(w.k);
    speech.speak(w.k);
    setState(() {});
  }

  void _answer(bool pick) {
    if (pick == has) {
      sfx.good();
      speech.speak(w.k);
      widget.rt.tally(1);
      i++;
      Future.delayed(const Duration(milliseconds: 600), () {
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
      const Prompt('받침이 있어요, 없어요?'),
      BigCard(theme: rt.theme, children: [
        pic(w.p, size: 84),
        Text(w.k, style: kr(40, color: rt.theme.ink)),
      ]),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _bin(rt, '🧱', '받침 있어', () => _answer(true)),
          const SizedBox(width: 16),
          _bin(rt, '⬜', '받침 없어', () => _answer(false)),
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

// ───────────────────────── 11. SYLLABLES ─────────────────────────
class SyllablesGame extends StatefulWidget {
  final GameRuntime rt;
  const SyllablesGame(this.rt, {super.key});
  @override
  State<SyllablesGame> createState() => _SyllablesGameState();
}

class _SyllablesGameState extends State<SyllablesGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late int cor;
  late List<int> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    w = rnd(multiChar(sproutWords));
    cor = w.k.length;
    final set = {cor, 2, 3, 4}.toList()..sort();
    opts = shuffled(set.take(3).toList());
    if (!opts.contains(cor)) opts[0] = cor;
    speech.speak(w.k);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('글자가 몇 개일까요?'),
      BigCard(theme: rt.theme, children: [
        Text(w.k.split('').join(' · '), style: kr(56, color: rt.theme.ink)),
        Text(w.e, style: en(13, color: const Color(0xFFA6C79B), weight: FontWeight.w900)),
      ]),
      optsWrap([
        for (final n in shuffled(opts))
          jamoOpt(rt, '$n', () {
            if (n == cor) {
              sfx.good();
              speech.speak(w.k);
              widget.rt.tally(1);
              i++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                i >= T ? widget.rt.award(3, 'Good counting!') : _round();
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

// ───────────────────────── 12. COMBINE ─────────────────────────
class CombineGame extends StatefulWidget {
  final GameRuntime rt;
  const CombineGame(this.rt, {super.key});
  @override
  State<CombineGame> createState() => _CombineGameState();
}

class _CombineGameState extends State<CombineGame> {
  static const T = 6;
  int i = 0;
  late Word w;
  late List<Word> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, i);
    final pool = multiChar(sproutWords).where((x) => x.k.length == 2).toList();
    w = rnd(pool);
    opts = shuffled([w, ...sample(pool, 2, w)]);
    speech.speak('${w.k[0]}... ${w.k[1]}');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('두 글자를 합치면?'),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(w.k[0], style: kr(56, color: rt.theme.ink)),
          Text(' + ', style: kr(34, color: const Color(0xFFA6C79B))),
          Text(w.k[1], style: kr(56, color: rt.theme.ink)),
          Text(' = ', style: kr(34, color: const Color(0xFFA6C79B))),
          Text('?', style: kr(56, color: rt.theme.ink)),
        ],
      ),
      BigCard(theme: rt.theme, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), children: [
        pic(w.p, size: 70),
      ]),
      optsWrap([
        for (final x in opts)
          AnswerButton(
            theme: rt.theme,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
            onPressed: () {
              if (x == w) {
                sfx.good();
                speech.speak(w.k);
                widget.rt.tally(2);
                i++;
                Future.delayed(const Duration(milliseconds: 700), () {
                  if (!mounted) return;
                  i >= T ? widget.rt.award(3, 'Nice combo!') : _round();
                });
                return true;
              }
              sfx.bad();
              return false;
            },
            child: Text(x.k, style: kr(30, color: rt.theme.ink)),
          ),
      ]),
    ]);
  }
}
