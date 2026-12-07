import 'package:flutter/material.dart';

import '../data/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: <Widget>[
          Text('الإعدادات', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              value: store.dark,
              onChanged: store.setDark,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('الوضع الليلي'),
              subtitle: const Text('بيتحفظ ويشتغل في كل مرة تفتحي فيها التطبيق'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('مسح كل العادات'),
              subtitle: Text('${store.habits.length} عادة محفوظة'),
              onTap: () => _confirmClear(context),
            ),
          ),
          const SizedBox(height: 24),
          Text('عن التطبيق', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'خطوة — متتبّع عادات يومي بواجهة عربية، مكتوب بـ Flutter و Dart من غير أي مكتبات رسم.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'نموذج تجريبي (concept demo) اتعمل كعيّنة في معرض الأعمال، مش مشروع لعميل.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح الكل'),
        content: const Text('هتتشال كل العادات وكل السجلات. مش هينفع نرجّعها.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('امسحي')),
        ],
      ),
    );
    if (ok == true) await store.clearAll();
  }
}
