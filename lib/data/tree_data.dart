import 'models.dart';

/// Tree (큰나무) track data — ported from MonsterHangul_C_v1.html.

const List<String> treeSents = [
  '곰이 밥을 먹어',
  '지유가 노래를 불러',
  '강아지가 공을 물어',
  '나나가 꽃을 봐',
  '아기가 우유를 마셔',
  '리오가 책을 읽어',
  '새가 하늘을 날아',
  '파도가 별을 세어',
  '토끼가 당근을 먹어',
  '엄마가 빵을 구워',
  '고양이가 쥐를 잡아',
  '친구가 손을 흔들어',
  '해가 산을 비춰',
  '나비가 꽃에 앉아',
  '동생이 물을 쏟아',
  '할머니가 옛날 이야기를 해',
];

class Noun {
  final String w;
  final String p;
  const Noun(this.w, this.p);
}

const List<Noun> treeNouns = [
  Noun('곰', '🐻'),
  Noun('나비', '🦋'),
  Noun('책', '📖'),
  Noun('사과', '🍎'),
  Noun('공', '⚽'),
  Noun('노래', '🎵'),
  Noun('꽃', '🌸'),
  Noun('우유', '🥛'),
  Noun('밥', '🍚'),
  Noun('별', '⭐'),
  Noun('강아지', '🐶'),
  Noun('물', '💧'),
  Noun('손', '✋'),
  Noun('친구', '🧒'),
];

class Honor {
  final String c; // casual
  final String h; // honorific (correct)
  final List<String> d; // distractors
  const Honor(this.c, this.h, this.d);
}

const List<Honor> treeHonor = [
  Honor('안녕', '안녕하세요', ['안녕히', '반가워']),
  Honor('고마워', '고맙습니다', ['미안해', '괜찮아']),
  Honor('밥 먹어', '진지 드세요', ['밥 줘', '먹었어']),
  Honor('잘 자', '안녕히 주무세요', ['잘 잤어', '자라']),
  Honor('줘', '주세요', ['줄게', '받아']),
  Honor('뭐 해?', '뭐 하세요?', ['뭐 했어?', '놀자']),
  Honor('미안해', '죄송합니다', ['고마워', '괜찮아']),
  Honor('잘 가', '안녕히 가세요', ['어서 와', '또 봐']),
];

class TypedSentence {
  final String s;
  final String t; // 평서 / 의문 / 감탄 / 명령
  const TypedSentence(this.s, this.t);
}

const List<TypedSentence> treeTyped = [
  TypedSentence('곰이 자.', '평서'),
  TypedSentence('밥을 먹어.', '평서'),
  TypedSentence('꽃이 폈어.', '평서'),
  TypedSentence('너도 갈래?', '의문'),
  TypedSentence('이게 뭐야?', '의문'),
  TypedSentence('누가 왔어?', '의문'),
  TypedSentence('와, 예쁘다!', '감탄'),
  TypedSentence('정말 크다!', '감탄'),
  TypedSentence('우아, 멋져!', '감탄'),
  TypedSentence('빨리 와!', '명령'),
  TypedSentence('문 닫아!', '명령'),
  TypedSentence('조용히 해!', '명령'),
];

const List<String> treeSentenceTypes = ['평서', '의문', '감탄', '명령'];

class SpacingItem {
  final String j; // joined (no spaces)
  final String s; // correctly spaced
  const SpacingItem(this.j, this.s);
}

const List<SpacingItem> treeSpacing = [
  SpacingItem('나는밥을먹어', '나는 밥을 먹어'),
  SpacingItem('곰이공을차', '곰이 공을 차'),
  SpacingItem('빨간사과가맛있어', '빨간 사과가 맛있어'),
  SpacingItem('지유가노래를불러', '지유가 노래를 불러'),
  SpacingItem('새가하늘을날아', '새가 하늘을 날아'),
  SpacingItem('나비가꽃에앉아', '나비가 꽃에 앉아'),
  SpacingItem('친구가손을흔들어', '친구가 손을 흔들어'),
  SpacingItem('아기가우유를마셔', '아기가 우유를 마셔'),
  SpacingItem('해가산을비춰', '해가 산을 비춰'),
  SpacingItem('동생이물을쏟아', '동생이 물을 쏟아'),
];

class Question {
  final String q;
  final String a;
  final List<String> o;
  const Question(this.q, this.a, this.o);
}

class Passage {
  final String t;
  final List<Question> qs;
  const Passage(this.t, this.qs);
}

