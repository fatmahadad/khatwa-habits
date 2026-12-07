import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.onOpenAdd});

  final HabitStore store;
  final VoidCallback onOpenAdd;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final theme = Theme.of(context);
    final done = store.habits.where((h) => h.isDone(today)).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('خطوة', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      'كل يوم خطوة صغيرة',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              ProgressRing(value: store.todayProgress(today), size: 78, stroke: 9),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Icon(Icons.bolt, color: theme.colorScheme.onPrimaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      store.habits.isEmpty
                          ? 'ابدئي بإضافة أول عادة'
                          : 'أنهيتِ $done من ${store.habits.length} عادة النهاردة',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (store.habits.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: <Widget>[
                  Icon(Icons.checklist_rtl, size: 64, color: theme.colorScheme.outline),
                  const SizedBox(height: 12),
                  Text('مفيش عادات لسه', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'دوسي على الزرار تحت وابدئي',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            )
          else
            for (final habit in store.habits)
              HabitTile(
                habit: habit,
                today: today,
                onToggle: () => store.toggle(habit, today),
                onLongPress: () => _confirmDelete(context, habit),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف العادة'),
        content: Text('هتتشال "${habit.name}" وكل الأيام اللي اتعملت فيها.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) await store.removeHabit(habit.id);
  }
}
