import 'package:flutter/material.dart';

import '../core/audio.dart';
import '../core/progress.dart';
import '../core/util.dart';
import '../data/models.dart';
import '../data/track_data.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

class EpisodeIntroScreen extends StatelessWidget {
  final Track track;
  final EpisodeDef episode;
  final ProgressStore store;
  const EpisodeIntroScreen({
    super.key,
    required this.track,
    required this.episode,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    final theme = TrackTheme.of(track);
    final ep = episode;
    final isTree = track == Track.tree;
    final previewWords = shuffled(episodeWords(track, ep)).take(6).toList();
    final gameDefn = gameDef(track, ep.game);

    return Scaffold(
      backgroundColor: theme.bg,
      body: ChunkyBackground(
        theme: theme,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      IconChunkyButton(
                          label: '←',
                          ink: theme.ink,
                          onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 10),
                      Text(
                          isTree ? 'Chapter ${ep.n}' : 'Lesson ${ep.n}',
                          style: kr(25, color: theme.ink)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text('${ep.em} ${ep.theme}', style: kr(30, color: theme.ink)),
                        const SizedBox(height: 14),
                        if (isTree)
                          ..._treeIntro(theme, ep)
                        else
                          ..._wordIntro(theme, ep, previewWords),
                        const SizedBox(height: 22),
                        ChunkyButton(
                          onTap: () {
                            sfx.tap();
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => GameScreen(
                                track: track,
                                gameId: ep.game,
                                gameName: gameDefn.n,
                                ctx: GameContext.episode(ep.n, ep.game),
                                store: store,
                              ),
                            ));
                          },
                          color: theme.primary,
                          shadowColor: theme.shadow,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 14),
                          child: Text('놀이 시작 ▶',
                              style: kr(24, color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _treeIntro(TrackTheme theme, EpisodeDef ep) => [
        Text('📜 묵묵의 글자 되찾기',
            style: en(17, color: const Color(0xFF5A7196))),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: chunky(theme.shadow, y: 5),
          ),
          child: Text(ep.blurb, textAlign: TextAlign.center, style: kr(22, color: theme.ink)),
        ),
      ];

  List<Widget> _wordIntro(TrackTheme theme, EpisodeDef ep, List<Word> previewWords) => [
        Text('단어를 눌러 들어봐요', style: en(17, color: const Color(0xFF5C7A52))),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final w in previewWords)
              GestureDetector(
                onTap: () => speech.speak(w.k),
                child: Container(
                  width: 80,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: chunky(theme.shadow, y: 5),
                  ),
                  child: Column(
                    children: [
                      Text(w.p, style: const TextStyle(fontSize: 34)),
                      Text(w.k, style: kr(18, color: theme.ink)),
                      Text(w.e,
                          style: en(10,
                              color: const Color(0xFFA6C79B), weight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (ep.jamo.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('오늘의 자모 친구', style: en(17, color: const Color(0xFF5C7A52))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final jl in ep.jamo)
                if (kJamoFriends.any((x) => x.l == jl))
                  _jamoChip(theme, kJamoFriends.firstWhere((x) => x.l == jl)),
            ],
          ),
        ],
      ];

  Widget _jamoChip(TrackTheme theme, JamoInfo j) => GestureDetector(
        onTap: () => speech.speak('${j.name}. ${j.sound}'),
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: chunky(theme.shadow, y: 6),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(j.l, style: kr(30, color: theme.primary)),
              Text(j.name, style: kr(12, color: const Color(0xFF6E9162))),
            ],
          ),
        ),
      );
}
