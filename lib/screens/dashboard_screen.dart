import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/learning_progress.dart';
import '../data/units.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';

/// Minimal parent dashboard — turns stealth-assessment data into visible
/// learning outcomes. See docs/learning-design-03-assessment-dashboard.md.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = TrackTheme.of(Track.sprout);
    final store = context.watch<LearningStore>();
    final allExpr = [for (final u in units) ...u.expressions];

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
                  child: Row(
                    children: [
                      IconChunkyButton(label: '←', ink: theme.ink, onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 10),
                      Text('부모 리포트', style: kr(25, color: theme.ink)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      // headline metric
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFE7F1), Color(0xFFE9E2FF)]),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('쓸 수 있는 표현', style: en(13, color: const Color(0xFF6B6391))),
                                Text('Phrases mastered', style: en(11, color: const Color(0xFF9890B6))),
                              ],
                            ),
                            Text('${store.masteredCount}',
                                style: kr(40, color: const Color(0xFF2B2350))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _statRow(theme, '🟢 할 수 있어요', store.masteredCount),
                      _statRow(theme, '🟡 연습 중', store.practicedCount),
                      _statRow(theme, '🧩 자모 친구', store.jamoSeen.length, suffix: '/ 24'),
                      const SizedBox(height: 16),
                      Text('표현 숙달 맵', style: kr(20, color: theme.ink)),
                      const SizedBox(height: 8),
                      for (final e in allExpr) _exprRow(theme, store, e),
                      const SizedBox(height: 16),
                      if (store.masteredCount == 0)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.soft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text('아직 기록이 없어요. 에피소드를 한 번 해보세요!',
                              style: en(14, color: const Color(0xFF5C7A52))),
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

  Widget _statRow(TrackTheme theme, String label, int n, {String suffix = ''}) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: chunky(theme.shadow, y: 4)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: kr(18, color: theme.ink)),
            Text('$n $suffix', style: kr(20, color: theme.ink)),
          ],
        ),
      );

  Widget _exprRow(TrackTheme theme, LearningStore store, Expression e) {
    final st = store.expr[e.id]?.state ?? ExprState.unseen;
    final dot = switch (st) {
      ExprState.mastered => '🟢',
      ExprState.practiced => '🟡',
      ExprState.seen => '🔵',
      ExprState.unseen => '⚪',
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Text(dot, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(e.ko, style: kr(18, color: theme.ink))),
          Text(e.en, style: en(12, color: const Color(0xFF9890B6))),
        ],
      ),
    );
  }
}
