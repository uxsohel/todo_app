import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/task.dart';

void main() {
  test('reads a version 1 paused task without a description', () {
    final task = Task.fromMap({
      'id': '1',
      'title': 'Review offline storage',
      'category': 'Engineering',
      'progress': 0.5,
      'startDate': '2026-11-20T00:00:00.000',
      'endDate': '2026-11-22T00:00:00.000',
      'priority': 'medium',
      'status': 'pused',
    });

    expect(task.status, TaskStatus.paused);
    expect(task.description, isEmpty);
    expect(task.toMap()['status'], 'paused');
  });

  test('status changes preserve the task details and normalize progress', () {
    final task = Task(
      id: '1',
      title: 'Record demo',
      category: 'Portfolio',
      description: 'Show create, edit and delete',
      progress: 0.0,
      startDate: DateTime(2026, 11, 20),
      endDate: DateTime(2026, 11, 22),
      priority: Priority.high,
      status: TaskStatus.todo,
    );

    final completed = task.withStatus(TaskStatus.completed);
    final reopened = completed.withStatus(TaskStatus.inProgress);

    expect(completed.progress, 1.0);
    expect(reopened.progress, 0.5);
    expect(reopened.withStatus(TaskStatus.paused).progress, 0.5);
    expect(reopened.withStatus(TaskStatus.todo).progress, 0.0);
    expect(Task.fromMap(reopened.toMap()).description, task.description);
    expect(reopened.endDate, task.endDate);
  });
}
