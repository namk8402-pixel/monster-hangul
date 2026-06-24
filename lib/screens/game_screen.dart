import 'package:flutter/material.dart';

import '../core/audio.dart';
import '../core/progress.dart';
import '../games/game_runtime.dart';
import '../games/registry.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import '../widgets/mascot.dart';

/// Whether a game was launched standalone (free) or from an episode/lesson.
class GameContext {
  final bool isEpisode;
  final String gameId;
  final int? epNum;
  const GameContext.free(this.gameId)
      : isEpisode = false,
        epNum = null;
  const GameContext.episode(this.epNum, this.gameId) : isEpisode = true;
}

class GameScreen extends StatefulWidget {
  final Track track;
  final String gameId;
  final String gameName;
  final GameContext ctx;
  final ProgressStore store;
  const GameScreen({
    super.key,
    required this.track,
    required this.gameId,
    required this.gameName,
    required this.ctx,
    required this.store,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int _dotsTotal = 0;
  int _dotsDone = 0;
  int _restart = 0;
  bool _won = false;
  int _winStars = 3;
  String _winSub = 'Great job!';
  bool _confetti = false;

  late GameRuntime _runtime;

  @override
  void initState() {
    super.initState();
    _buildRuntime();
  }

  void _buildRuntime() {
    final theme = TrackTheme.of(widget.track);
    _runtime = GameRuntime(
      track: widget.track,
      theme: theme,
      setDots: (total, done) {
        if (!mounted) return;
        setState(() {
          _dotsTotal = total;
          _dotsDone = done;
        });
      },
      award: (stars, sub) {
        if (!mounted) return;
        sfx.ding();
        if (widget.ctx.isEpisode) {
          widget.store.awardEpisode(widget.track, widget.ctx.epNum!, stars);
        } else {
          widget.store.awardGame(widget.track, widget.gameId, stars);
        }
        setState(() {
          _won = true;
          _winStars = stars;
          _winSub = sub;
          _confetti = true;
        });
      },
      tally: ([n = 1]) => widget.store.addTally(widget.track, n),
    );
  }

  void _again() {
    setState(() {
      _won = false;
      _confetti = false;
      _dotsDone = 0;
      _restart++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = TrackTheme.of(widget.track);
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
                    _topBar(theme),
                    const SizedBox(height: 10),
                    Expanded(
                      child: KeyedSubtree(
                        key: ValueKey(_restart),
                        child: buildGame(widget.gameId, _runtime),
                      ),
                    ),
                  ],
                ),
              ),
              if (_confetti) Positioned.fill(child: Confetti(key: ValueKey(_restart))),
              if (_won) _winOverlay(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(TrackTheme theme) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconChunkyButton(
            label: '←',
            ink: theme.ink,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(widget.gameName, style: kr(25, color: theme.ink)),
          ),
          Dots(total: _dotsTotal, done: _dotsDone, doneColor: theme.primary),
        ],
      ),
    );
  }

  Widget _winOverlay(TrackTheme theme) {
    return Positioned.fill(
      child: Container(
        color: theme.bg.withValues(alpha: 0.94),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Bob(child: Mascot(size: 104, color: AppColors.orange)),
              const SizedBox(height: 14),
              Text('잘했어요!', style: kr(42, color: theme.ink)),
              const SizedBox(height: 6),
              Text('⭐' * _winStars, style: const TextStyle(fontSize: 38, letterSpacing: 6)),
              const SizedBox(height: 6),
              Text(_winSub, style: en(16, color: const Color(0xFF5C7A52))),
              const SizedBox(height: 14),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ChunkyButton(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text('← 돌아가기', style: kr(20, color: theme.ink)),
                  ),
                  const SizedBox(width: 11),
                  ChunkyButton(
                    onTap: _again,
                    color: theme.primary,
                    shadowColor: const Color(0xFF46A52B),
                    child: Text('다시 Again', style: kr(20, color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
