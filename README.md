# Todo App

An offline Flutter portfolio app for creating and tracking tasks. It uses SQLite for task storage and a password-free demo session, so the main flows work without a backend.

## Run locally

Use Flutter 3.47 or newer with Dart 3.13.7 or newer within Dart 3. Start an Android emulator or connect a phone and select it as your Flutter device.

```bash
flutter pub get
flutter run
```

## Walk through the demo

1. Select **Continue as demo user**.
2. Tap **Add sample tasks** to explore a set of realistic tasks with dates around today, or tap **+** to create your own.
3. Search by title, category or description, or filter by status. Use a task's options to edit it, change its status or delete it.
4. Open **Calendar** to browse tasks by deadline, move between weeks or jump to a date. Tap a task in the agenda to edit it.
5. Open **Statistics** for the completion rate and breakdowns by status and priority.
6. Open **Profile** to see live task counts, edit the local demo profile or view tasks due today and overdue under **Notifications**. Sign out to close the demo session. Saved tasks stay on this device.

## Code structure

- `lib/screens/` contains the demo entry, task list, task editor, calendar, statistics and profile.
- `TaskStore` shares task state across screens and applies changes after the repository write succeeds.
- `DatabaseHelper` implements `TaskRepository` using SQLite. The version 2 migration adds descriptions and preserves existing tasks. The model accepts the older stored spelling of the paused status.
- `DemoSession` and `DemoProfile` store the session flag and profile locally in `SharedPreferences`. Each installation has one demo workspace.

## Checks

```bash
flutter analyze
flutter test
flutter build apk --debug
```

The widget tests use an in-memory repository to exercise the task flow, Calendar and Statistics, profile editing and session restart. The model tests cover older SQLite rows and progress changes.
