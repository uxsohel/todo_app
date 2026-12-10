import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/task.dart';
import 'pill_chip.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback? onEdit;
  final ValueChanged<TaskStatus>? onStatusChanged;
  final VoidCallback? onDelete;

  Color get _priorityColor => switch (task.priority) {
    Priority.high => AppColors.primary,
    Priority.medium => AppColors.purple,
    Priority.low => AppColors.green,
  };

  Color get _statusColor => switch (task.status) {
    TaskStatus.todo => AppColors.textGrey,
    TaskStatus.inProgress => AppColors.primary,
    TaskStatus.completed => AppColors.statusCompleted,
    TaskStatus.paused => AppColors.statusPaused,
  };

  void _showOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: AppText.title),
              const SizedBox(height: 16),
              Text('Change status', style: AppText.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in TaskStatus.values)
                    PillChip(
                      label: status.label,
                      selected: task.status == status,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onStatusChanged?.call(status);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit task'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onEdit?.call();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete task'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onDelete?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = task.progress.clamp(0.0, 1.0).toDouble();
    final percentage = '${(progress * 100).round()}%';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.category, style: AppText.category),
                    Text(task.title, style: AppText.cardTitle),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Task options',
                onPressed: onEdit == null ? null : () => _showOptions(context),
                icon: const Icon(Icons.more_horiz),
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            Text(task.description, style: AppText.body14),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                task.status.label,
                style: AppText.smallBold.copyWith(color: _statusColor),
              ),
              Text(
                '${formatDate(task.startDate)} – ${formatDate(task.endDate)}',
                style: AppText.smallGrey,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _priorityColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text('${task.priority.label} priority', style: AppText.small),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: AppColors.track,
                  semanticsLabel: 'Task progress',
                  semanticsValue: percentage,
                ),
              ),
              const SizedBox(width: 10),
              Text(percentage, style: AppText.smallBold),
            ],
          ),
        ],
      ),
    );
  }
}
