/// Character & jamo-monster asset manifest.
/// Source art lives in assets/idols and assets/monsters (raw originals in assets/raw).
library;

/// One of the K-POP idol heroes (player guides/avatars).
class Idol {
  final String id;
  final String color;
  final String asset;
  final bool active; // false = spare / A-B test variant
  const Idol(this.id, this.color, this.asset, {this.active = true});
}

const List<Idol> idols = [
  Idol('blue', '파랑', 'assets/idols/idol_blue.png'),
  Idol('green', '초록', 'assets/idols/idol_green.png'),
  Idol('orange', '주황', 'assets/idols/idol_orange.png'),
  Idol('pink', '핑크', 'assets/idols/idol_pink.png'),
  Idol('yellow', '노랑', 'assets/idols/idol_yellow_spare.png', active: false),
];

enum MonsterStyle { geometric, animal }

/// A jamo monster: the letter, its romanization, art, and style.
class JamoMonster {
  final String jamo;
  final String roman;
  final String asset;
  final MonsterStyle style;
  const JamoMonster(this.jamo, this.roman, this.asset, this.style);
}

/// All 14 basic consonants + 5 vowels present. (ㄱ has both a geometric and an
/// animal variant.) Vowels are intentionally limited to 5 for now.
const List<JamoMonster> monsters = [
  // vowels
  JamoMonster('ㅏ', 'a', 'assets/monsters/monster_a.png', MonsterStyle.geometric),
  JamoMonster('ㅗ', 'o', 'assets/monsters/monster_o.png', MonsterStyle.geometric),
  JamoMonster('ㅜ', 'u', 'assets/monsters/monster_u_geo.png', MonsterStyle.geometric),
  JamoMonster('ㅡ', 'eu', 'assets/monsters/monster_eu.png', MonsterStyle.geometric),
  JamoMonster('ㅣ', 'i', 'assets/monsters/monster_i.png', MonsterStyle.geometric),
  // consonants
  JamoMonster('ㄱ', 'g', 'assets/monsters/monster_g_geo.png', MonsterStyle.geometric),
  JamoMonster('ㄱ', 'g', 'assets/monsters/monster_g_animal.png', MonsterStyle.animal),
  JamoMonster('ㄴ', 'n', 'assets/monsters/monster_n.png', MonsterStyle.animal),
  JamoMonster('ㄷ', 'd', 'assets/monsters/monster_d.png', MonsterStyle.animal),
  JamoMonster('ㄹ', 'r', 'assets/monsters/monster_r.png', MonsterStyle.geometric),
  JamoMonster('ㅁ', 'm', 'assets/monsters/monster_m.png', MonsterStyle.animal),
  JamoMonster('ㅂ', 'b', 'assets/monsters/monster_b.png', MonsterStyle.geometric),
  JamoMonster('ㅅ', 's', 'assets/monsters/monster_s.png', MonsterStyle.geometric),
  JamoMonster('ㅇ', 'ng', 'assets/monsters/monster_ng.png', MonsterStyle.animal),
  JamoMonster('ㅈ', 'j', 'assets/monsters/monster_j.png', MonsterStyle.geometric),
  JamoMonster('ㅊ', 'ch', 'assets/monsters/monster_ch.png', MonsterStyle.geometric),
  JamoMonster('ㅋ', 'k', 'assets/monsters/monster_k.png', MonsterStyle.animal),
  JamoMonster('ㅌ', 't', 'assets/monsters/monster_t.png', MonsterStyle.geometric),
  JamoMonster('ㅍ', 'p', 'assets/monsters/monster_p.png', MonsterStyle.geometric),
  JamoMonster('ㅎ', 'h', 'assets/monsters/monster_h.png', MonsterStyle.animal),
];

/// First monster art per letter (skips duplicate variants).
JamoMonster? monsterFor(String jamo) {
  for (final m in monsters) {
    if (m.jamo == jamo) return m;
  }
  return null;
}

/// Vowels still without art (not needed for the fun-first situational approach yet).
const List<String> missingVowels = ['ㅓ', 'ㅑ', 'ㅕ', 'ㅛ', 'ㅠ', 'ㅐ', 'ㅔ'];
