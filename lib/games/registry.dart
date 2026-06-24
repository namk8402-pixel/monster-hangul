import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'game_runtime.dart';
import 'seed/seed_games.dart' as seed;
import 'sprout/sprout_games.dart';
import 'tree/tree_games.dart' as tree;

/// Build the game widget for [id] given the runtime (which knows the track).
Widget buildGame(String id, GameRuntime rt) {
  switch (rt.track) {
    case Track.seed:
      return seed.buildSeedGame(id, rt);
    case Track.sprout:
      return _sprout(id, rt);
    case Track.tree:
      return tree.buildTreeGame(id, rt);
  }
}

Widget _sprout(String id, GameRuntime rt) {
  switch (id) {
    case 'assemble':
      return AssembleGame(rt);
    case 'addbatchim':
      return AddBatchimGame(rt);
    case 'cloze':
      return ClozeGame(rt);
    case 'order':
      return OrderGame(rt);
    case 'dictation':
      return DictationGame(rt);
    case 'sound':
      return SoundGame(rt);
    case 'firstcho':
      return FirstChoGame(rt);
    case 'findbatchim':
      return FindBatchimGame(rt);
    case 'vowelswap':
      return VowelSwapGame(rt);
    case 'sortb':
      return SortBGame(rt);
    case 'syllables':
      return SyllablesGame(rt);
    case 'combine':
      return CombineGame(rt);
    default:
      return PlaceholderGame(rt: rt, id: id);
  }
}

/// Shown for tracks/games not ported yet.
class PlaceholderGame extends StatelessWidget {
  final GameRuntime rt;
  final String id;
  const PlaceholderGame({super.key, required this.rt, required this.id});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🚧', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text('곧 만나요', style: kr(28, color: rt.theme.ink)),
          const SizedBox(height: 6),
          Text('이 놀이는 준비 중이에요', style: en(14, color: const Color(0xFF8FA786))),
        ],
      ),
    );
  }
}
