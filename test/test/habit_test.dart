import 'package:flutter_test/flutter_test.dart';
import 'package:khatwa_habits/models/habit.dart';

void main() {
  final today = DateTime(2026, 12, 7); // Monday

  group('streaks', () {
    test('counts consecutive days ending today', () {
      final habit = Habit(id: 'h', name: 'water', doneDates: <String>{
        Habit.dayKey(today),
        Habit.dayKey(today.subtract(const Duration(days: 1))),
        Habit.dayKey(today.subtract(const Duration(days: 2))),
        Habit.dayKey(today.subtract(const Duration(days: 5))),
      });
      expect(habit.currentStreak(today), 3);
    });

    test('a day not ticked yet keeps yesterday streak alive', () {
      final habit = Habit(id: 'h', name: 'water', doneDates: <String>{
        Habit.dayKey(today.subtract(const Duration(days: 1))),
        Habit.dayKey(today.subtract(const Duration(days: 2))),
      });
      expect(habit.currentStreak(today), 2);
    });

    test('a missed day breaks the streak', () {
      final habit = Habit(id: 'h', name: 'water', doneDates: <String>{
        Habit.dayKey(today.subtract(const Duration(days: 2))),
      });
      expect(habit.currentStreak(today), 0);
    });
  });

  test('week dots start on Monday and ignore other weeks', () {
    final habit = Habit(id: 'h', name: 'water', doneDates: <String>{
      Habit.dayKey(today), // Monday
      Habit.dayKey(today.add(const Duration(days: 2))), // Wednesday
      Habit.dayKey(today.subtract(const Duration(days: 6))), // last week
    });
    final dots = habit.weekDots(today);
    expect(today.weekday, DateTime.monday);
    expect(dots.length, 7);
    expect(dots[0], isTrue);
    expect(dots[1], isFalse);
    expect(dots[2], isTrue);
    expect(dots.last, isFalse);
    expect(habit.doneThisWeek(today), 2);
  });

  test('toggle adds and removes the same day', () {
    final habit = Habit(id: 'h', name: 'water');
    expect(habit.toggle(today), isTrue);
    expect(habit.isDone(today), isTrue);
    expect(habit.toggle(today), isFalse);
    expect(habit.isDone(today), isFalse);
  });

  test('json round trip keeps every field', () {
    final habits = <Habit>[
      Habit(id: 'a', name: 'قراءة', emoji: '📖', targetPerWeek: 5, doneDates: <String>{'2026-12-07'}),
      Habit(id: 'b', name: 'مية', emoji: '💧'),
    ];
    final back = Habit.decodeAll(Habit.encodeAll(habits));
    expect(back.length, 2);
    expect(back.first.name, 'قراءة');
    expect(back.first.emoji, '📖');
    expect(back.first.targetPerWeek, 5);
    expect(back.first.isDone(today), isTrue);
    expect(back.last.doneDates, isEmpty);
  });

  test('empty stored string decodes to no habits', () {
    expect(Habit.decodeAll(''), isEmpty);
  });
}
