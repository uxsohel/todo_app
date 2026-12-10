import '../models/task.dart';

const sampleTaskPrefix = 'sample-';

List<Task> buildSampleTasks(DateTime now) {
  DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);

  const examples = [
    (
      title: 'Review onboarding copy',
      category: 'Product',
      description: 'Check the welcome screen and send notes before review.',
      start: -3, end: -1, priority: Priority.medium, status: TaskStatus.completed,
    ),
    (
      title: 'Test login on Android',
      category: 'QA',
      description: 'Check session restore and sign out on a fresh install.',
      start: -2, end: 0, priority: Priority.high, status: TaskStatus.completed,
    ),
    (
      title: 'Prepare release checklist',
      category: 'Engineering',
      description: 'Confirm build settings and review outstanding issues.',
      start: -1, end: 0, priority: Priority.high, status: TaskStatus.inProgress,
    ),
    (
      title: 'Record a short product demo',
      category: 'Portfolio',
      description: 'Show how to add a task, set a deadline and track progress.',
      start: 0, end: 1, priority: Priority.medium, status: TaskStatus.todo,
    ),
    (
      title: 'Draft empty-state illustrations',
      category: 'Design',
      description: 'Pick this back up after the copy review.',
      start: -1, end: 2, priority: Priority.low, status: TaskStatus.paused,
    ),
    (
      title: 'Review usability feedback',
      category: 'Research',
      description: 'Group notes from the first round of feedback by theme.',
      start: 1, end: 3, priority: Priority.medium, status: TaskStatus.todo,
    ),
    (
      title: 'Document SQLite migration',
      category: 'Engineering',
      description: 'Write down the upgrade steps and test a version 1 database.',
      start: 2, end: 5, priority: Priority.low, status: TaskStatus.todo,
    ),
  ];

  return [
    for (final (index, example) in examples.indexed)
      Task(
        id: '$sampleTaskPrefix$index',
        title: example.title,
        category: example.category,
        description: example.description,
        progress: example.status.progressFrom(0),
        startDate: day(example.start),
        endDate: day(example.end),
        priority: example.priority,
        status: example.status,
      ),
  ];
}
