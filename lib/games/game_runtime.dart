import '../theme/tokens.dart';

/// Handle passed into each game so it can drive the shared game chrome
/// (progress dots + the win overlay) and record progress.
class GameRuntime {
  final Track track;
  final TrackTheme theme;

  /// Update the progress dots in the top bar.
  final void Function(int total, int done) setDots;

  /// Show the win overlay and record stars for this game/episode.
  final void Function(int stars, String sub) award;

  /// Increment the per-track tally (words/letters/sentences).
  final void Function([int n]) tally;

  const GameRuntime({
    required this.track,
    required this.theme,
    required this.setDots,
    required this.award,
    required this.tally,
  });
}
