import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/audio.dart';
import 'core/learning_progress.dart';
import 'core/progress.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final store = ProgressStore();
  final learning = LearningStore();
  await store.load();
  await learning.load();
  await speech.init();
  await sfx.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ProgressStore>.value(value: store),
        ChangeNotifierProvider<LearningStore>.value(value: learning),
      ],
      child: const MonsterHangulApp(),
    ),
  );
}

class MonsterHangulApp extends StatelessWidget {
  const MonsterHangulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '몬스터 한글',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
