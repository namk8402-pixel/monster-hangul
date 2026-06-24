import 'models.dart';

/// Seed (씨앗) track data — ported from MonsterHangul_A_v1.html.

const List<Word> seedWords = [
  Word('안녕', e: 'Hello', p: '👋', t: '인사'),
  Word('고마워', e: 'Thank you', p: '🙏', t: '인사'),
  Word('사랑해', e: 'I love you', p: '❤️', t: '인사'),
  Word('엄마', e: 'Mom', p: '👩', t: '가족'),
  Word('아빠', e: 'Dad', p: '👨', t: '가족'),
  Word('할머니', e: 'Grandma', p: '👵', t: '가족'),
  Word('할아버지', e: 'Grandpa', p: '👴', t: '가족'),
  Word('아기', e: 'Baby', p: '👶', t: '가족'),
  Word('강아지', e: 'Dog', p: '🐶', t: '동물'),
  Word('고양이', e: 'Cat', p: '🐱', t: '동물'),
  Word('토끼', e: 'Rabbit', p: '🐰', t: '동물'),
  Word('곰', e: 'Bear', p: '🐻', t: '동물'),
  Word('새', e: 'Bird', p: '🐦', t: '동물'),
  Word('물고기', e: 'Fish', p: '🐟', t: '동물'),
  Word('사자', e: 'Lion', p: '🦁', t: '동물'),
  Word('코끼리', e: 'Elephant', p: '🐘', t: '동물'),
  Word('밥', e: 'Rice', p: '🍚', t: '음식'),
  Word('우유', e: 'Milk', p: '🥛', t: '음식'),
  Word('물', e: 'Water', p: '💧', t: '음식'),
  Word('사과', e: 'Apple', p: '🍎', t: '음식'),
  Word('바나나', e: 'Banana', p: '🍌', t: '음식'),
  Word('빵', e: 'Bread', p: '🍞', t: '음식'),
  Word('딸기', e: 'Strawberry', p: '🍓', t: '음식'),
  Word('김밥', e: 'Gimbap', p: '🍙', t: '음식'),
  Word('눈', e: 'Eyes', p: '👁️', t: '몸'),
  Word('코', e: 'Nose', p: '👃', t: '몸'),
  Word('입', e: 'Mouth', p: '👄', t: '몸'),
  Word('손', e: 'Hand', p: '✋', t: '몸'),
  Word('발', e: 'Foot', p: '🦶', t: '몸'),
  Word('해', e: 'Sun', p: '☀️', t: '자연'),
  Word('달', e: 'Moon', p: '🌙', t: '자연'),
  Word('별', e: 'Star', p: '⭐', t: '자연'),
  Word('꽃', e: 'Flower', p: '🌸', t: '자연'),
  Word('나무', e: 'Tree', p: '🌳', t: '자연'),
  Word('비', e: 'Rain', p: '🌧️', t: '자연'),
  Word('빨강', e: 'Red', p: '🔴', t: '색깔'),
  Word('노랑', e: 'Yellow', p: '🟡', t: '색깔'),
  Word('파랑', e: 'Blue', p: '🔵', t: '색깔'),
  Word('초록', e: 'Green', p: '🟢', t: '색깔'),
];

class NumWord {
  final String k;
  final int n;
  const NumWord(this.k, this.n);
}

const List<NumWord> seedNums = [
  NumWord('하나', 1),
  NumWord('둘', 2),
  NumWord('셋', 3),
  NumWord('넷', 4),
  NumWord('다섯', 5),
];

class AnimalSound {
  final String s; // onomatopoeia
  final String p; // emoji
  final String k; // animal name
  const AnimalSound(this.s, this.p, this.k);
}

const List<AnimalSound> seedSounds = [
  AnimalSound('멍멍', '🐶', '강아지'),
  AnimalSound('야옹', '🐱', '고양이'),
  AnimalSound('어흥', '🦁', '사자'),
  AnimalSound('짹짹', '🐦', '새'),
  AnimalSound('음매', '🐮', '소'),
  AnimalSound('개굴개굴', '🐸', '개구리'),
];

