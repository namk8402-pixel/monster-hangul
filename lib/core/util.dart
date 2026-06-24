import 'dart:math';

final Random _rng = Random();

T rnd<T>(List<T> a) => a[_rng.nextInt(a.length)];

int rndInt(int maxExclusive) => _rng.nextInt(maxExclusive);

double rndDouble() => _rng.nextDouble();

List<T> shuffled<T>(List<T> a) {
  final b = List<T>.of(a);
  for (var i = b.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = b[i];
    b[i] = b[j];
    b[j] = tmp;
  }
  return b;
}

/// n random items from [arr] excluding [ex].
List<T> sample<T>(List<T> arr, int n, [T? ex]) {
  final pool = ex == null ? arr : arr.where((x) => x != ex).toList();
  return shuffled(pool).take(n).toList();
}

/// Pick from [arr], or from [fallback] when empty.
T pick<T>(List<T> arr, List<T> fallback) =>
    rnd(arr.isNotEmpty ? arr : fallback);
