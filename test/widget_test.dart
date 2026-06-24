import 'package:flutter_test/flutter_test.dart';

import 'package:monster_hangul/core/hangul.dart';

void main() {
  test('decompose/compose round-trips a syllable with batchim', () {
    final d = decompose('곰');
    expect(d, ['ㄱ', 'ㅗ', 'ㅁ']);
    expect(compose('ㄱ', 'ㅗ', 'ㅁ'), '곰');
  });

  test('particle picks the right 조사 by final batchim', () {
    expect(particle('곰', ParticleKind.subject), '이');
    expect(particle('나비', ParticleKind.subject), '가');
  });
}
