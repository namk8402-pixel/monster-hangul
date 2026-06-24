import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/progress.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../data/units.dart';
import 'dashboard_screen.dart';
import 'episode_engine.dart';
import 'mechanic_test_screen.dart';
import 'track_screen.dart';

/// The shell: pick an age track. Mirrors MonsterHangul.html.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = TrackTheme.of(Track.sprout);
    return Scaffold(
      backgroundColor: theme.bg,
      body: ChunkyBackground(
        theme: theme,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Bob(child: Mascot(size: 124, color: AppColors.lime)),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '몬스터 ', style: kr(64, color: theme.ink)),
                      TextSpan(text: '한글', style: kr(64, color: AppColors.lime)),
                    ]),
                  ),
                  const SizedBox(height: 4),
                  Text('자모를 조립해요 · build the letters',
                      style: en(15, color: const Color(0xFF5C7A52))),
                  const SizedBox(height: 18),
                  _ageCard(context, Track.seed, live: true),
                  const SizedBox(height: 13),
                  _ageCard(context, Track.sprout, live: true),
                  const SizedBox(height: 13),
                  _ageCard(context, Track.tree, live: true),
                  const SizedBox(height: 16),
                  ChunkyButton(
                    onTap: () => _showReport(context),
                    child: Text('👪 전체 리포트', style: kr(18, color: theme.ink)),
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    onTap: () {
                      sfx.tap();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EpisodeEngine(unit: unit1)),
                      );
                    },
                    color: AppColors.pink,
                    shadowColor: const Color(0xFFD14E82),
                    child: Text('✨ 에피소드 1 (Unit 1)',
                        style: kr(18, color: Colors.white)),
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    onTap: () {
                      sfx.tap();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DashboardScreen()),
                      );
                    },
                    color: AppColors.blue,
                    shadowColor: const Color(0xFF2487DB),
                    child: Text('📊 학습 리포트', style: kr(18, color: Colors.white)),
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    onTap: () {
                      sfx.tap();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MechanicTestScreen()),
                      );
                    },
                    color: AppColors.purple,
                    shadowColor: const Color(0xFF7A4FD0),
                    child: Text('🧪 메커니즘 테스트', style: kr(18, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ageCard(BuildContext context, Track t, {required bool live}) {
    final theme = TrackTheme.of(Track.sprout);
    final card = Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: chunky(theme.shadow, y: 8),
        gradient: live
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFAFFF6), Color(0xFFE6F8DD)])
            : null,
      ),
      child: Opacity(
        opacity: live ? 1 : 0.6,
        child: Row(
          children: [
            SizedBox(
                width: 54,
                child: Text(t.icon,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 38))),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.nameKr, style: kr(23, color: theme.ink)),
                  Text(t.ageLabel,
                      style: en(12,
                          color: const Color(0xFF5C7A52),
                          weight: FontWeight.w700)),
                ],
              ),
            ),
            if (live)
              Text(t.nameEn,
                  style: en(12,
                      color: const Color(0xFFA6C79B), weight: FontWeight.w900))
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.soft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('곧 만나요',
                    style: en(11,
                        color: const Color(0xFF6E9162),
                        weight: FontWeight.w900)),
              ),
          ],
        ),
      ),
    );

    if (!live) return card;
    return GestureDetector(
      onTap: () {
        sfx.tap();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TrackScreen(track: t)),
        );
      },
      child: card,
    );
  }

  void _showReport(BuildContext context) {
    final store = context.read<ProgressStore>();
    showDialog(
      context: context,
      builder: (_) {
        final total = store.grandTotalStars();
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('부모 리포트', style: kr(24, color: const Color(0xFF2B2350))),
                Text('세 단계 전체 기록 · all tracks',
                    style: en(13, color: const Color(0xFF8FA786))),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFFE7F1), Color(0xFFE9E2FF)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('모은 별 모두 합쳐',
                          style: en(14, color: const Color(0xFF6B6391))),
                      Text('⭐ $total', style: kr(30, color: const Color(0xFF2B2350))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final t in Track.values) _reportRow(store, t),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ChunkyButton(
                    onTap: () => Navigator.of(context).pop(),
                    color: const Color(0xFF2B2350),
                    radius: 16,
                    child: Text('닫기',
                        textAlign: TextAlign.center,
                        style: kr(20, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _reportRow(ProgressStore store, Track t) {
    final p = store.track(t);
    final done = p.activities > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F3FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(t.icon, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.nameKr, style: kr(19, color: const Color(0xFF2B2350))),
                Text(
                  done
                      ? '${p.activities}개 활동, ${tallyLabel(t)} ${p.tally}'
                      : '아직 안 했어요',
                  style: en(12, color: const Color(0xFF8B82AE), weight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Text('⭐ ${p.totalStars}',
              style: kr(18, color: const Color(0xFFE0A91A))),
        ],
      ),
    );
  }
}
