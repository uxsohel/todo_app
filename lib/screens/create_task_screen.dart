import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../core/validators.dart';
import '../data/task_store.dart';
import '../models/task.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/pill_chip.dart';
import '../widgets/primary_button.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key, required this.store, this.task});

  final TaskStore store;
  final Task? task;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _description = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();

  late DateTime _start;
  late DateTime _end;
  Priority _priority = Priority.medium;
  TaskStatus _status = TaskStatus.todo;

  bool _saving = false;
  String? _saveError;

  bool get _editing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title.text = task?.title ?? '';
    _category.text = task?.category ?? '';
    _description.text = task?.description ?? '';
    _priority = task?.priority ?? Priority.medium;
    _status = task?.status ?? TaskStatus.todo;
    _start = DateUtils.dateOnly(task?.startDate ?? DateTime.now());
    _end = task == null
        ? DateUtils.addDaysToDate(_start, 7)
        : DateUtils.dateOnly(task.endDate);
    if (_end.isBefore(_start)) _end = _start;
    _updateDateFields();
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _description.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  void _updateDateFields() {
    _startCtrl.text = formatDate(_start);
    _endCtrl.text = formatDate(_end);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: isStart ? DateTime(1900) : _start,
      lastDate: DateTime(2100, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = picked;
      }
      _updateDateFields();
    });
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
      _saveError = null;
    });

    final previous = widget.task;
    final task = Task(
      id: previous?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      category: _category.text.trim(),
      description: _description.text.trim(),
      progress: previous != null && previous.status == _status
          ? previous.progress
          : _status.progressFrom(previous?.progress ?? 0.0),
      startDate: _start,
      endDate: _end,
      priority: _priority,
      status: _status,
    );

    try {
      await widget.store.save(task, isNew: !_editing);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = 'Could not save the task. Try again.';
      });
    }
  }

  Widget _buildSchedule() {
    const icon = Icon(
      Icons.calendar_today_outlined,
      size: 16,
      color: AppColors.textGrey,
    );
    final start = AppTextField(
      label: 'Start date',
      hint: 'Select date',
      controller: _startCtrl,
      readOnly: true,
      onTap: () => _pickDate(isStart: true),
      suffixIcon: icon,
    );
    final due = AppTextField(
      label: 'Due date',
      hint: 'Select date',
      controller: _endCtrl,
      validator: (_) => _end.isBefore(_start)
          ? 'Use a date on or after the start date'
          : null,
      readOnly: true,
      onTap: () => _pickDate(isStart: false),
      suffixIcon: icon,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final dateTextSize = MediaQuery.textScalerOf(context).scale(14);
        if (constraints.maxWidth < 320 || dateTextSize > 17) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [start, const SizedBox(height: 12), due],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: start),
            const SizedBox(width: 12),
            Expanded(child: due),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppTopBar(
        title: _editing ? 'Edit task' : 'Create task',
        showBack: true,
        backEnabled: !_saving,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Expanded(
                    child: IgnorePointer(
                      ignoring: _saving,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(top: 20, bottom: 16),
                        child: Form(
                          key: _formKey,
                          canPop: !_saving,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextField(
                                key: const ValueKey('task-title'),
                                label: 'Task title',
                                hint: 'e.g. Review onboarding copy',
                                controller: _title,
                                validator: (v) =>
                                    Validators.required(v, 'Title'),
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                key: const ValueKey('task-category'),
                                label: 'Category',
                                hint: 'e.g. Design',
                                controller: _category,
                                validator: (v) =>
                                    Validators.required(v, 'Category'),
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                key: const ValueKey('task-description'),
                                label: 'Description',
                                hint: 'Add a note',
                                controller: _description,
                                minLines: 2,
                                maxLines: 4,
                                optional: true,
                              ),
                              const SizedBox(height: 20),
                              Text('Schedule', style: AppText.title),
                              const SizedBox(height: 8),
                              _buildSchedule(),
                              const SizedBox(height: 20),
                              Text('Priority', style: AppText.label),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 11,
                                runSpacing: 10,
                                children: [
                                  for (final p in Priority.values)
                                    PillChip(
                                      label: p.label,
                                      selected: _priority == p,
                                      onTap: () =>
                                          setState(() => _priority = p),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text('Status', style: AppText.label),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 11,
                                runSpacing: 10,
                                children: [
                                  for (final s in TaskStatus.values)
                                    PillChip(
                                      label: s.label,
                                      selected: _status == s,
                                      onTap: () => setState(() => _status = s),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_saveError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _saveError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                  PrimaryButton(
                    label: _saving
                        ? 'Saving…'
                        : _editing
                        ? 'Save Changes'
                        : 'Create Task',
                    onPressed: _saving ? null : _submit,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
