import '../theme/tokens.dart';
import 'models.dart';
import 'seed_data.dart';
import 'sprout_data.dart';
import 'tree_data.dart';

/// Per-track accessors so the screens can stay track-generic.

List<GameDef> gamesFor(Track t) => switch (t) {
      Track.seed => seedGames,
      Track.sprout => sproutGames,
      Track.tree => treeGames,
    };

List<EpisodeDef> episodesFor(Track t) => switch (t) {
      Track.seed => seedEpisodes,
      Track.sprout => sproutEpisodes,
      Track.tree => treeEpisodes,
    };

GameDef gameDef(Track t, String id) =>
    gamesFor(t).firstWhere((g) => g.id == id);

/// Course section header (title, english subtitle).
(String, String) courseHeader(Track t) => switch (t) {
      Track.seed => ('🗺️ 코스', '${seedEpisodes.length} lessons'),
      Track.sprout => ('🗺️ 받침 코스', '${sproutEpisodes.length} lessons'),
      Track.tree => ('📖 묵묵의 글자 되찾기', '${treeEpisodes.length} lessons'),
    };

String epChipLabel(Track t, int n) => t == Track.tree ? 'CH $n' : 'LESSON $n';

/// Third gallery section header (title, english subtitle).
(String, String) gallerySection(Track t) => switch (t) {
      Track.tree => ('💬 오늘의 문장', 'read aloud'),
      _ => ('🧩 자모 친구', 'letter monsters'),
    };

/// Whether the gallery shows jamo monsters (seed/sprout) or sentences (tree).
bool galleryIsJamo(Track t) => t != Track.tree;

/// Preview words for an episode intro (seed/sprout); empty for tree.
List<Word> episodeWords(Track t, EpisodeDef ep) => switch (t) {
      Track.seed => seedByTheme(ep.theme),
      Track.sprout => ep.stage == 'all'
          ? sproutWords
          : byStage(ep.stage is int ? ep.stage as int : 0),
      Track.tree => const [],
    };
