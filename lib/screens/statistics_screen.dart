import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../data/task_store.dart';
import '../models/task.dart';
import '../widgets/app_top_bar.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Statistics'),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final total = store.tasks.length;
            final completed = store.countBy(TaskStatus.completed);
            final completion = total == 0 ? 0.0 : completed / total;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                if (store.loading && total == 0)
                  const Center(child: CircularProgressIndicator())
                else if (store.loadFailed && total == 0)
                  TextButton(
                    onPressed: store.load,
                    child: const Text('Could not load tasks. Try again'),
                  )
                else if (total == 0)
                  const Text('Create a task to see your statistics.')
                else ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Task completion', style: AppText.title),
                          const SizedBox(height: 8),
                          Text(
                            '${(completion * 100).round()}%',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text('$completed of $total tasks completed'),
                          const SizedBox(height: 12),
                          _TaskBar(value: completion, label: 'Completed tasks'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('By status', style: AppText.title),
                  const SizedBox(height: 8),
                  for (final status in TaskStatus.values)
                    _CountRow(
                      label: status.label,
                      count: store.countBy(status),
                      total: total,
                    ),
                  const SizedBox(height: 12),
                  Text('By priority', style: AppText.title),
                  const SizedBox(height: 8),
                  for (final priority in Priority.values)
                    _CountRow(
                      label: priority.label,
                      count: store.tasks
                          .where((task) => task.priority == priority)
                          .length,
                      total: total,
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text('$count', style: AppText.smallBold),
            ],
          ),
          const SizedBox(height: 4),
          ExcludeSemantics(
            child: _TaskBar(value: count / total, label: label),
          ),
        ],
      ),
    );
  }
}

class _TaskBar extends StatelessWidget {
  const _TaskBar({required this.value, required this.label});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: value,
      minHeight: 8,
      borderRadius: BorderRadius.circular(8),
      backgroundColor: AppColors.track,
      semanticsLabel: label,
    );
  }
}
