/// Shared data models for all tracks.
library;

/// A vocabulary word: korean, english, pictograph (emoji), optional stage.
class Word {
  final String k; // korean
  final String e; // english
  final String p; // emoji / picture
  final int s; // batchim stage (sprout): 0 none, 1+ batchim difficulty
  final String t; // theme (seed)
  const Word(this.k, {this.e = '', this.p = '', this.s = 0, this.t = ''});
}

/// A mini-game definition (id, korean name, emoji).
class GameDef {
  final String id;
  final String n;
  final String em;
  const GameDef(this.id, this.n, this.em);
}

/// A lesson/episode definition. Fields used vary per track.
class EpisodeDef {
  final int n;
  final String theme;
  final String em;
  final List<String> jamo; // seed/sprout: featured jamo
  final String game; // game id launched
  final Object? stage; // sprout: int stage or 'all'
  final String blurb; // tree: intro text
  const EpisodeDef({
    required this.n,
    required this.theme,
    required this.em,
    required this.game,
    this.jamo = const [],
    this.stage,
    this.blurb = '',
  });
}

/// Jamo "monster": letter, name, sound.
class JamoInfo {
  final String l;
  final String name;
  final String sound;
  const JamoInfo(this.l, this.name, this.sound);
}

const List<JamoInfo> kJamoFriends = [
  JamoInfo('ㄱ', '기역', '그'),
  JamoInfo('ㄴ', '니은', '느'),
  JamoInfo('ㄷ', '디귿', '드'),
  JamoInfo('ㄹ', '리을', '르'),
  JamoInfo('ㅁ', '미음', '므'),
  JamoInfo('ㅂ', '비읍', '브'),
  JamoInfo('ㅅ', '시옷', '스'),
  JamoInfo('ㅇ', '이응', '응'),
  JamoInfo('ㅈ', '지읒', '즈'),
  JamoInfo('ㅊ', '치읓', '츠'),
  JamoInfo('ㅋ', '키읔', '크'),
  JamoInfo('ㅌ', '티읕', '트'),
  JamoInfo('ㅍ', '피읖', '프'),
  JamoInfo('ㅎ', '히읗', '흐'),
];
