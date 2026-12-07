# خطوة · Khatwa

A daily habit tracker built with Flutter, Arabic-first and right-to-left throughout.

**This is a portfolio concept demo, not client work.** It was built as a sample of Flutter work: the code is real and the app runs, but there is no client and it is not on any store.

## What it does

- Today screen with a circular progress ring and one tap to tick a habit off
- Streak counter per habit (yesterday still counts, so an unticked morning does not wipe it)
- Weekly dots per habit, Monday to Sunday, and a weekly target (1 to 7 days)
- Progress tab: longest streak, total ticks, per-habit week bars, "target met" marker
- Add a habit from a bottom sheet: name, emoji, weekly target
- Long-press a habit to delete it, with a confirmation dialog
- Light and dark themes, both saved between launches
- Everything stored on the device with `shared_preferences`, no account, no network calls

## How it is built

- Flutter 3.50 / Dart 3.14, Material 3
- No chart, state-management or utility packages: state is a single `ChangeNotifier` store, the ring and the week bars are plain widgets, and the progress ring is a `CustomPainter`
- Arabic localization through `flutter_localizations`, so the app opens in RTL with Arabic Material strings

```
lib/
  main.dart                 app shell, theme, bottom navigation
  models/habit.dart         habit model, streaks, week maths, JSON
  data/habit_store.dart     ChangeNotifier store + shared_preferences
  screens/                  home, progress, settings, add-habit sheet
  widgets/                  habit tile, progress ring
test/
  habit_test.dart           streak and JSON unit tests
  widget_test.dart          widget tests for the main flows
```

## Run it

```bash
flutter pub get
flutter test        # 6 unit tests + 6 widget tests
flutter run         # Android, iOS, or flutter run -d chrome
```
