import 'package:flutter/foundation.dart';

import '../models/task.dart';
import 'sample_tasks.dart';
import 'task_repository.dart';

class TaskStore extends ChangeNotifier {
  TaskStore(this._repository);

  final TaskRepository _repository;
  List<Task> _tasks = const [];
  Future<void> _pending = Future<void>.value();
  bool _loading = false;
  bool _loadFailed = false;
  bool _disposed = false;

  List<Task> get tasks => _tasks;
  bool get loading => _loading;
  bool get loadFailed => _loadFailed;
  bool get hasSampleTasks => _tasks.any((task) => task.id.startsWith(sampleTaskPrefix));

  Future<void> addSampleTasks() => _enqueue(() async {
    if (hasSampleTasks) return;
    final samples = buildSampleTasks(DateTime.now());
    await _repository.insertTasks(samples);
    _setTasks([..._tasks, ...samples]);
    _notify();
  });

  int countBy(TaskStatus status) =>
      _tasks.where((task) => task.status == status).length;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _loadFailed = false;
    _notify();
    try {
      await _enqueue(() async {
        _setTasks(await _repository.getTasks());
      });
    } catch (_) {
      _loadFailed = true;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> save(Task task, {required bool isNew}) => _enqueue(() async {
    if (isNew) {
      await _repository.insertTask(task);
    } else {
      await _repository.updateTask(task);
    }
    _setTasks([..._tasks.where((item) => item.id != task.id), task]);
    _notify();
  });

  Future<void> delete(String id) => _enqueue(() async {
    await _repository.deleteTask(id);
    _setTasks(_tasks.where((task) => task.id != id));
    _notify();
  });

  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  void _setTasks(Iterable<Task> tasks) {
    final sorted = tasks.toList()..sort((first, second) {
      final byDate = first.endDate.compareTo(second.endDate);
      return byDate == 0 ? first.id.compareTo(second.id) : byDate;
    });
    _tasks = List.unmodifiable(sorted);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
