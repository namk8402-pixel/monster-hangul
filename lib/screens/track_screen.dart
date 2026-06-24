import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/progress.dart';
import '../core/util.dart';
import '../data/models.dart';
import '../data/track_data.dart';
import '../data/tree_data.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import 'episode_intro_screen.dart';
import 'game_screen.dart';

class TrackScreen extends StatelessWidget {
  final Track track;
  const TrackScreen({super.key, required this.track});

  List<EpisodeDef> get _episodes => episodesFor(track);
  List<GameDef> get _games => gamesFor(track);

  @override
  Widget build(BuildContext context) {
    final theme = TrackTheme.of(track);
    final store = context.watch<ProgressStore>();
    final p = store.track(track);
    final course = courseHeader(track);
    final gallery = gallerySection(track);

    return Scaffold(
      backgroundColor: theme.bg,
      body: ChunkyBackground(
        theme: theme,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _topBar(context, theme, p.totalStars, store),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      _secHeader(course.$1, course.$2),
                      _episodeRow(context, theme, p, store),
                      _secHeader('🎮 모든 놀이', '${_games.length} games'),
                      _gameGrid(context, theme, p, store),
                      _secHeader(gallery.$1, gallery.$2),
                      _galleryButton(context, theme),
                      const SizedBox(height: 16),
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

  Widget _topBar(BuildContext context, TrackTheme theme, int stars, ProgressStore store) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconChunkyButton(label: '🏠', ink: theme.ink, onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 10),
          Expanded(child: Text(track.nameKr, style: kr(25, color: theme.ink))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              boxShadow: chunky(theme.shadow, y: 4),
            ),
            child: Text('⭐ $stars', style: kr(19, color: theme.ink)),
          ),
          const SizedBox(width: 10),
          IconChunkyButton(
              label: '👪', ink: theme.ink, onTap: () => _showReport(context, store)),
        ],
      ),
    );
  }

  Widget _secHeader(String title, String en_) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
      child: Row(
        children: [
          Flexible(child: Text(title, style: kr(20, color: const Color(0xFF2B2350)))),
          const SizedBox(width: 8),
          Text(en_, style: en(12, color: const Color(0xFFA6C79B), weight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _episodeRow(BuildContext context, TrackTheme theme, TrackProgress p, ProgressStore store) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        itemCount: _episodes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 11),
        itemBuilder: (_, i) {
          final ep = _episodes[i];
          final st = p.eps[ep.n] ?? 0;
          return GestureDetector(
            onTap: () {
              sfx.tap();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => EpisodeIntroScreen(track: track, episode: ep, store: store),
              ));
            },
            child: Container(
              width: 128,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: chunky(theme.shadow, y: 6),
              ),
              child: Column(
                children: [
                  Text(epChipLabel(track, ep.n),
                      style: en(11, color: const Color(0xFFA6C79B), weight: FontWeight.w900)),
                  Text(ep.em, style: const TextStyle(fontSize: 30)),
                  Flexible(
                    child: Text(ep.theme,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: kr(16, color: theme.ink)),
                  ),
                  Text(st > 0 ? '⭐' * st : '',
                      style: const TextStyle(fontSize: 13, color: Color(0xFFE0A91A))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _gameGrid(BuildContext context, TrackTheme theme, TrackProgress p, ProgressStore store) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 11,
        mainAxisSpacing: 11,
        childAspectRatio: 0.92,
      ),
      itemCount: _games.length,
      itemBuilder: (_, i) {
        final g = _games[i];
        final st = p.games[g.id] ?? 0;
        return GestureDetector(
          onTap: () {
            sfx.tap();
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => GameScreen(
                track: track,
                gameId: g.id,
                gameName: g.n,
                ctx: GameContext.free(g.id),
                store: store,
              ),
            ));
          },
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 13, 6, 11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: chunky(theme.shadow, y: 6),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(g.em, style: const TextStyle(fontSize: 30)),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(g.n,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: kr(14, color: theme.ink)),
                ),
                Text(st > 0 ? '⭐' * st : '',
                    style: const TextStyle(fontSize: 11, color: Color(0xFFE0A91A))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _galleryButton(BuildContext context, TrackTheme theme) {
    final isJamo = galleryIsJamo(track);
    return GestureDetector(
      onTap: () {
        sfx.tap();
        if (isJamo) {
          _showJamoGallery(context, theme);
        } else {
          _showSentenceGallery(context, theme);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFE6F8DD), Color(0xFFDDEFFF)]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: chunky(theme.shadow, y: 6),
        ),
        child: Row(
          children: [
            Text(isJamo ? '👾' : '📜', style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(isJamo ? '자모 친구 만나기' : '문장·대화 구경하기',
                    style: kr(18, color: theme.ink))),
            Text('소리 듣기 🔊',
                style: en(13, color: const Color(0xFFA6C79B), weight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  void _showJamoGallery(BuildContext context, TrackTheme theme) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('자모 친구들', style: kr(24, color: theme.ink)),
              Text('눌러서 소리를 들어요 · tap to hear',
                  style: en(13, color: const Color(0xFF8FA786))),
              const SizedBox(height: 14),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    for (final j in kJamoFriends)
                      GestureDetector(
                        onTap: () {
                          sfx.tap();
                          speech.speak('${j.name}. ${j.sound}');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.soft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(j.l, style: kr(30, color: theme.primary)),
                              Text(j.name, style: kr(13, color: const Color(0xFF6E9162))),
                              Text('"${j.sound}"',
                                  style: en(11,
                                      color: const Color(0xFFA6C79B),
                                      weight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _closeBtn(context, theme),
            ],
          ),
        ),
      ),
    );
  }

  void _showSentenceGallery(BuildContext context, TrackTheme theme) {
    final sents = shuffled(treeSents).take(6).toList();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('문장 구경', style: kr(24, color: theme.ink)),
              Text('눌러서 들어요 · tap to hear',
                  style: en(13, color: const Color(0xFF8FA786))),
              const SizedBox(height: 14),
              for (final s in sents)
                GestureDetector(
                  onTap: () {
                    sfx.tap();
                    speech.speak(s);
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.soft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s, style: kr(17, color: theme.ink)),
                        Text('tap 🔊',
                            style: en(12, color: const Color(0xFF6986AB))),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              _closeBtn(context, theme),
            ],
          ),
        ),
      ),
    );
  }

  void _showReport(BuildContext context, ProgressStore store) {
    final p = store.track(track);
    final theme = TrackTheme.of(track);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('부모 리포트', style: kr(24, color: theme.ink)),
              Text('아이의 배움 기록 · progress',
                  style: en(13, color: const Color(0xFF8FA786))),
              const SizedBox(height: 14),
              _stat('모은 별 Total stars', '${p.totalStars}', theme),
              _stat('해본 놀이 Activities', '${p.activities}', theme),
              _stat('${tallyLabel(track)} Built', '${p.tally}', theme),
              const SizedBox(height: 14),
              _closeBtn(context, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, TrackTheme theme) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: en(14, color: const Color(0xFF5C7A52))),
            Text(value, style: kr(22, color: theme.ink)),
          ],
        ),
      );

  Widget _closeBtn(BuildContext context, TrackTheme theme) => SizedBox(
        width: double.infinity,
        child: ChunkyButton(
          onTap: () => Navigator.of(context).pop(),
          color: theme.ink,
          radius: 16,
          child: Text('닫기', textAlign: TextAlign.center, style: kr(20, color: Colors.white)),
        ),
      );
}
