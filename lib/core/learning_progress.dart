import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Per-expression mastery state (see docs/learning-design-03).
enum ExprState { unseen, seen, practiced, mastered }

class ExprProgress {
  ExprState state;
  int successCount;
  int srsBox; // 0..2 (곧/조금후/나중)
  int lastSeenUnit;
  bool comprehendOk;
  bool produceOk;
  bool transferOk;
  bool pronounced;

  ExprProgress({
    this.state = ExprState.seen,
    this.successCount = 0,
    this.srsBox = 0,
    this.lastSeenUnit = 0,
    this.comprehendOk = false,
    this.produceOk = false,
    this.transferOk = false,
    this.pronounced = false,
  });

  Map<String, dynamic> toJson() => {
        's': state.index,
        'c': successCount,
        'b': srsBox,
        'u': lastSeenUnit,
        'cm': comprehendOk,
        'pr': produceOk,
        'tr': transferOk,
        'pn': pronounced,
      };

  static ExprProgress fromJson(Map<String, dynamic> j) => ExprProgress(
        state: ExprState.values[(j['s'] as num?)?.toInt() ?? 1],
        successCount: (j['c'] as num?)?.toInt() ?? 0,
        srsBox: (j['b'] as num?)?.toInt() ?? 0,
        lastSeenUnit: (j['u'] as num?)?.toInt() ?? 0,
        comprehendOk: j['cm'] == true,
        produceOk: j['pr'] == true,
        transferOk: j['tr'] == true,
        pronounced: j['pn'] == true,
      );
}

/// Child profile + stealth-assessment data, persisted locally.
class LearningStore extends ChangeNotifier {
  static const _key = 'mh_learning_v1';
  SharedPreferences? _prefs;

  String name = '친구';
  String avatarColor = 'blue';
  final Map<String, ExprProgress> expr = {};
  final Set<String> jamoSeen = {};

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        name = j['name'] as String? ?? '친구';
        avatarColor = j['avatar'] as String? ?? 'blue';
        (j['expr'] as Map?)?.forEach((k, v) {
          expr[k as String] = ExprProgress.fromJson(v as Map<String, dynamic>);
        });
        jamoSeen.addAll((j['jamo'] as List?)?.cast<String>() ?? const []);
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _prefs?.setString(
          _key,
          jsonEncode({
            'name': name,
            'avatar': avatarColor,
            'expr': expr.map((k, v) => MapEntry(k, v.toJson())),
            'jamo': jamoSeen.toList(),
          }));
    } catch (_) {}
  }

  void setProfile(String n, String color) {
    name = n.trim().isEmpty ? '친구' : n.trim();
    avatarColor = color;
    _save();
    notifyListeners();
  }

  ExprProgress _e(String id) => expr.putIfAbsent(id, () => ExprProgress());

  void onSeen(String id, int unit) {
    final e = _e(id);
    if (e.state == ExprState.unseen) e.state = ExprState.seen;
    e.lastSeenUnit = unit;
    _save();
  }

  void onComprehend(String id, bool ok) {
    final e = _e(id);
    if (ok) {
      e.comprehendOk = true;
      e.successCount++;
    }
    _save();
    notifyListeners();
  }

  void onProduce(String id, bool ok) {
    final e = _e(id);
    if (ok) {
      e.produceOk = true;
      e.successCount++;
      if (e.comprehendOk && e.state.index < ExprState.practiced.index) {
        e.state = ExprState.practiced;
      }
    }
    _save();
    notifyListeners();
  }

  void onTransfer(String id, bool ok) {
    final e = _e(id);
    if (ok) {
      e.transferOk = true;
      e.successCount++;
      e.state = ExprState.mastered; // transfer = "할 수 있어"
      if (e.srsBox < 2) e.srsBox++;
    }
    _save();
    notifyListeners();
  }

  void onPronounce(String id) {
    _e(id).pronounced = true;
    _save();
  }

  void onJamoSeen(String jamo) {
    jamoSeen.add(jamo);
    _save();
    notifyListeners();
  }

  // ── dashboard helpers ──
  int get masteredCount =>
      expr.values.where((e) => e.state == ExprState.mastered).length;
  int get practicedCount =>
      expr.values.where((e) => e.state == ExprState.practiced).length;
  int get seenCount => expr.length;
}
