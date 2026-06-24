import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/tokens.dart';

/// Progress for a single track (mirrors the MVP's localStorage shape).
class TrackProgress {
  final Map<String, int> games; // gameId -> best stars
  final Map<int, int> eps; // episode number -> best stars
  int tally; // words/letters/sentences built — per-track meaning

  TrackProgress({
    Map<String, int>? games,
    Map<int, int>? eps,
    this.tally = 0,
  })  : games = games ?? {},
        eps = eps ?? {};

  int get totalStars {
    var s = 0;
    for (final v in games.values) {
      s += v;
    }
    for (final v in eps.values) {
      s += v;
    }
    return s;
  }

  int get activities => games.length + eps.length;

  Map<String, dynamic> toJson() => {
        'games': games,
        'eps': eps.map((k, v) => MapEntry(k.toString(), v)),
        'tally': tally,
      };

  static TrackProgress fromJson(Map<String, dynamic> j) => TrackProgress(
        games: (j['games'] as Map?)?.map(
              (k, v) => MapEntry(k as String, (v as num).toInt()),
            ) ??
            {},
        eps: (j['eps'] as Map?)?.map(
              (k, v) => MapEntry(int.parse(k as String), (v as num).toInt()),
            ) ??
            {},
        tally: (j['tally'] as num?)?.toInt() ?? 0,
      );
}

/// What the per-track tally counts, for the parent report.
String tallyLabel(Track t) => switch (t) {
      Track.seed => '배운 단어',
      Track.sprout => '만든 글자',
      Track.tree => '맞춘 문장',
    };

/// App-wide progress store. Persists each track under `mh_<key>_progress`.
class ProgressStore extends ChangeNotifier {
  final Map<Track, TrackProgress> _byTrack = {
    for (final t in Track.values) t: TrackProgress(),
  };

  SharedPreferences? _prefs;

  TrackProgress track(Track t) => _byTrack[t]!;

  String _key(Track t) => 'mh_${t.key}_progress';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    for (final t in Track.values) {
      final raw = _prefs!.getString(_key(t));
      if (raw != null) {
        try {
          _byTrack[t] = TrackProgress.fromJson(
              jsonDecode(raw) as Map<String, dynamic>);
        } catch (_) {}
      }
    }
    notifyListeners();
  }

  Future<void> _save(Track t) async {
    try {
      await _prefs?.setString(_key(t), jsonEncode(_byTrack[t]!.toJson()));
    } catch (_) {}
  }

  void awardGame(Track t, String gameId, int stars) {
    final p = _byTrack[t]!;
    p.games[gameId] = (p.games[gameId] ?? 0) > stars ? p.games[gameId]! : stars;
    _save(t);
    notifyListeners();
  }

  void awardEpisode(Track t, int epNum, int stars) {
    final p = _byTrack[t]!;
    p.eps[epNum] = (p.eps[epNum] ?? 0) > stars ? p.eps[epNum]! : stars;
    _save(t);
    notifyListeners();
  }

  void addTally(Track t, [int n = 1]) {
    _byTrack[t]!.tally += n;
    _save(t);
    notifyListeners();
  }

  int grandTotalStars() {
    var s = 0;
    for (final p in _byTrack.values) {
      s += p.totalStars;
    }
    return s;
  }
}
