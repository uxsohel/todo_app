import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../data/task_store.dart';
import '../models/task.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/pill_chip.dart';
import '../widgets/sample_tasks_button.dart';
import '../widgets/task_card.dart';
import 'create_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final TaskStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskStatus? _filter;
  String _query = '';
  bool _mutating = false;

  void _edit(Task task) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(store: widget.store, task: task),
      ),
    );
  }

  Future<void> _changeStatus(Task task, TaskStatus status) async {
    if (_mutating || task.status == status) return;
    await _mutate(
      () => widget.store.save(task.withStatus(status), isNew: false),
      'Could not update the task. Try again.',
    );
  }

  Future<void> _delete(Task task) async {
    if (_mutating) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _mutate(
      () => widget.store.delete(task.id),
      'Could not delete the task. Try again.',
    );
  }

  Future<void> _mutate(Future<void> Function() action, String error) async {
    setState(() => _mutating = true);
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Your Tasks'),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.inputBg,
                  hintText: 'Search tasks',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final status in [null, ...TaskStatus.values])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PillChip(
                          label: status?.label ?? 'All',
                          selected: _filter == status,
                          onTap: () => setState(() => _filter = status),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_mutating) const LinearProgressIndicator(),
              Expanded(
                child: ListenableBuilder(
                  listenable: widget.store,
                  builder: (context, _) => _buildTaskList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    final store = widget.store;
    if (store.loading && store.tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (store.loadFailed && store.tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load tasks.'),
            TextButton(onPressed: store.load, child: const Text('Try again')),
          ],
        ),
      );
    }

    final filteredTasks = store.tasks.where((task) {
      final matchesStatus = _filter == null || task.status == _filter;
      final matchesQuery =
          _query.isEmpty ||
          task.title.toLowerCase().contains(_query) ||
          task.category.toLowerCase().contains(_query) ||
          task.description.toLowerCase().contains(_query);
      return matchesStatus && matchesQuery;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async {
        await store.load();
        if (!mounted || !store.loadFailed || store.tasks.isEmpty) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not refresh tasks. Try again.')),
        );
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        itemCount: filteredTasks.isEmpty ? 1 : filteredTasks.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (filteredTasks.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Text(
                    store.tasks.isEmpty
                        ? 'No tasks yet. Tap + to create one.'
                        : 'No tasks match your search or filter.',
                    textAlign: TextAlign.center,
                    style: AppText.smallGrey,
                  ),
                  if (store.tasks.isEmpty &&
                      _filter == null &&
                      _query.isEmpty) ...[
                    const SizedBox(height: 12),
                    SampleTasksButton(store: store),
                  ],
                ],
              ),
            );
          }
          final task = filteredTasks[index];
          return TaskCard(
            key: ValueKey(task.id),
            task: task,
            onEdit: _mutating ? null : () => _edit(task),
            onStatusChanged: _mutating
                ? null
                : (status) => _changeStatus(task, status),
            onDelete: _mutating ? null : () => _delete(task),
          );
        },
      ),
    );
  }
}
