import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/hangul.dart';
import '../core/learning_progress.dart';
import '../core/util.dart';
import '../data/characters.dart';
import '../data/units.dart';
import '../games/widgets.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import 'mechanics.dart';

/// Runs one [Unit] through the fixed 8-beat learning loop and logs assessment
/// evidence to [LearningStore]. See docs/learning-design-02-loop.md.
class EpisodeEngine extends StatefulWidget {
  final Unit unit;
  const EpisodeEngine({super.key, required this.unit});

  @override
  State<EpisodeEngine> createState() => _EpisodeEngineState();
}

class _EpisodeEngineState extends State<EpisodeEngine> {
  final theme = TrackTheme.of(Track.sprout);

  // steps: 0 onboarding,1 hook,2 objective,3 song,4 karaoke,5 comprehend,
  //        6 produce,7 transfer,8 rescue,9 finish
  int step = 0;
  int songIdx = 0;
  bool confetti = false;

  // onboarding draft
  String _name = '친구';
  String _color = 'blue';

  // produce / rescue transient
  bool _produced = false;
  bool _micDone = false;
  bool _recovered = false;

  // round index for transfer (multi-round)
  int _tIdx = 0;

  // scaffolding (UDL): hide a distractor after repeated misses
  int _transferWrong = 0;

  Unit get u => widget.unit;
  LearningStore get store => context.read<LearningStore>();

  @override
  void initState() {
    super.initState();
    final s = context.read<LearningStore>();
    _name = s.name;
    _color = s.avatarColor;
    // skip onboarding if a profile already exists
    if (s.expr.isNotEmpty || s.name != '친구') step = 1;
  }

  String _coachAsset() =>
      idols.firstWhere((i) => i.id == u.coachColor, orElse: () => idols.first).asset;
  String _avatarAsset() =>
      idols.firstWhere((i) => i.id == store.avatarColor, orElse: () => idols.first).asset;

  /// Replace ○○ with the child's name and fix 야/이야 by batchim.
  String fill(String s) {
    var out = s.replaceAll('○○', store.name);
    if (lastHasBatchim(store.name)) {
      out = out.replaceAll('나는 ${store.name}야', '나는 ${store.name}이야');
    }
    return out;
  }

  void _say(String t) => speech.speak(fill(t));

  void _next() {
    setState(() {
      step++;
      if (step == 6) {
        _produced = false;
        _micDone = false;
      }
      if (step == 7) {
        _tIdx = 0;
        _transferWrong = 0;
      }
      if (step == 8) _recovered = false;
    });
  }