class AssocPair {
  final String a;
  final String ak;
  final String b;
  final String bk;
  const AssocPair(this.a, this.ak, this.b, this.bk);
}

const List<AssocPair> seedPairs = [
  AssocPair('🐶', '강아지', '🦴', '뼈'),
  AssocPair('🌸', '꽃', '🦋', '나비'),
  AssocPair('🌧️', '비', '☂️', '우산'),
  AssocPair('🐟', '물고기', '💧', '물'),
  AssocPair('👶', '아기', '🍼', '젖병'),
  AssocPair('☀️', '해', '😎', '선글라스'),
];

class RoutineStep {
  final String p;
  final String k;
  const RoutineStep(this.p, this.k);
}

const List<RoutineStep> seedRoutine = [
  RoutineStep('🌅', '일어나요'),
  RoutineStep('🍚', '밥 먹어요'),
  RoutineStep('🪥', '이 닦아요'),
  RoutineStep('😴', '자요'),
];

class PaintColor {
  final String k;
  final int color; // ARGB
  const PaintColor(this.k, this.color);
}

const List<PaintColor> seedPaintColors = [
  PaintColor('빨강', 0xFFFF5C5C),
  PaintColor('노랑', 0xFFFFD23F),
  PaintColor('파랑', 0xFF3DA5FF),
  PaintColor('초록', 0xFF5FC93C),
];

const List<GameDef> seedGames = [
  GameDef('listen', '듣고 찾기', '👂'),
  GameDef('pic2sound', '그림 소리', '🔊'),
  GameDef('memory', '그림 짝', '🃏'),
  GameDef('pop', '풍선', '🎈'),
  GameDef('find', '숨은 그림', '🔍'),
  GameDef('shadow', '그림자', '🌚'),
  GameDef('say', '따라 말하기', '🗣️'),
  GameDef('count', '세어보기', '🔢'),
  GameDef('paint', '색칠', '🎨'),
  GameDef('odd', '다른 그림', '🧐'),
  GameDef('sort', '그림 분류', '🧺'),
  GameDef('sequence', '하루 순서', '⏰'),
  GameDef('song', '노래 빈칸', '🎵'),
  GameDef('soundmatch', '소리 맞히기', '👂'),
  GameDef('assoc', '짝꿍 찾기', '🧦'),
  GameDef('compare', '많다 적다', '⚖️'),
  GameDef('puzzle', '그림 퍼즐', '🧩'),
];

const List<EpisodeDef> seedEpisodes = [
  EpisodeDef(n: 1, theme: '인사', em: '👋', jamo: ['ㅇ'], game: 'say'),
  EpisodeDef(n: 2, theme: '가족', em: '👨‍👩‍👧', jamo: ['ㅁ'], game: 'listen'),
  EpisodeDef(n: 3, theme: '동물', em: '🐶', jamo: ['ㄱ'], game: 'memory'),
  EpisodeDef(n: 4, theme: '동물', em: '🦁', jamo: ['ㅅ'], game: 'pop'),
  EpisodeDef(n: 5, theme: '음식', em: '🍎', jamo: ['ㅂ'], game: 'find'),
  EpisodeDef(n: 6, theme: '음식', em: '🍌', jamo: ['ㄷ'], game: 'soundmatch'),
  EpisodeDef(n: 7, theme: '몸', em: '👀', jamo: ['ㄴ'], game: 'shadow'),
  EpisodeDef(n: 8, theme: '자연', em: '☀️', jamo: ['ㅎ'], game: 'assoc'),
  EpisodeDef(n: 9, theme: '자연', em: '🌸', jamo: ['ㄹ'], game: 'paint'),
  EpisodeDef(n: 10, theme: '색깔', em: '🌈', jamo: ['ㅈ', 'ㅊ'], game: 'sort'),
];

List<Word> seedByTheme(String t) => seedWords.where((w) => w.t == t).toList();
