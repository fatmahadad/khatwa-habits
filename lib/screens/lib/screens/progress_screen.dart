import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final theme = Theme.of(context);
    final totalDone = store.habits.fold<int>(0, (sum, h) => sum + h.totalDone);
    final best = store.habits.isEmpty
        ? 0
        : store.habits.map((h) => h.currentStreak(today)).reduce((a, b) => a > b ? a : b);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: <Widget>[
          Text('التقدّم', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(child: _Stat(label: 'أطول سلسلة', value: '$best يوم')),
              const SizedBox(width: 10),
              Expanded(child: _Stat(label: 'إجمالي التكات', value: '$totalDone')),
              const SizedBox(width: 10),
              Expanded(child: _Stat(label: 'عدد العادات', value: '${store.habits.length}')),
            ],
          ),
          const SizedBox(height: 20),
          Text('الأسبوع ده', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final habit in store.habits) _WeekCard(habit: habit, today: today),
          if (store.habits.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  'ضيفي عادة عشان تشوفي تقدمك هنا',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: <Widget>[
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(label, style: theme.textTheme.labelSmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dots = habit.weekDots(today);
    final doneCount = dots.where((d) => d).length;
    final met = doneCount >= habit.targetPerWeek;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(habit.emoji),
                const SizedBox(width: 8),
                Expanded(child: Text(habit.name, style: theme.textTheme.titleSmall)),
                Text(
                  '$doneCount / ${habit.targetPerWeek}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: met ? theme.colorScheme.tertiary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                for (var i = 0; i < dots.length; i++)
                  Expanded(
                    child: Container(
                      height: 10,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: dots[i]
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
              ],
            ),
            if (met)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'هدف الأسبوع اتحقق ✓',
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.tertiary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
