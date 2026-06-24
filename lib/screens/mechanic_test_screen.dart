import 'package:flutter/material.dart';

import '../core/audio.dart';
import '../core/util.dart';
import '../data/characters.dart';
import '../data/units.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import 'mechanics.dart';
import 'mechanics_story.dart';

/// Quick playground to test every interaction mechanic in isolation.
class MechanicTestScreen extends StatelessWidget {
  const MechanicTestScreen({super.key});

  static final theme = TrackTheme.of(Track.sprout);
  static String _fill(String s) => s.replaceAll('○○', '친구');
  static void _say(String s) => speech.speak(s);

  List<({String label, Widget Function(VoidCallback done) build})> get _mechs => [
        (
          label: '🧹 분진 닦기',
          build: (done) => DustWipeGame(
              emoji: '🦋', word: '나비', theme: theme, onComplete: done, onSpeak: _say),
        ),
        (
          label: '🛡️ 묵묵 막기',
          build: (done) => DefendGame(
              targetJamo: 'ㅇ',
              options: const ['ㅇ', 'ㅈ', 'ㅁ', 'ㄴ'],
              theme: theme,
              onComplete: done),
        ),
        (
          label: '🃏 친구 짝맞추기',
          build: (done) => MemoryMatchGame(
              faces: const ['🐰', '🦋', '🍎'], theme: theme, onComplete: done),
        ),
        (
          label: '🏃 몬스터 추적',
          build: (done) => ChaseGame(
              items: unit1.comprehend,
              theme: theme,
              fill: _fill,
              onSpeak: _say,
              onCorrect: (_) {},
              onComplete: done),
        ),
        (
          label: '🎤 가온 메아리',
          build: (done) => EchoGame(
              sequence: const ['가', '나', '다'],
              theme: theme,
              onComplete: done,
              onSpeak: _say),
        ),
        (
          label: '👏 음절 박수',
          build: (done) => SyllableClapGame(
              words: const ['나비', '바나나'],
              theme: theme,
              onComplete: done,
              onSpeak: _say),
        ),
        (
          label: '👂 듣고 잡기',
          build: (done) => CatchGame(
              items: unit1.comprehend,
              theme: theme,
              fill: _fill,
              onSpeak: _say,
              onCorrect: (_) {},
              onComplete: done),
        ),
        (
          label: '🧱 문장 드래그 조립',
          build: (done) => DragOrderGame(
              parts: const ['안녕!', '나는 친구야!', '반가워!'],
              theme: theme,
              onSpeak: _say,
              onComplete: done),
        ),
        (
          label: '🏆 글자 복구 드래그',
          build: (done) => LetterRecoverGame(
              signWord: '안녕',
              theme: theme,
              onSolved: done,
              options: _recoverOptions()),
        ),
      ];

  static List<RecoverOption> _recoverOptions() {
    final correct = monsters.firstWhere((m) => m.jamo == 'ㅇ');
    final others = shuffled(monsters.where((m) => m.jamo != 'ㅇ').toList()).take(2);
    return shuffled([
      RecoverOption('ㅇ', correct.asset, true),
      for (final d in others) RecoverOption(d.jamo, d.asset, false),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.bg,
      body: ChunkyBackground(
        theme: theme,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 48,
                  child: Row(children: [
                    IconChunkyButton(label: '←', ink: theme.ink, onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Text('🧪 메커니즘 테스트', style: kr(24, color: theme.ink)),
                  ]),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final m in _mechs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            width: double.infinity,
                            child: ChunkyButton(
                              onTap: () {
                                sfx.tap();
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => _MechHost(label: m.label, build: m.build),
                                ));
                              },
                              radius: 18,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Text(m.label, style: kr(20, color: theme.ink)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MechHost extends StatefulWidget {
  final String label;
  final Widget Function(VoidCallback done) build;
  const _MechHost({required this.label, required this.build});
  @override
  State<_MechHost> createState() => _MechHostState();
}

class _MechHostState extends State<_MechHost> {
  final theme = TrackTheme.of(Track.sprout);
  bool done = false;
  int restart = 0;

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
                    SizedBox(
                      height: 44,
                      child: Row(children: [
                        IconChunkyButton(label: '←', ink: theme.ink, onTap: () => Navigator.of(context).pop()),
                        const SizedBox(width: 10),
                        Text(widget.label, style: kr(20, color: theme.ink)),
                      ]),
                    ),
                    Expanded(
                      child: KeyedSubtree(
                        key: ValueKey(restart),
                        child: widget.build(() {
                          if (mounted) setState(() => done = true);
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              if (done) Positioned.fill(child: Confetti(key: ValueKey(restart))),
              if (done)
                Positioned.fill(
                  child: Container(
                    color: theme.bg.withValues(alpha: 0.9),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('성공! 🎉', style: kr(40, color: theme.ink)),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ChunkyButton(
                                onTap: () => Navigator.of(context).pop(),
                                child: Text('← 목록', style: kr(20, color: theme.ink)),
                              ),
                              const SizedBox(width: 12),
                              ChunkyButton(
                                onTap: () => setState(() {
                                  done = false;
                                  restart++;
                                }),
                                color: theme.primary,
                                shadowColor: const Color(0xFF46A52B),
                                child: Text('다시', style: kr(20, color: Colors.white)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
