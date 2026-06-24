import 'package:flutter/material.dart';

import '../../core/audio.dart';
import '../../core/hangul.dart';
import '../../core/util.dart';
import '../../data/tree_data.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../game_runtime.dart';
import '../helpers.dart';
import '../widgets.dart';

/// Tree (큰나무) track mini-games — ported from MonsterHangul_C_v1.html.

// ───────────────────────── 1. ORDER ─────────────────────────
class OrderGame extends StatefulWidget {
  final GameRuntime rt;
  const OrderGame(this.rt, {super.key});
  @override
  State<OrderGame> createState() => _OrderGameState();
}

class _OrderGameState extends State<OrderGame> {
  static const T = 4;
  int done = 0;
  final List<String> used = [];
  late String sent;
  late List<String> words;
  int idx = 0;
  late List<String> bag;
  Set<int> usedTiles = {};

  @override
  void initState() {
    super.initState();
    _round();
  }

  String _pick() {
    String s;
    do {
      s = rnd(treeSents);
    } while (used.contains(s) && used.length < treeSents.length);
    used.add(s);
    return s;
  }

  void _round() {
    widget.rt.setDots(T, done);
    sent = _pick();
    words = sent.split(' ');
    idx = 0;
    usedTiles = {};
    bag = shuffled(words);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('단어를 순서대로 놓아 문장을 만들어요'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < words.length; i++)
            JamoSlot(
              theme: rt.theme,
              text: i < idx ? words[i] : '',
              filled: i < idx,
              current: i == idx,
              width: 96,
            ),
        ],
      ),
      optsWrap([
        for (var t = 0; t < bag.length; t++)
          if (!usedTiles.contains(t))
            textOpt(rt, bag[t], () {
              if (bag[t] == words[idx]) {
                sfx.good();
                setState(() {
                  usedTiles.add(t);
                  idx++;
                });
                if (idx >= words.length) {
                  speech.speak(sent);
                  widget.rt.tally(1);
                  done++;
                  Future.delayed(const Duration(milliseconds: 750), () {
                    if (!mounted) return;
                    done >= T ? widget.rt.award(3, '문장 완성!') : _round();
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

// ───────────────────────── 2. CLOZE ─────────────────────────
class ClozeGame extends StatefulWidget {
  final GameRuntime rt;
  const ClozeGame(this.rt, {super.key});
  @override
  State<ClozeGame> createState() => _ClozeGameState();
}

class _ClozeGameState extends State<ClozeGame> {
  static const T = 5;
  int done = 0;
  final List<String> used = [];
  late List<String> words;
  late int bi;
  late String ans;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    String s;
    do {
      s = rnd(treeSents);
    } while (used.contains(s) && used.length < treeSents.length);
    used.add(s);
    words = s.split(' ');
    bi = rndInt(words.length);
    ans = words[bi];
    final distract = shuffled(
      treeSents.join(' ').split(' ').where((w) => w != ans).toList(),
    ).take(2).toList();
    opts = shuffled([ans, ...distract]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('빠진 단어를 골라요'),
      Wrap(
        spacing: 6,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < words.length; i++)
            Text(
              i == bi ? '____' : words[i],
              style: kr(30, color: i == bi ? rt.theme.primary : rt.theme.ink),
            ),
        ],
      ),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, () {
            if (o == ans) {
              sfx.good();
              speech.speak(words.join(' '));
              widget.rt.tally(1);
              done++;
              Future.delayed(const Duration(milliseconds: 750), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, 'Nice!') : _round();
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

// ───────────────────────── 3. PARTICLE ─────────────────────────
class ParticleGame extends StatefulWidget {
  final GameRuntime rt;
  const ParticleGame(this.rt, {super.key});
  @override
  State<ParticleGame> createState() => _ParticleGameState();
}

class _ParticleGameState extends State<ParticleGame> {
  static const T = 6;
  int done = 0;
  late Noun n;
  late ParticleKind kind;
  late String cor;
  late String label;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    n = rnd(treeNouns);
    kind = rnd(ParticleKind.values);
    cor = particle(n.w, kind);
    switch (kind) {
      case ParticleKind.topic:
        label = '은/는';
        opts = shuffled(['은', '는']);
        break;
      case ParticleKind.subject:
        label = '이/가';
        opts = shuffled(['이', '가']);
        break;
      case ParticleKind.object:
        label = '을/를';
        opts = shuffled(['을', '를']);
        break;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      Prompt('어떤 조사가 맞을까요? ($label)'),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pic(n.p, size: 56),
          const SizedBox(width: 8),
          Text(n.w, style: kr(40, color: rt.theme.ink)),
          Text('[?]', style: kr(40, color: rt.theme.primary)),
        ],
      ),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, () {
            if (o == cor) {
              sfx.good();
              speech.speak(n.w + cor);
              widget.rt.tally(1);
              done++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, '조사 master!') : _round();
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

// ───────────────────────── 4. HONOR ─────────────────────────
class HonorGame extends StatefulWidget {
  final GameRuntime rt;
  const HonorGame(this.rt, {super.key});
  @override
  State<HonorGame> createState() => _HonorGameState();
}

class _HonorGameState extends State<HonorGame> {
  static const T = 5;
  int done = 0;
  final List<Honor> used = [];
  late Honor h;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    Honor x;
    do {
      x = rnd(treeHonor);
    } while (used.contains(x) && used.length < treeHonor.length);
    used.add(x);
    h = x;
    opts = shuffled([h.h, ...h.d]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('어른께 드리는 높임말은?'),
      BigCard(theme: rt.theme, children: [
        Text('"${h.c}" 🙇', style: kr(34, color: rt.theme.ink)),
      ]),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, fontSize: 20, () {
            if (o == h.h) {
              sfx.good();
              speech.speak(h.h);
              widget.rt.tally(1);
              done++;
              Future.delayed(const Duration(milliseconds: 800), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, '예의 바르다!') : _round();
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

// ───────────────────────── 5. STYPE ─────────────────────────
class StypeGame extends StatefulWidget {
  final GameRuntime rt;
  const StypeGame(this.rt, {super.key});
  @override
  State<StypeGame> createState() => _StypeGameState();
}

class _StypeGameState extends State<StypeGame> {
  static const T = 6;
  int done = 0;
  final List<TypedSentence> used = [];
  late TypedSentence it;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    TypedSentence x;
    do {
      x = rnd(treeTyped);
    } while (used.contains(x) && used.length < treeTyped.length);
    used.add(x);
    it = x;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('어떤 문장일까요?'),
      BigCard(theme: rt.theme, children: [
        Text(it.s, style: kr(30, color: rt.theme.ink)),
      ]),
      optsWrap([
        for (final type in treeSentenceTypes)
          textOpt(rt, type, fontSize: 20, () {
            if (type == it.t) {
              sfx.good();
              speech.speak(it.s);
              done++;
              Future.delayed(const Duration(milliseconds: 700), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, 'Good!') : _round();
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

// ───────────────────────── 6. SPACING ─────────────────────────
class SpacingGame extends StatefulWidget {
  final GameRuntime rt;
  const SpacingGame(this.rt, {super.key});
  @override
  State<SpacingGame> createState() => _SpacingGameState();
}

class _SpacingGameState extends State<SpacingGame> {
  static const T = 4;
  int done = 0;
  final List<SpacingItem> used = [];
  late SpacingItem it;
  late List<String> chars;
  late Set<int> correct;
  Set<int> sel = {};

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    SpacingItem x;
    do {
      x = rnd(treeSpacing);
    } while (used.contains(x) && used.length < treeSpacing.length);
    used.add(x);
    it = x;
    chars = it.j.split('');
    correct = {};
    var g = 0;
    for (final c in it.s.split('')) {
      if (c == ' ') {
        correct.add(g);
      } else {
        g++;
      }
    }
    sel = {};
    setState(() {});
  }

  void _check() {
    var okk = sel.length == correct.length;
    for (final v in sel) {
      if (!correct.contains(v)) okk = false;
    }
    if (okk) {
      sfx.good();
      speech.speak(it.s);
      widget.rt.tally(1);
      done++;
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        done >= T ? widget.rt.award(3, '띄어쓰기 척척!') : _round();
      });
    } else {
      sfx.bad();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('띄어 쓸 곳을 눌러요 (칸 넣기)'),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < chars.length; i++) ...[
            Text(chars[i], style: kr(34, color: rt.theme.ink)),
            if (i < chars.length - 1)
              GestureDetector(
                onTap: () {
                  sfx.tap(500);
                  setState(() {
                    final gi = i + 1;
                    sel.contains(gi) ? sel.remove(gi) : sel.add(gi);
                  });
                },
                child: Container(
                  width: 22,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: sel.contains(i + 1)
                        ? rt.theme.primary
                        : const Color(0x22000000),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: sel.contains(i + 1)
                      ? const Icon(Icons.space_bar, size: 16, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ],
      ),
      ChunkyButton(
        onTap: _check,
        color: rt.theme.primary,
        shadowColor: rt.theme.shadow,
        radius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
        child: Text('확인 ✓', style: kr(22, color: Colors.white)),
      ),
    ]);
  }
}

// ───────────────────────── 7. READING ─────────────────────────
class ReadingGame extends StatefulWidget {
  final GameRuntime rt;
  const ReadingGame(this.rt, {super.key});
  @override
  State<ReadingGame> createState() => _ReadingGameState();
}

class _ReadingGameState extends State<ReadingGame> {
  late Passage ps;
  int qi = 0;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    ps = rnd(treePassages);
    _round();
  }

  void _round() {
    widget.rt.setDots(ps.qs.length, qi);
    opts = shuffled(ps.qs[qi].o);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) speech.speak(ps.t);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    final q = ps.qs[qi];
    return gameStage([
      BigCard(theme: rt.theme, children: [
        Text(ps.t, textAlign: TextAlign.center, style: kr(22, color: rt.theme.ink, height: 1.5)),
      ]),
      SpeakButton(label: '🔊 읽어주기', theme: rt.theme, onTap: () => speech.speak(ps.t)),
      Prompt(q.q),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, fontSize: 20, () {
            if (o == q.a) {
              sfx.good();
              qi++;
              widget.rt.tally(1);
              Future.delayed(const Duration(milliseconds: 650), () {
                if (!mounted) return;
                qi >= ps.qs.length ? widget.rt.award(3, '잘 읽었어요!') : _round();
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

// ───────────────────────── 8. STORY ─────────────────────────
class StoryGame extends StatefulWidget {
  final GameRuntime rt;
  const StoryGame(this.rt, {super.key});
  @override
  State<StoryGame> createState() => _StoryGameState();
}

class _StoryGameState extends State<StoryGame> {
  late List<String> st;
  int idx = 0;
  late List<String> bag;
  Set<int> usedTiles = {};

  @override
  void initState() {
    super.initState();
    st = rnd(treeStories);
    bag = shuffled(st);
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('이야기 순서대로 눌러요'),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < st.length; i++)
            Container(
              width: 240,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i < idx ? const Color(0xFFEAF6FF) : Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: i < idx
                      ? rt.theme.primary
                      : i == idx
                          ? AppColors.orange
                          : const Color(0xFFB8CFE8),
                  width: 3,
                ),
              ),
              child: Text(
                i < idx ? '${i + 1}. ${st[i]}' : '',
                style: kr(18, color: rt.theme.ink),
              ),
            ),
        ],
      ),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var t = 0; t < bag.length; t++)
            if (!usedTiles.contains(t))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: textOpt(rt, bag[t], fontSize: 20, () {
                  if (bag[t] == st[idx]) {
                    sfx.good();
                    speech.speak(bag[t]);
                    setState(() {
                      usedTiles.add(t);
                      idx++;
                    });
                    if (idx >= st.length) {
                      widget.rt.tally(1);
                      Future.delayed(const Duration(milliseconds: 700), () {
                        if (mounted) widget.rt.award(3, '순서 완성!');
                      });
                    }
                    return true;
                  }
                  sfx.bad();
                  return false;
                }),
              ),
        ],
      ),
    ]);
  }
}

// ───────────────────────── 9. DIALOG ─────────────────────────
class _Bubble {
  final bool me;
  final String t;
  const _Bubble(this.me, this.t);
}

class DialogGame extends StatefulWidget {
  final GameRuntime rt;
  const DialogGame(this.rt, {super.key});
  @override
  State<DialogGame> createState() => _DialogGameState();
}

class _DialogGameState extends State<DialogGame> {
  late Dialogue d;
  int si = 0;
  final List<_Bubble> chat = [];
  bool awarded = false;

  @override
  void initState() {
    super.initState();
    d = rnd(treeDialogues);
    _advance();
  }

  void _advance() {
    if (si >= d.steps.length) {
      if (!awarded) {
        awarded = true;
        widget.rt.tally(1);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) widget.rt.award(3, '대화 완성!');
        });
      }
      setState(() {});
      return;
    }
    final step = d.steps[si];
    if (step.who == 'choice') {
      setState(() {});
    } else {
      // 'them' or 'me0' auto-advance
      chat.add(_Bubble(step.who == 'me0', step.t ?? ''));
      if (!(step.t ?? '').contains('...')) speech.speak(step.t ?? '');
      si++;
      setState(() {});
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _advance();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    final showChoices = si < d.steps.length && d.steps[si].who == 'choice';
    final choices = showChoices ? d.steps[si].o ?? const [] : const <DialogChoice>[];
    return gameStage([
      Prompt('💬 ${d.title}'),
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in chat) _bub(rt, m),
        ],
      ),
      if (showChoices)
        optsWrap([
          for (final op in shuffled(choices))
            textOpt(rt, op.t, fontSize: 20, () {
              if (op.ok) {
                sfx.good();
                chat.add(_Bubble(true, op.t));
                speech.speak(op.t);
                si++;
                _advance();
                return true;
              }
              sfx.bad();
              return false;
            }),
        ]),
    ]);
  }

  Widget _bub(GameRuntime rt, _Bubble m) => Align(
        alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: m.me ? rt.theme.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: chunky(rt.theme.shadow, y: 4),
          ),
          child: Text(
            m.t,
            style: kr(20, color: m.me ? Colors.white : rt.theme.ink),
          ),
        ),
      );
}

// ───────────────────────── 10. CLOZE DIALOG ─────────────────────────
class ClozedGame extends StatefulWidget {
  final GameRuntime rt;
  const ClozedGame(this.rt, {super.key});
  @override
  State<ClozedGame> createState() => _ClozedGameState();
}

class _ClozedGameState extends State<ClozedGame> {
  static const T = 5;
  int done = 0;
  final List<ClozeDialog> used = [];
  late ClozeDialog d;
  late List<String> opts;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    ClozeDialog x;
    do {
      x = rnd(treeClozeD);
    } while (used.contains(x) && used.length < treeClozeD.length);
    used.add(x);
    d = x;
    opts = shuffled(d.o);
    revealed = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('대화에 맞는 말을 골라요'),
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _bub(rt, false, d.a),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _bub(rt, true, '${d.bPre}${revealed ? d.c : '____'}${d.bPost}'),
          ),
        ],
      ),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, fontSize: 20, () {
            if (o == d.c) {
              sfx.good();
              setState(() => revealed = true);
              speech.speak(d.bPre + d.c + d.bPost);
              widget.rt.tally(1);
              done++;
              Future.delayed(const Duration(milliseconds: 750), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, '대화 척척!') : _round();
              });
              return true;
            }
            sfx.bad();
            return false;
          }),
      ]),
    ]);
  }

  Widget _bub(GameRuntime rt, bool me, String t) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: me ? rt.theme.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: chunky(rt.theme.shadow, y: 4),
        ),
        child: Text(t, style: kr(20, color: me ? Colors.white : rt.theme.ink)),
      );
}