const List<Passage> treePassages = [
  Passage('지유는 강아지를 좋아해요. 강아지 이름은 콩이예요. 콩이는 공놀이를 제일 좋아해요.', [
    Question('강아지 이름은?', '콩이', ['콩이', '지유', '공이']),
    Question('콩이가 좋아하는 것은?', '공놀이', ['공놀이', '산책', '간식']),
  ]),
  Passage('어느 날 묵묵이 마을의 글자를 숨겼어요. 가온 친구들이 글자를 찾으러 떠나요. 나나가 첫 번째 글자를 찾았어요!', [
    Question('글자를 숨긴 건 누구?', '묵묵', ['묵묵', '나나', '지유']),
    Question('첫 글자를 찾은 친구는?', '나나', ['나나', '리오', '파도']),
  ]),
  Passage('봄이 왔어요. 나무에 싹이 났어요. 꽃이 활짝 폈어요. 나비가 날아왔어요.', [
    Question('무슨 계절이에요?', '봄', ['봄', '여름', '겨울']),
    Question('마지막에 온 것은?', '나비', ['나비', '꽃', '싹']),
  ]),
  Passage('리오는 그림을 잘 그려요. 오늘은 바다를 그렸어요. 파란 물고기도 그렸어요.', [
    Question('리오가 잘하는 것은?', '그림', ['그림', '노래', '춤']),
    Question('무엇을 그렸어요?', '바다', ['바다', '산', '하늘']),
  ]),
  Passage('파도는 별을 좋아해요. 밤마다 창밖을 봐요. 오늘은 별똥별을 봤어요. 소원을 빌었어요.', [
    Question('파도가 좋아하는 것은?', '별', ['별', '달', '해']),
    Question('오늘 본 것은?', '별똥별', ['별똥별', '무지개', '구름']),
  ]),
];

const List<List<String>> treeStories = [
  ['아침에 일어나요', '밥을 먹어요', '학교에 가요', '친구를 만나요'],
  ['씨앗을 심어요', '물을 줘요', '싹이 나요', '꽃이 펴요'],
  ['묵묵이 글자를 숨겼어요', '친구들이 찾으러 가요', '글자를 찾았어요', '마을이 밝아졌어요'],
  ['배가 고파요', '요리를 해요', '맛있게 먹어요', '설거지를 해요'],
  ['비가 와요', '우산을 써요', '무지개가 떠요', '밖으로 나가요'],
];

class DialogChoice {
  final String t;
  final bool ok;
  const DialogChoice(this.t, this.ok);
}

class DialogStep {
  final String who; // 'them' | 'me0' | 'choice'
  final String? t;
  final List<DialogChoice>? o;
  const DialogStep({required this.who, this.t, this.o});
}

class Dialogue {
  final String title;
  final List<DialogStep> steps;
  const Dialogue(this.title, this.steps);
}

const List<Dialogue> treeDialogues = [
  Dialogue('가게에서 주문하기', [
    DialogStep(who: 'them', t: '어서 오세요! 뭐 드릴까요?'),
    DialogStep(who: 'choice', o: [
      DialogChoice('우유 주세요', true),
      DialogChoice('우유 줘', false),
      DialogChoice('우유', false),
    ]),
    DialogStep(who: 'them', t: '네, 여기 있어요!'),
    DialogStep(who: 'choice', o: [
      DialogChoice('고맙습니다', true),
      DialogChoice('오케이', false),
    ]),
  ]),
  Dialogue('길 묻기', [
    DialogStep(who: 'me0', t: '화장실이 어디예요?'),
    DialogStep(who: 'them', t: '음...'),
    DialogStep(who: 'choice', o: [
      DialogChoice('알려주셔서 감사합니다', true),
      DialogChoice('빨리 말해', false),
    ]),
  ]),
  Dialogue('친구에게 인사', [
    DialogStep(who: 'them', t: '안녕! 잘 지냈어?'),
    DialogStep(who: 'choice', o: [
      DialogChoice('응, 잘 지냈어!', true),
      DialogChoice('몰라', false),
    ]),
    DialogStep(who: 'them', t: '오늘 같이 놀래?'),
    DialogStep(who: 'choice', o: [
      DialogChoice('좋아!', true),
      DialogChoice('싫어', false),
    ]),
  ]),
  Dialogue('선생님께', [
    DialogStep(who: 'them', t: '숙제 다 했니?'),
    DialogStep(who: 'choice', o: [
      DialogChoice('네, 다 했어요', true),
      DialogChoice('응 했어', false),
    ]),
  ]),
];

class ClozeDialog {
  final String a;
  final String bPre;
  final String bPost;
  final List<String> o;
  final String c;
  const ClozeDialog(this.a, this.bPre, this.bPost, this.o, this.c);
}

const List<ClozeDialog> treeClozeD = [
  ClozeDialog('안녕! 잘 지냈어?', '응, ', '!', ['잘 지냈어', '졸려', '몰라'], '잘 지냈어'),
  ClozeDialog('생일 축하해!', '', '', ['고마워', '싫어', '왜'], '고마워'),
  ClozeDialog('이거 같이 먹을래?', '', '', ['좋아!', '아니야 너 가', '조용히 해'], '좋아!'),
  ClozeDialog('미안해, 늦었어.', '', '', ['괜찮아', '나빠', '싫어'], '괜찮아'),
  ClozeDialog('도와줄까?', '', '', ['고마워!', '됐어', '몰라'], '고마워!'),
  ClozeDialog('잘 가!', '', '', ['잘 가!', '어서 와', '뭐'], '잘 가!'),
];

