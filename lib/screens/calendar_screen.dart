import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../data/task_store.dart';
import '../models/task.dart';
import '../widgets/app_top_bar.dart';
import 'create_task_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.store});

  final TaskStore store;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static final _firstDate = DateTime(1900);
  static final _lastDate = DateTime(2200, 12, 31);

  DateTime _selected = DateUtils.dateOnly(DateTime.now());

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selected,
      firstDate: _firstDate,
      lastDate: _lastDate,
    );
    if (picked != null && mounted) setState(() => _selected = picked);
  }

  void _moveWeek(int direction) {
    setState(
      () => _selected = DateUtils.addDaysToDate(_selected, 7 * direction),
    );
  }

  void _editTask(Task task) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(store: widget.store, task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final previousWeek = DateUtils.addDaysToDate(_selected, -7);
    final nextWeek = DateUtils.addDaysToDate(_selected, 7);
    final offset =
        (_selected.weekday % 7 - localizations.firstDayOfWeekIndex) % 7;
    final weekStart = DateUtils.addDaysToDate(_selected, -offset);
    final days = List.generate(7, (i) => DateUtils.addDaysToDate(weekStart, i));
    final now = DateUtils.dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppTopBar(
        title: 'Calendar',
        actions: [
          IconButton(
            tooltip: 'Jump to date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final store = widget.store;
            final tasksByDay = <DateTime, List<Task>>{};
            for (final task in store.tasks) {
              final date = DateUtils.dateOnly(task.endDate);
              (tasksByDay[date] ??= []).add(task);
            }
            final selectedTasks = tasksByDay[_selected] ?? const <Task>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous week',
                      onPressed: previousWeek.isBefore(_firstDate)
                          ? null
                          : () => _moveWeek(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        '${formatDate(weekStart)} – ${formatDate(days.last)}',
                        textAlign: TextAlign.center,
                        style: AppText.label,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next week',
                      onPressed: nextWeek.isAfter(_lastDate)
                          ? null
                          : () => _moveWeek(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final day in days)
                      Expanded(
                        child: Tooltip(
                          message: localizations.formatFullDate(day),
                          child: Semantics(
                            selected: day == _selected,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 64),
                                backgroundColor: day == _selected
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : null,
                              ),
                              onPressed:
                                  day.isBefore(_firstDate) ||
                                      day.isAfter(_lastDate)
                                  ? null
                                  : () => setState(() => _selected = day),
                              child: Column(
                                children: [
                                  Text(
                                    localizations.narrowWeekdays[day.weekday %
                                        7],
                                  ),
                                  Text('${day.day}', style: AppText.smallBold),
                                  Text(
                                    '${tasksByDay[day]?.length ?? 0} due',
                                    style: AppText.smallGrey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Due ${formatDate(_selected)}',
                        style: AppText.title,
                      ),
                    ),
                    if (_selected != now)
                      TextButton(
                        onPressed: () => setState(() => _selected = now),
                        child: const Text('Today'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (store.loading && store.tasks.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (store.loadFailed && store.tasks.isEmpty)
                  TextButton(
                    onPressed: store.load,
                    child: const Text('Could not load tasks. Try again'),
                  )
                else if (selectedTasks.isEmpty)
                  const Text('No tasks due on this date.')
                else
                  for (final task in selectedTasks)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        task.status == TaskStatus.completed
                            ? Icons.check_circle_outline
                            : Icons.flag_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text(task.title),
                      subtitle: Text('${task.category} · ${task.status.label}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editTask(task),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
