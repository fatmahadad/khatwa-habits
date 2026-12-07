import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

/// Everything the app remembers between launches: the habits and the theme.
///
/// Backed by [SharedPreferences] so it works on Android, iOS and the web.
class HabitStore extends ChangeNotifier {
  HabitStore(this._prefs) {
    _load();
  }

  static const String habitsKey = 'khatwa.habits.v1';
  static const String darkKey = 'khatwa.dark.v1';

  final SharedPreferences _prefs;
  final List<Habit> _habits = <Habit>[];
  bool _dark = false;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get dark => _dark;
  bool get isEmpty => _habits.isEmpty;

  /// 0.0 - 1.0, how much of today's plan is done.
  double todayProgress(DateTime today) {
    if (_habits.isEmpty) return 0;
    final done = _habits.where((h) => h.isDone(today)).length;
    return done / _habits.length;
  }

  int get longestStreak {
    if (_habits.isEmpty) return 0;
    return _habits
        .map((h) => h.currentStreak(DateTime.now()))
        .reduce((a, b) => a > b ? a : b);
  }

  void _load() {
    final raw = _prefs.getString(habitsKey);
    if (raw != null) {
      try {
        _habits
          ..clear()
          ..addAll(Habit.decodeAll(raw));
      } on FormatException {
        // A corrupted store should never block the app; start clean.
        _habits.clear();
      }
    }
    _dark = _prefs.getBool(darkKey) ?? false;
    if (_habits.isEmpty && _prefs.getBool('khatwa.seeded.v1') != true) {
      _seed();
    }
  }

  /// Two starter habits so a first launch is not an empty screen.
  void _seed() {
    _habits.addAll(<Habit>[
      Habit(id: 'seed-water', name: '٨ كبايات مية', emoji: '💧'),
      Habit(id: 'seed-read', name: 'قراءة ٢٠ صفحة', emoji: '📖', targetPerWeek: 5),
    ]);
    _prefs.setBool('khatwa.seeded.v1', true);
    _persist();
  }

  Future<void> _persist() async {
    await _prefs.setString(habitsKey, Habit.encodeAll(_habits));
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    notifyListeners();
    await _persist();
  }

  Future<void> removeHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
    await _persist();
  }

  Future<bool> toggle(Habit habit, DateTime day) async {
    final done = habit.toggle(day);
    notifyListeners();
    await _persist();
    return done;
  }

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _prefs.setBool(darkKey, value);
  }

  Future<void> clearAll() async {
    _habits.clear();
    notifyListeners();
    await _persist();
  }
}
