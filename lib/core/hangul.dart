/// Hangul jamo engine — ported from the MVP's JS engine.
/// Decomposes/composes 한글 syllables into 초성/중성/종성 (cho/jung/jong).
library;

const List<String> kCho = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ', 'ㅆ', 'ㅇ', //
  'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'
];

const List<String> kJung = [
  'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ', 'ㅗ', 'ㅘ', 'ㅙ', //
  'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ', 'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ'
];

const List<String> kJong = [
  '', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ', 'ㄻ', 'ㄼ', 'ㄽ', //
  'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ', 'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ',
  'ㅍ', 'ㅎ'
];

/// Jamo "type": consonant (cho), vowel (jung), batchim (jong).
enum JamoType { c, v, b }

class Jamo {
  final String j;
  final JamoType t;
  const Jamo(this.j, this.t);
}

/// Decompose a single syllable into [cho, jung, jong]; null if not 한글.
List<String>? decompose(String ch) {
  if (ch.isEmpty) return null;
  final c = ch.codeUnitAt(0) - 0xAC00;
  if (c < 0 || c > 11171) return null;
  return [kCho[c ~/ 588], kJung[(c % 588) ~/ 28], kJong[c % 28]];
}

/// Compose a syllable from jamo. Falls back to concatenation if invalid.
String compose(String cho, String jung, [String? jong]) {
  final ci = kCho.indexOf(cho);
  final ji = kJung.indexOf(jung);
  final gi = (jong != null && jong.isNotEmpty) ? kJong.indexOf(jong) : 0;
  if (ci < 0 || ji < 0) return cho + jung;
  return String.fromCharCode(0xAC00 + (ci * 21 + ji) * 28 + gi);
}

/// Decompose a whole word into an ordered list of typed jamo.
List<Jamo> decomposeTyped(String word) {
  final out = <Jamo>[];
  for (final ch in word.split('')) {
    final d = decompose(ch);
    if (d != null) {
      out.add(Jamo(d[0], JamoType.c));
      out.add(Jamo(d[1], JamoType.v));
      if (d[2].isNotEmpty) out.add(Jamo(d[2], JamoType.b));
    } else {
      out.add(Jamo(ch, JamoType.c));
    }
  }
  return out;
}

String choOf(String word) {
  final d = decompose(word[0]);
  return d != null ? d[0] : word[0];
}

String jongOf(String ch) {
  final d = decompose(ch);
  return d != null ? d[2] : '';
}

bool hasBatchim(String word) {
  for (final ch in word.split('')) {
    final d = decompose(ch);
    if (d != null && d[2].isNotEmpty) return true;
  }
  return false;
}

/// Whether the last char carries a batchim — used to pick 조사 (은/는, 이/가, 을/를).
bool lastHasBatchim(String word) {
  if (word.isEmpty) return false;
  final ch = word[word.length - 1];
  final c = ch.codeUnitAt(0) - 0xAC00;
  if (c < 0 || c > 11171) return false;
  return (c % 28) != 0;
}

enum ParticleKind { topic, subject, object }

String particle(String word, ParticleKind kind) {
  final b = lastHasBatchim(word);
  switch (kind) {
    case ParticleKind.topic:
      return b ? '은' : '는';
    case ParticleKind.subject:
      return b ? '이' : '가';
    case ParticleKind.object:
      return b ? '을' : '를';
  }
}

const List<String> kVowelSet = [
  'ㅏ', 'ㅓ', 'ㅗ', 'ㅜ', 'ㅡ', 'ㅣ', 'ㅐ', 'ㅔ', 'ㅑ', 'ㅕ', 'ㅛ', 'ㅠ'
];
const List<String> kConsonantSet = [
  'ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'
];
const List<String> kBatchimSet = [
  'ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅅ', 'ㅇ'
];
