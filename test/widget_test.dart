import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatwa_habits/data/habit_store.dart';
import 'package:khatwa_habits/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<HabitStore> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();
  final store = HabitStore(prefs);
  await tester.pumpWidget(KhatwaApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('first launch seeds two habits and shows the Arabic shell', (tester) async {
    await pumpApp(tester);
    expect(find.text('خطوة'), findsOneWidget);
    expect(find.text('٨ كبايات مية'), findsOneWidget);
    expect(find.text('قراءة ٢٠ صفحة'), findsOneWidget);
    expect(find.text('أنهيتِ 0 من 2 عادة النهاردة'), findsOneWidget);
  });

  testWidgets('ticking a habit updates the progress card and the store', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.radio_button_unchecked).first);
    await tester.pumpAndSettle();
    expect(find.text('أنهيتِ 1 من 2 عادة النهاردة'), findsOneWidget);
    expect(store.habits.first.isDone(DateTime.now()), isTrue);
  });

  testWidgets('adding a habit from the sheet puts it in the list', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'مشي نص ساعة');
    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pumpAndSettle();
    expect(find.text('مشي نص ساعة'), findsOneWidget);
    expect(store.habits.length, 3);
  });

  testWidgets('empty name is refused with an inline error', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pumpAndSettle();
    expect(find.text('اكتبي اسم العادة'), findsOneWidget);
  });

  testWidgets('progress tab shows the weekly cards', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('التقدّم'));
    await tester.pumpAndSettle();
    expect(find.text('الأسبوع ده'), findsOneWidget);
    expect(find.text('0 / 7'), findsWidgets);
  });

  testWidgets('dark mode switch flips the theme', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(store.dark, isTrue);
  });
}
