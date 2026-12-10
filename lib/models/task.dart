enum Priority { high, medium, low }

enum TaskStatus { todo, inProgress, completed, paused }

extension PriorityLabel on Priority {
  String get label => switch (this) {
    Priority.high => 'High',
    Priority.medium => 'Medium',
    Priority.low => 'Low',
  };
}

extension TaskStatusDetails on TaskStatus {
  String get label => switch (this) {
    TaskStatus.todo => 'To Do',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed => 'Completed',
    TaskStatus.paused => 'Paused',
  };

  double progressFrom(double previous) => switch (this) {
    TaskStatus.todo => 0.0,
    TaskStatus.inProgress => previous > 0 && previous < 1 ? previous : 0.5,
    TaskStatus.completed => 1.0,
    TaskStatus.paused => previous,
  };
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.category,
    this.description = '',
    required this.progress,
    required this.startDate,
    required this.endDate,
    required this.priority,
    required this.status,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final double progress;
  final DateTime startDate;
  final DateTime endDate;
  final Priority priority;
  final TaskStatus status;

  Task withStatus(TaskStatus newStatus) => Task(
    id: id,
    title: title,
    category: category,
    description: description,
    progress: newStatus.progressFrom(progress),
    startDate: startDate,
    endDate: endDate,
    priority: priority,
    status: newStatus,
  );

  Map<String, Object> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'description': description,
    'progress': progress,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'priority': priority.name,
    'status': status.name,
  };

  factory Task.fromMap(Map<String, Object?> map) {
    final storedStatus = map['status'] as String;
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String? ?? '',
      progress: (map['progress'] as num).clamp(0.0, 1.0).toDouble(),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: DateTime.parse(map['endDate'] as String),
      priority: Priority.values.byName(map['priority'] as String),
      status: TaskStatus.values.byName(
        storedStatus == 'pused' ? 'paused' : storedStatus,
      ),
    );
  }
}

String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