  /// Small round-progress dots for multi-round beats.
  Widget _roundDots(int total, int done) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < done ? theme.primary : Colors.white,
                border: i < done ? null : Border.all(color: const Color(0x33000000)),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.bg,
      body: ChunkyBackground(
        theme: theme,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (step >= 1) _progress(),
                    const SizedBox(height: 6),
                    // Key by step so each beat gets fresh widget state
                    // (prevents AnswerButton green/selected latching into next beat).
                    Expanded(child: KeyedSubtree(key: ValueKey('step$step'), child: _scene())),
                  ],
                ),
              ),
              if (confetti) const Positioned.fill(child: Confetti()),
              Positioned(
                top: 8,
                left: 8,
                child: IconChunkyButton(
                  label: '✕',
                  ink: theme.ink,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress() {
    const labels = ['🎬', '🎯', '🎵', '🙌', '❓', '🗣️', '🌍', '🏆'];
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Opacity(
                opacity: (i + 1) <= step ? 1 : 0.25,
                child: Text(labels[i], style: const TextStyle(fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _scene() {
    switch (step) {
      case 0:
        return _onboarding();
      case 1:
        return _hook();
      case 2:
        return _objective();
      case 3:
        return _songScene();
      case 4:
        return SyllableClapGame(
          words: u.clapWords,
          theme: theme,
          onSpeak: (s) => speech.speak(s),
          onComplete: _next,
        );
      case 5:
        return CatchGame(
          items: u.comprehend,
          theme: theme,
          fill: fill,
          onSpeak: (s) => speech.speak(s),
          onCorrect: (id) => store.onComprehend(id, true),
          onComplete: _next,
        );
      case 6:
        return _produce();
      case 7:
        return _transfer();
      case 8:
        return _rescue();
      default:
        return _finish();
    }
  }

  // ───────── shared ─────────
  Widget _frame({
    required List<Widget> children,
    String? btn,
    VoidCallback? onBtn,
  }) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
        if (btn != null)
          ChunkyButton(
            onTap: () {
              sfx.tap();
              onBtn?.call();
            },
            color: theme.primary,
            shadowColor: const Color(0xFF46A52B),
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
            child: Text(btn, style: kr(24, color: Colors.white)),
          ),
      ],
    );
  }

  Widget _bubble(String text, {bool me = false}) => Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: me ? theme.primary : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: chunky(theme.shadow, y: 4),
        ),
        child: Text(text, style: kr(22, color: me ? Colors.white : theme.ink)),
      );

  Widget _prompt(String t) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(t, textAlign: TextAlign.center, style: kr(22, color: theme.ink)),
      );

  /// Choice buttons with UDL scaffolding (hide one distractor after 2 misses).
  Widget _choices(List<Choice> all, int wrong, void Function(bool ok) onTap) {
    var list = all;
    if (wrong >= 2) {
      // keep all correct + first incorrect only
      final kept = <Choice>[];
      var droppedOne = false;
      for (final c in all) {
        if (c.correct) {
          kept.add(c);
        } else if (!droppedOne && all.where((x) => !x.correct).length > 1) {
          // drop the first extra distractor
          droppedOne = true;
        } else {
          kept.add(c);
        }
      }
      list = kept;
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        for (final c in list)
          AnswerButton(
            key: ValueKey('choice_${c.text}'),
            theme: theme,
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            onPressed: () {
              if (c.correct) {
                sfx.good();
                onTap(true);
                return true;
              }
              sfx.bad();
              onTap(false);
              return false;
            },
            child: Text(fill(c.text), style: kr(20, color: theme.ink)),
          ),
      ],
    );
  }

  Widget _speakBtn(String label, String speak) => GestureDetector(
        onTap: () => _say(speak),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
          decoration: BoxDecoration(
            color: theme.accent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [BoxShadow(color: Color(0xCC2487DB), offset: Offset(0, 6))],
          ),
          child: Text(label, style: kr(20, color: Colors.white)),
        ),
      );

  // ───────── 0 onboarding ─────────
  Widget _onboarding() {
    return _frame(
      btn: '시작 ▶',
      onBtn: () {
        store.setProfile(_name, _color);
        _next();
      },
      children: [
        const SizedBox(height: 30),
        Text('너의 가온 멤버를 골라!', style: kr(26, color: theme.ink)),
        Text('Pick your GAON member', style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final i in idols.where((i) => i.active))
              GestureDetector(
                onTap: () => setState(() => _color = i.id),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _color == i.id ? theme.primary : Colors.transparent,
                      width: 4,
                    ),
                  ),
                  child: Image.asset(i.asset, width: 84, height: 104, fit: BoxFit.contain),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text("이름이 뭐야? What's your name?",
            style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        SizedBox(
          width: 240,
          child: TextField(
            textAlign: TextAlign.center,
            style: kr(22, color: theme.ink),
            decoration: InputDecoration(
              hintText: '친구',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => _name = v,
          ),
        ),
      ],
    );
  }

  // ───────── 1 hook ─────────
  Widget _hook() {
    store.onSeen(u.expressions.first.id, 1);
    return _frame(
      btn: '인사하기 ▶',
      onBtn: _next,
      children: [
        Text('🌫️ 글자가 사라진 회색 세상...',
            style: en(15, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 14),
        Opacity(opacity: 0.65, child: Image.asset(u.monsterAsset, width: 150, height: 150, fit: BoxFit.contain)),
        const SizedBox(height: 8),
        _bubble(u.monsterLineKo),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: theme.soft, borderRadius: BorderRadius.circular(16)),
          child: Text(u.hookKo, textAlign: TextAlign.center, style: kr(18, color: theme.ink)),
        ),
      ],
    );
  }

  // ───────── 2 objective ─────────
  Widget _objective() {
    for (final e in u.expressions) {
      store.onSeen(e.id, 1);
    }
    return _frame(
      btn: '노래 시작 🎵',
      onBtn: _next,
      children: [
        Image.asset(_coachAsset(), width: 120, height: 145, fit: BoxFit.contain),
        _bubble(u.objectiveKo, me: true),
        const SizedBox(height: 6),
        Text(u.objectiveEn, style: en(15, color: const Color(0xFF5C7A52))),
      ],
    );
  }

  // ───────── 3 song ─────────
  Widget _songScene() {
    final v = u.song[songIdx];
    return _frame(
      btn: songIdx < u.song.length - 1 ? '다음 절 🎶' : '따라 했어요 ⭐',
      onBtn: () {
        if (songIdx < u.song.length - 1) {
          setState(() => songIdx++);
        } else {
          _next();
        }
      },
      children: [
        Text('🎵 ${u.title} 노래', style: en(16, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        Text(v.gesture, style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 4),
        Text(v.en, textAlign: TextAlign.center, style: en(15, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        Text(fill(v.hook), textAlign: TextAlign.center, style: kr(40, color: theme.ink)),
        const SizedBox(height: 14),
        _speakBtn('🔊 다시 듣기', v.speak),
      ],
    );
  }


  // ───────── 6 produce (+mic) ─────────
  Widget _produce() {
    return _frame(
      btn: _produced && _micDone ? '다음 ▶' : null,
      onBtn: _next,
      children: [
        Text('🗣️ 네가 말해봐!', style: kr(24, color: theme.ink)),
        Text(u.producePromptKo, style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 14),
        DragOrderGame(
          parts: [for (final p in u.produceParts) fill(p)],
          theme: theme,
          onSpeak: (s) => speech.speak(s),
          onComplete: () {
            for (final e in u.expressions) {
              store.onProduce(e.id, true);
            }
            setState(() => _produced = true);
          },
        ),
        if (_produced) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              _say(u.produceSpeak);
              store.onPronounce(u.expressions.first.id);
              setState(() => _micDone = true);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: _micDone ? AppColors.lime : theme.accent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [BoxShadow(color: Color(0xCC2487DB), offset: Offset(0, 6))],
              ),
              child: Text(_micDone ? '🎤 잘했어! 다시' : '🎤 너도 말해봐!',
                  style: kr(20, color: Colors.white)),
            ),
          ),
        ],
      ],
    );
  }

  // ───────── 7 transfer (multi-round, new situations) ─────────
  Widget _transfer() {
    final item = u.transfer[_tIdx];
    final last = _tIdx == u.transfer.length - 1;
    return _frame(
      children: [
        Text('🌍 새로운 친구!  ${_tIdx + 1}/${u.transfer.length}',
            style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        _roundDots(u.transfer.length, _tIdx),
        const SizedBox(height: 12),
        Text(item.emoji, style: const TextStyle(fontSize: 56)),
        const SizedBox(height: 8),
        _prompt(item.sceneKo),
        const SizedBox(height: 18),
        KeyedSubtree(
          key: ValueKey('t$_tIdx'),
          child: _choices(item.choices, _transferWrong, (ok) {
            if (ok) {
              store.onTransfer(item.exprId, true);
              if (last) {
                _say(u.produceSpeak);
                setState(() => confetti = true);
                Future.delayed(const Duration(milliseconds: 900), () {
                  if (!mounted) return;
                  setState(() => confetti = false);
                  _next();
                });
              } else {
                Future.delayed(const Duration(milliseconds: 600), () {
                  if (!mounted) return;
                  setState(() {
                    _tIdx++;
                    _transferWrong = 0;
                  });
                });
              }
            } else {
              setState(() => _transferWrong++);
            }
          }),
        ),
      ],
    );
  }

  // ───────── 8 rescue (drag letter-recovery, signature M2) ─────────
  List<RecoverOption> _recoverOptions() {
    final correct = u.jamo.first;
    final cm = monsters.firstWhere((m) => m.jamo == correct, orElse: () => monsters.first);
    final distractors = shuffled(monsters.where((m) => m.jamo != correct).toList()).take(2);
    return shuffled([
      RecoverOption(correct, cm.asset, true),
      for (final d in distractors) RecoverOption(d.jamo, d.asset, false),
    ]);
  }

  late final List<RecoverOption> _builtOptions = _recoverOptions();

  Widget _rescue() {
    return _frame(
      btn: _recovered ? '완료 ✓' : null,
      onBtn: () => setState(() {
        confetti = false;
        step = 9;
      }),
      children: [
        Text('🏆 글자 되찾기', style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 8),
        LetterRecoverGame(
          signWord: u.signWord,
          options: _builtOptions,
          theme: theme,
          onSolved: () {
            for (final j in u.jamo) {
              store.onJamoSeen(j);
            }
            if (!mounted) return;
            setState(() {
              _recovered = true;
              confetti = true;
            });
          },
        ),
        if (_recovered) ...[
          const SizedBox(height: 10),
          Text('${u.jamo.join("·")} 친구 GET! 🎉', style: kr(26, color: theme.ink)),
        ],
      ],
    );
  }

  // ───────── 9 finish ─────────
  Widget _finish() {
    return _frame(
      btn: '끝내기 ✓',
      onBtn: () => Navigator.of(context).pop(),
      children: [
        Image.asset(_avatarAsset(), width: 120, height: 145, fit: BoxFit.contain),
        const SizedBox(height: 8),
        Text('${u.title} 완료!', style: kr(30, color: theme.ink)),
        const SizedBox(height: 6),
        Text('✅ ${u.canDo}', textAlign: TextAlign.center, style: en(14, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 10),
        Text('⭐⭐⭐', style: const TextStyle(fontSize: 36, letterSpacing: 6)),
      ],
    );
  }
}