// ───────────────────────── 11. ANTI (반대말·뜻) ─────────────────────────
class AntiGame extends StatefulWidget {
  final GameRuntime rt;
  const AntiGame(this.rt, {super.key});
  @override
  State<AntiGame> createState() => _AntiGameState();
}

class _AntiGameState extends State<AntiGame> {
  static const T = 6;
  int done = 0;
  late bool useAnt;
  late WordSense it;
  late List<String> opts;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    useAnt = rndDouble() < 0.6;
    it = useAnt ? rnd(treeAnt) : rnd(treeMean);
    opts = shuffled([it.o, ...it.d]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      Prompt(useAnt ? '반대말은 무엇일까요?' : '무슨 뜻일까요?'),
      BigCard(theme: rt.theme, children: [
        Text(
          useAnt ? '${it.w} ↔ ?' : it.w,
          style: kr(34, color: rt.theme.ink),
        ),
      ]),
      optsWrap([
        for (final o in opts)
          textOpt(rt, o, fontSize: 20, () {
            if (o == it.o) {
              sfx.good();
              speech.speak(useAnt ? '${it.w}의 반대말은 ${it.o}' : it.w);
              done++;
              Future.delayed(const Duration(milliseconds: 750), () {
                if (!mounted) return;
                done >= T ? widget.rt.award(3, '어휘 척척!') : _round();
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

// ───────────────────────── 12. FIX ─────────────────────────
class FixGame extends StatefulWidget {
  final GameRuntime rt;
  const FixGame(this.rt, {super.key});
  @override
  State<FixGame> createState() => _FixGameState();
}

class _FixGameState extends State<FixGame> {
  static const T = 5;
  int done = 0;
  final List<ErrorItem> used = [];
  late ErrorItem e;
  late List<String> words;
  bool fixed = false;

  @override
  void initState() {
    super.initState();
    _round();
  }

  void _round() {
    widget.rt.setDots(T, done);
    ErrorItem x;
    do {
      x = rnd(treeErrors);
    } while (used.contains(x) && used.length < treeErrors.length);
    used.add(x);
    e = x;
    words = e.wrong.split(' ');
    fixed = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rt = widget.rt;
    return gameStage([
      const Prompt('틀린 곳을 찾아 눌러요!'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final w in words)
            textOpt(
              rt,
              (fixed && w == e.bad) ? e.fix : w,
              () {
                if (!fixed && w == e.bad) {
                  sfx.good();
                  setState(() => fixed = true);
                  final corrected =
                      words.map((x) => x == e.bad ? e.fix : x).join(' ');
                  speech.speak(corrected);
                  widget.rt.tally(1);
                  done++;
                  Future.delayed(const Duration(milliseconds: 850), () {
                    if (!mounted) return;
                    done >= T ? widget.rt.award(3, '교정 완료!') : _round();
                  });
                  return true;
                }
                sfx.bad();
                return false;
              },
            ),
        ],
      ),
    ]);
  }
}

// ───────────────────────── DISPATCH ─────────────────────────
Widget buildTreeGame(String id, GameRuntime rt) {
  switch (id) {
    case 'order':
      return OrderGame(rt);
    case 'cloze':
      return ClozeGame(rt);
    case 'particle':
      return ParticleGame(rt);
    case 'honor':
      return HonorGame(rt);
    case 'stype':
      return StypeGame(rt);
    case 'spacing':
      return SpacingGame(rt);
    case 'reading':
      return ReadingGame(rt);
    case 'story':
      return StoryGame(rt);
    case 'dialog':
      return DialogGame(rt);
    case 'clozed':
      return ClozedGame(rt);
    case 'anti':
      return AntiGame(rt);
    case 'fix':
      return FixGame(rt);
    default:
      return const SizedBox.shrink();
  }
}
