/// Data-driven unit content for the 8-beat EpisodeEngine (round-based).
/// One Unit = one episode. See docs/learning-design-02-loop.md & 04-scenario.
library;

class SongVerse {
  final String gesture; // emoji
  final String en; // coach line (English)
  final String hook; // Korean hook (may contain ○○)
  final String speak; // TTS text
  const SongVerse(this.gesture, this.en, this.hook, this.speak);
}

class Choice {
  final String text;
  final bool correct;
  const Choice(this.text, {this.correct = false});
}

class Expression {
  final String id;
  final String ko; // may contain ○○ placeholder
  final String en;
  const Expression(this.id, this.ko, this.en);
}

/// One comprehension round: a situation → choose the right phrase.
class ComprehendItem {
  final String exprId; // which expression this checks
  final String emoji;
  final String promptKo;
  final List<Choice> choices;
  const ComprehendItem(this.exprId, this.emoji, this.promptKo, this.choices);
}

/// One transfer round: a NEW situation → produce/choose the phrase.
class TransferItem {
  final String exprId;
  final String emoji;
  final String sceneKo;
  final List<Choice> choices;
  const TransferItem(this.exprId, this.emoji, this.sceneKo, this.choices);
}

class Unit {
  final String id;
  final int season;
  final String function;
  final String title;
  final String coachColor;
  final String canDo;
  final List<Expression> expressions;
  final List<String> jamo;

  // beat 1 — situation
  final String hookKo;
  final String monsterAsset;
  final String monsterLineKo;
  // beat 2 — objective
  final String objectiveKo;
  final String objectiveEn;
  // beat 3 — song (multiple verses)
  final List<SongVerse> song;
  // beat 4 — syllable clap (M5)
  final List<String> clapWords;
  // (legacy karaoke fields, unused)
  final String karaokePromptKo;
  final List<Choice> karaokeChoices;
  // beat 5 — comprehension (multiple rounds)
  final List<ComprehendItem> comprehend;
  // beat 6 — produce (order parts) + mic
  final String producePromptKo;
  final List<String> produceParts;
  final String produceSpeak;
  // beat 7 — transfer (multiple rounds)
  final List<TransferItem> transfer;
  // beat 8 — rescue
  final String signWord;
  final List<String> reviewExprIds;

  const Unit({
    required this.id,
    required this.season,
    required this.function,
    required this.title,
    required this.coachColor,
    required this.canDo,
    required this.expressions,
    required this.jamo,
    required this.hookKo,
    required this.monsterAsset,
    required this.monsterLineKo,
    required this.objectiveKo,
    required this.objectiveEn,
    required this.song,
    required this.clapWords,
    required this.karaokePromptKo,
    required this.karaokeChoices,
    required this.comprehend,
    required this.producePromptKo,
    required this.produceParts,
    required this.produceSpeak,
    required this.transfer,
    required this.signWord,
    this.reviewExprIds = const [],
  });
}

/// Unit 1 — "만나서 안녕!" (richer ~8–10 min lesson).
const Unit unit1 = Unit(
  id: 'u1',
  season: 1,
  function: 'F1',
  title: '만나서 안녕!',
  coachColor: 'pink',
  canDo: '처음 만난 친구에게 인사하고, 이름을 묻고 답하고, 반가움을 표현할 수 있어요',
  expressions: [
    Expression('greet', '안녕!', 'Hello!'),
    Expression('askname', '이름이 뭐야?', "What's your name?"),
    Expression('introduce', '나는 ○○야!', "I'm ○○!"),
    Expression('nice', '반가워!', 'Nice to meet you!'),
  ],
  jamo: ['ㅇ', 'ㅏ'],
  hookKo: '친구가 인사하고 싶어 해. 근데 말이 막혔네!',
  monsterAsset: 'assets/monsters/monster_ng.png',
  monsterLineKo: '아…녕…?',
  objectiveKo: '처음 만나면! 안녕 → 이름 묻고 → 내 이름 → 반가워!',
  objectiveEn: "Greet, ask & give names, say nice to meet you!",
  song: [
    SongVerse('👋', 'Wave and say 안녕!', '안녕! 안녕! 안녕!', '안녕'),
    SongVerse('🙋', 'Ask — 이름이 뭐야?', '이름이 뭐야?', '이름이 뭐야'),
    SongVerse('👆', 'Point and say — 나는 ○○야!', '나는 ○○야!', '나는 ○○야'),
    SongVerse('💕', 'Smile — 반가워!', '반가워! 반가워!', '반가워'),
  ],
  clapWords: ['안녕', '반가워'],
  karaokePromptKo: '안녕! 안녕! ___',
  karaokeChoices: [
    Choice('안녕!', correct: true),
    Choice('냠냠!'),
  ],
  comprehend: [
    ComprehendItem('greet', '🧒', '친구가 다가와! 들리는 말을 잡아!',
        [Choice('안녕!', correct: true), Choice('잘 가!'), Choice('냠냠!')]),
    ComprehendItem('askname', '🙋', '이름이 궁금할 때! 들리는 말을 잡아!',
        [Choice('이름이 뭐야?', correct: true), Choice('배고파!'), Choice('저리 가!')]),
    ComprehendItem('nice', '🤝', '처음 만났을 때! 들리는 말을 잡아!',
        [Choice('반가워!', correct: true), Choice('싫어!'), Choice('아야!')]),
  ],
  producePromptKo: '이제 네가 인사해봐! 순서대로',
  produceParts: ['안녕!', '나는 ○○야!', '반가워!'],
  produceSpeak: '안녕! 나는 ○○야. 반가워!',
  transfer: [
    TransferItem('introduce', '🛝', '놀이터에 처음 보는 친구가 빤히 봐. 어떻게 인사하지?',
        [Choice('안녕! 나는 ○○야!', correct: true), Choice('잘 자!'), Choice('싫어!')]),
    TransferItem('nice', '🐰', '토끼 친구가 이름을 말했어. 뭐라고 답할까?',
        [Choice('반가워!', correct: true), Choice('잘 가!'), Choice('아야!')]),
  ],
  signWord: '안녕',
  reviewExprIds: [],
);

const List<Unit> units = [unit1];
