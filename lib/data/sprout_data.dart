import 'models.dart';

/// Minimal pair for the vowel-swap game (곰→감 etc.).
class MinPair {
  final String f; // from word
  final String fp; // from emoji
  final String t; // to word
  final String tp; // to emoji
  final String v; // target vowel
  const MinPair(this.f, this.fp, this.t, this.tp, this.v);
}

/// Sprout (새싹) vocabulary — `s` is the batchim stage.
const List<Word> sproutWords = [
  Word('나무', e: 'tree', p: '🌳', s: 0),
  Word('우유', e: 'milk', p: '🥛', s: 0),
  Word('비', e: 'rain', p: '🌧️', s: 0),
  Word('코', e: 'nose', p: '👃', s: 0),
  Word('토끼', e: 'rabbit', p: '🐰', s: 0),
  Word('나비', e: 'butterfly', p: '🦋', s: 0),
  Word('오리', e: 'duck', p: '🦆', s: 0),
  Word('포도', e: 'grape', p: '🍇', s: 0),
  Word('모자', e: 'hat', p: '🧢', s: 0),
  Word('가위', e: 'scissors', p: '✂️', s: 0),
  Word('머리', e: 'head', p: '💆', s: 0),
  Word('치즈', e: 'cheese', p: '🧀', s: 0),
  Word('손', e: 'hand', p: '✋', s: 1),
  Word('눈', e: 'eye', p: '👁️', s: 1),
  Word('문', e: 'door', p: '🚪', s: 1),
  Word('곰', e: 'bear', p: '🐻', s: 1),
  Word('밤', e: 'chestnut', p: '🌰', s: 1),
  Word('공', e: 'ball', p: '⚽', s: 1),
  Word('빵', e: 'bread', p: '🍞', s: 1),
  Word('별', e: 'star', p: '⭐', s: 1),
  Word('물', e: 'water', p: '💧', s: 1),
  Word('발', e: 'foot', p: '🦶', s: 1),
  Word('달', e: 'moon', p: '🌙', s: 1),
  Word('말', e: 'horse', p: '🐴', s: 1),
  Word('밥', e: 'rice', p: '🍚', s: 2),
  Word('책', e: 'book', p: '📖', s: 2),
  Word('약', e: 'medicine', p: '💊', s: 2),
  Word('입', e: 'mouth', p: '👄', s: 2),
  Word('집', e: 'house', p: '🏠', s: 2),
  Word('컵', e: 'cup', p: '🥤', s: 2),
  Word('잎', e: 'leaf', p: '🍃', s: 2),
  Word('옷', e: 'clothes', p: '👕', s: 3),
  Word('꽃', e: 'flower', p: '🌸', s: 3),
  Word('빛', e: 'light', p: '✨', s: 3),
  Word('낮', e: 'daytime', p: '☀️', s: 3),
];

const List<MinPair> sproutMinPairs = [
  MinPair('곰', '🐻', '감', '🟠', 'ㅏ'),
  MinPair('물', '💧', '말', '🐴', 'ㅏ'),
  MinPair('손', '✋', '산', '⛰️', 'ㅏ'),
  MinPair('발', '🦶', '벌', '🐝', 'ㅓ'),
  MinPair('곰', '🐻', '굼', '🐛', 'ㅜ'),
];

const List<GameDef> sproutGames = [
  GameDef('assemble', '자모 조립', '🧱'),
  GameDef('addbatchim', '받침 붙이기', '🔡'),
  GameDef('cloze', '자모 빈칸', '⬜'),
  GameDef('order', '자모 순서', '🔀'),
  GameDef('dictation', '받아쓰기', '✍️'),
  GameDef('sound', '소리→자모', '🔊'),
  GameDef('firstcho', '초성 찾기', '1️⃣'),
  GameDef('findbatchim', '받침 찾기', '🔚'),
  GameDef('vowelswap', '모음 바꾸기', '🔁'),
  GameDef('sortb', '받침 분류', '🧺'),
  GameDef('syllables', '음절 세기', '🔢'),
  GameDef('combine', '글자 합치기', '➕'),
];

const List<EpisodeDef> sproutEpisodes = [
  EpisodeDef(n: 1, theme: '모음 친구', em: '🅰️', jamo: ['ㅇ'], game: 'sound', stage: 'all'),
  EpisodeDef(n: 2, theme: '자음+ㅏ', em: '🧱', jamo: ['ㄱ', 'ㄴ'], game: 'assemble', stage: 0),
  EpisodeDef(n: 3, theme: '모음 모으기', em: '🔤', jamo: ['ㅁ', 'ㅂ'], game: 'cloze', stage: 0),
  EpisodeDef(n: 4, theme: '받침 없는 단어', em: '🌳', jamo: ['ㅅ', 'ㅈ'], game: 'combine', stage: 0),
  EpisodeDef(n: 5, theme: '쉬운 받침 ①', em: '🐻', jamo: ['ㄴ', 'ㅁ'], game: 'addbatchim', stage: 1),
  EpisodeDef(n: 6, theme: '쉬운 받침 ②', em: '⚽', jamo: ['ㅇ', 'ㄹ'], game: 'findbatchim', stage: 1),
  EpisodeDef(n: 7, theme: '또렷한 받침', em: '🍚', jamo: ['ㄱ', 'ㅋ'], game: 'assemble', stage: 2),
  EpisodeDef(n: 8, theme: '헷갈리는 받침', em: '👕', jamo: ['ㅊ', 'ㅌ'], game: 'sortb', stage: 3),
  EpisodeDef(n: 9, theme: '받아쓰기', em: '✍️', jamo: ['ㅍ', 'ㅎ'], game: 'dictation', stage: 1),
  EpisodeDef(n: 10, theme: '음절·합치기', em: '➕', jamo: ['ㄷ', 'ㄹ'], game: 'syllables', stage: 0),
];

// Pool helpers (mirror gamePool() in the MVP).
List<Word> byStage(int s) => sproutWords.where((w) => w.s == s).toList();
List<Word> singleChar(List<Word> a) => a.where((w) => w.k.length == 1).toList();
List<Word> multiChar(List<Word> a) => a.where((w) => w.k.length >= 2).toList();
List<Word> batchimWords() => sproutWords.where((w) => w.s >= 1).toList();
