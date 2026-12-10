import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/data/task_repository.dart';
import 'package:todo_app/main.dart';
import 'package:todo_app/models/task.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('demo session restores and sign out keeps local tasks', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'savedEmail': 'legacy@example.test',
      'savedPassword': 'legacy-placeholder',
      'isLoggedIn': true,
    });
    final repository = _MemoryTasks();
    await _startApp(tester, repository);
    expect(find.text('Continue as demo user'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('savedEmail'), isFalse);
    expect(preferences.containsKey('savedPassword'), isFalse);
    expect(preferences.containsKey('isLoggedIn'), isFalse);

    await _openDemo(tester);
    await _createTask(tester);
    expect(find.text('Review portfolio'), findsOneWidget);

    await _restart(tester, repository);
    expect(find.text('Review portfolio'), findsOneWidget);

    await _tap(tester, find.byTooltip('Profile'));
    await _tap(tester, find.text('Sign Out'));
    await _restart(tester, repository);
    expect(find.text('Continue as demo user'), findsOneWidget);

    await _openDemo(tester);
    expect(find.text('Review portfolio'), findsOneWidget);
  });

  testWidgets('task changes appear in Home and Profile', (tester) async {
    final repository = _MemoryTasks();
    await _startApp(tester, repository);
    await _openDemo(tester);
    await _createTask(tester);

    expect(find.text('Practice the walkthrough'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'walkthrough');
    await tester.pump();
    expect(find.text('Review portfolio'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pump();
    expect(find.text('No tasks match your search or filter.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await _tap(tester, find.byTooltip('Task options'));
    await _tap(tester, find.text('Edit task'));
    expect(find.text('Practice the walkthrough'), findsOneWidget);
    await _enterField(tester, 'task-title', 'Prepare portfolio');
    await _tap(tester, find.text('Save Changes'));
    expect(find.text('Prepare portfolio'), findsOneWidget);

    await _tap(tester, find.byTooltip('Task options'));
    await _tap(
      tester,
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Completed'),
      ),
    );
    expect(find.text('100%'), findsOneWidget);

    await _tap(tester, find.byTooltip('Profile'));
    expect(_profileCount(TaskStatus.completed, '1'), findsOneWidget);
    expect(_profileCount(TaskStatus.todo, '0'), findsOneWidget);

    await _tap(tester, find.byTooltip('Tasks'));
    await _tap(tester, find.byTooltip('Task options'));
    await _tap(tester, find.text('Delete task'));
    await _tap(tester, find.text('Cancel'));
    expect(find.text('Prepare portfolio'), findsOneWidget);

    await _tap(tester, find.byTooltip('Task options'));
    await _tap(tester, find.text('Delete task'));
    await _tap(tester, find.text('Delete'));
    expect(find.text('No tasks yet. Tap + to create one.'), findsOneWidget);
    await _tap(tester, find.byTooltip('Profile'));
    expect(_profileCount(TaskStatus.completed, '0'), findsOneWidget);
  });

  testWidgets('sample tasks populate Calendar, Statistics and Profile', (
    tester,
  ) async {
    final repository = _MemoryTasks();
    await _startApp(tester, repository);
    await _openDemo(tester);
    await _tap(tester, find.text('Add sample tasks'));
    expect(repository.tasks, hasLength(7));

    await _tap(tester, find.byTooltip('Calendar'));
    expect(find.text('Prepare release checklist'), findsOneWidget);
    expect(find.text('Test login on Android'), findsOneWidget);
    await _tap(tester, find.byTooltip('Next week'));
    expect(find.text('No tasks due on this date.'), findsOneWidget);
    await _tap(tester, find.text('Today'));
    expect(find.text('Prepare release checklist'), findsOneWidget);

    await _tap(tester, find.byTooltip('Statistics'));
    expect(find.text('2 of 7 tasks completed'), findsOneWidget);
    expect(find.text('29%'), findsOneWidget);

    await _tap(tester, find.byTooltip('Profile'));
    expect(_profileCount(TaskStatus.completed, '2'), findsOneWidget);
    await _tap(tester, find.text('Notifications'));
    expect(find.text('Prepare release checklist'), findsOneWidget);
    expect(find.text('Test login on Android'), findsNothing);
    await _tap(tester, find.text('Close'));

    await _tap(tester, find.text('Settings'));
    final sampleButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Sample tasks added'),
    );
    expect(sampleButton.onPressed, isNull);
  });

  testWidgets('edit profile keeps the updated name and email after restart', (
    tester,
  ) async {
    final repository = _MemoryTasks();
    await _startApp(tester, repository);
    await _openDemo(tester);
    await _tap(tester, find.byTooltip('Profile'));

    await _tap(tester, find.text('Edit Profile'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Demo Reviewer');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'reviewer@example.test',
    );
    await _tap(tester, find.text('Save'));
    expect(find.text('Demo Reviewer'), findsOneWidget);

    await _restart(tester, repository);
    await _tap(tester, find.byTooltip('Profile'));
    expect(find.text('Demo Reviewer'), findsOneWidget);
    expect(find.text('reviewer@example.test'), findsOneWidget);
  });

  testWidgets('failed save preserves form contents and can be retried', (
    tester,
  ) async {
    final repository = _MemoryTasks()..failNextInsert = true;
    await _startApp(tester, repository);
    await _openDemo(tester);
    await _createTask(tester);

    expect(find.text('Could not save the task. Try again.'), findsOneWidget);
    expect(find.text('Practice the walkthrough'), findsOneWidget);
    expect(repository.tasks, isEmpty);

    await _tap(tester, find.widgetWithText(ElevatedButton, 'Create Task'));
    expect(find.text('Review portfolio'), findsOneWidget);
    expect(repository.tasks, hasLength(1));
  });
}

Future<void> _startApp(WidgetTester tester, _MemoryTasks repository) async {
  await tester.pumpWidget(TodoApp(repository: repository));
  await tester.pumpAndSettle();
}

Future<void> _restart(WidgetTester tester, _MemoryTasks repository) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await _startApp(tester, repository);
}

Future<void> _openDemo(WidgetTester tester) =>
    _tap(tester, find.text('Continue as demo user'));

Future<void> _createTask(WidgetTester tester) async {
  await _tap(tester, find.byTooltip('Create task'));
  await _enterField(tester, 'task-title', 'Review portfolio');
  await _enterField(tester, 'task-category', 'Career');
  await _enterField(tester, 'task-description', 'Practice the walkthrough');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await _tap(tester, find.widgetWithText(ElevatedButton, 'Create Task'));
}

Future<void> _enterField(WidgetTester tester, String key, String value) async {
  final field = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder _profileCount(TaskStatus status, String count) => find.descendant(
  of: find.byKey(ValueKey('profile-status-${status.name}')),
  matching: find.text(count),
);

class _MemoryTasks implements TaskRepository {
  final tasks = <String, Task>{};
  bool failNextInsert = false;

  @override
  Future<List<Task>> getTasks() async => tasks.values.toList();

  @override
  Future<void> insertTask(Task task) async {
    if (failNextInsert) {
      failNextInsert = false;
      throw StateError('Simulated write failure');
    }
    tasks[task.id] = task;
  }

  @override
  Future<void> insertTasks(List<Task> samples) async {
    tasks.addEntries(samples.map((task) => MapEntry(task.id, task)));
  }

  @override
  Future<void> updateTask(Task task) async {
    if (!tasks.containsKey(task.id)) throw StateError('Missing task');
    tasks[task.id] = task;
  }

  @override
  Future<void> deleteTask(String id) async {
    tasks.remove(id);
  }
}
