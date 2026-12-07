import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../models/habit.dart';

/// Bottom sheet used to create a habit. Returns nothing; it writes to the store.
class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<String> _emojis = <String>['⭐', '💧', '📖', '🏃', '🧘', '📵', '✍️', '💤'];

  final TextEditingController _name = TextEditingController();
  String _emoji = '⭐';
  int _target = 7;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتبي اسم العادة');
      return;
    }
    final habit = Habit(
      id: 'h-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      emoji: _emoji,
      targetPerWeek: _target,
    );
    await widget.store.addHabit(habit);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('عادة جديدة', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'اسم العادة',
              hintText: 'مثال: مشي نص ساعة',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('الشكل', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final e in _emojis)
                ChoiceChip(
                  label: Text(e, style: const TextStyle(fontSize: 18)),
                  selected: _emoji == e,
                  onSelected: (_) => setState(() => _emoji = e),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('كام يوم في الأسبوع؟ $_target', style: theme.textTheme.labelLarge),
          Slider(
            value: _target.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$_target',
            onChanged: (v) => setState(() => _target = v.round()),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _save, child: const Text('إضافة')),
          ),
        ],
      ),
    );
  }
}
