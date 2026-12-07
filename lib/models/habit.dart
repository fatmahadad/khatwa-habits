import 'dart:convert';

/// A single habit and the days it was completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    this.emoji = '⭐',
    this.targetPerWeek = 7,
    Set<String>? doneDates,
  }) : doneDates = doneDates ?? <String>{};

  final String id;
  String name;
  String emoji;

  /// How many days a week she wants to do it (1-7).
  int targetPerWeek;

  /// Completed days, stored as `yyyy-mm-dd` keys so a time of day never matters.
  final Set<String> doneDates;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  bool isDone(DateTime day) => doneDates.contains(dayKey(day));

  /// Returns true when the day ends up completed.
  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (doneDates.remove(key)) return false;
    doneDates.add(key);
    return true;
  }

  int get totalDone => doneDates.length;

  /// Days in a row ending today. Yesterday still counts, so a day that is not
  /// ticked yet does not wipe the streak.
  int currentStreak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Monday-based week containing [today].
  static DateTime startOfWeek(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  List<bool> weekDots(DateTime today) {
    final monday = startOfWeek(today);
    return List<bool>.generate(7, (i) => isDone(monday.add(Duration(days: i))));
  }

  int doneThisWeek(DateTime today) => weekDots(today).where((d) => d).length;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'emoji': emoji,
        'targetPerWeek': targetPerWeek,
        'doneDates': doneDates.toList()..sort(),
      };

  static Habit fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: (json['emoji'] as String?) ?? '⭐',
        targetPerWeek: (json['targetPerWeek'] as num?)?.toInt() ?? 7,
        doneDates: <String>{
          for (final d in (json['doneDates'] as List<dynamic>? ?? const <dynamic>[]))
            d as String,
        },
      );

  static String encodeAll(List<Habit> habits) =>
      jsonEncode(habits.map((h) => h.toJson()).toList());

  static List<Habit> decodeAll(String raw) {
    if (raw.trim().isEmpty) return <Habit>[];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Habit.fromJson(e as Map<String, dynamic>))
        .toList(growable: true);
  }
}
