import '../models/task.dart';

abstract interface class TaskRepository {
  Future<List<Task>> getTasks();
  Future<void> insertTask(Task task);
  Future<void> insertTasks(List<Task> tasks);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
}