/// Used for both 반대말(antonym) and 뜻(meaning) rounds.
class WordSense {
  final String w;
  final String o; // correct
  final List<String> d; // distractors
  const WordSense(this.w, this.o, this.d);
}

const List<WordSense> treeAnt = [
  WordSense('크다', '작다', ['높다', '많다']),
  WordSense('높다', '낮다', ['길다', '넓다']),
  WordSense('많다', '적다', ['크다', '빠르다']),
  WordSense('빠르다', '느리다', ['밝다', '작다']),
  WordSense('밝다', '어둡다', ['높다', '맑다']),
  WordSense('깨끗하다', '더럽다', ['예쁘다', '작다']),
  WordSense('길다', '짧다', ['넓다', '크다']),
  WordSense('뜨겁다', '차갑다', ['맵다', '달다']),
];

const List<WordSense> treeMean = [
  WordSense('강아지', '멍멍 짖는 동물', ['야옹 우는 동물', '하늘을 나는 것']),
  WordSense('사과', '빨갛고 달콤한 과일', ['노랗고 긴 과일', '하얀 음료']),
  WordSense('우유', '하얗고 마시는 것', ['빨간 과일', '밤하늘에 뜨는 것']),
  WordSense('별', '밤하늘에 반짝이는 것', ['물에 사는 것', '땅을 파는 것']),
  WordSense('책', '읽는 것', ['먹는 것', '신는 것']),
  WordSense('우산', '비 올 때 쓰는 것', ['머리에 쓰는 모자', '발에 신는 것']),
];

class ErrorItem {
  final String wrong;
  final String bad;
  final String fix;
  const ErrorItem(this.wrong, this.bad, this.fix);
}

const List<ErrorItem> treeErrors = [
  ErrorItem('고미 밥을 먹어', '고미', '곰이'),
  ErrorItem('곰이 바블 먹어', '바블', '밥을'),
  ErrorItem('지유가 노래을 불러', '노래을', '노래를'),
  ErrorItem('새가 하늘를 날아', '하늘를', '하늘을'),
  ErrorItem('토끼가 당근를 먹어', '당근를', '당근을'),
  ErrorItem('아기가 우유을 마셔', '우유을', '우유를'),
  ErrorItem('나비가 꽃를 봐', '꽃를', '꽃을'),
  ErrorItem('친구가 손을 흔드러', '흔드러', '흔들어'),
];

const List<GameDef> treeGames = [
  GameDef('order', '어순 배열', '🧩'),
  GameDef('cloze', '문장 빈칸', '⬜'),
  GameDef('particle', '조사 고르기', '🔗'),
  GameDef('honor', '높임말', '🙇'),
  GameDef('stype', '문장 종류', '❓'),
  GameDef('spacing', '띄어쓰기', '␣'),
  GameDef('reading', '읽기 이해', '📖'),
  GameDef('story', '이야기 순서', '🔢'),
  GameDef('dialog', '대화 선택', '💬'),
  GameDef('clozed', '빈칸 대화', '🗨️'),
  GameDef('anti', '반대말·뜻', '🔁'),
  GameDef('fix', '문장 고치기', '🩹'),
];

const List<EpisodeDef> treeEpisodes = [
  EpisodeDef(n: 1, theme: '문장 만들기', em: '🧩', game: 'order', blurb: '묵묵이 단어를 흩어놨어요. 문장으로 모아요!'),
  EpisodeDef(n: 2, theme: '문장 빈칸', em: '⬜', game: 'cloze', blurb: '사라진 단어를 찾아 넣어요.'),
  EpisodeDef(n: 3, theme: '조사 ①·②', em: '🔗', game: 'particle', blurb: '은/는·이/가·을/를을 맞춰요.'),
  EpisodeDef(n: 4, theme: '높임말', em: '🙇', game: 'honor', blurb: '어른께는 높임말로!'),
  EpisodeDef(n: 5, theme: '문장 종류', em: '❓', game: 'stype', blurb: '묻는 말? 느낌 말? 시키는 말?'),
  EpisodeDef(n: 6, theme: '띄어쓰기', em: '␣', game: 'spacing', blurb: '붙은 글자에 칸을 넣어요.'),
  EpisodeDef(n: 7, theme: '읽기', em: '📖', game: 'reading', blurb: '글을 읽고 질문에 답해요.'),
  EpisodeDef(n: 8, theme: '이야기 순서', em: '🔢', game: 'story', blurb: '문장을 순서대로 놓아요.'),
  EpisodeDef(n: 9, theme: '대화', em: '💬', game: 'dialog', blurb: '상황에 맞게 말해요.'),
  EpisodeDef(n: 10, theme: '문장 고치기', em: '🩹', game: 'fix', blurb: '틀린 곳을 찾아 고쳐요!'),
];
