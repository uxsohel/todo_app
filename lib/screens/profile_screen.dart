import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../core/validators.dart';
import '../data/demo_profile.dart';
import '../data/task_store.dart';
import '../models/task.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/sample_tasks_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.onSignOut,
  });

  final TaskStore store;
  final VoidCallback? onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<DemoProfile> _profile = DemoProfile.load();

  Future<void> _editProfile(DemoProfile profile) async {
    final updated = await showDialog<DemoProfile>(
      context: context,
      builder: (context) => _EditProfileDialog(profile: profile),
    );
    if (updated != null && mounted) {
      setState(() {
        _profile = Future.value(updated);
      });
    }
  }

  void _showNotifications() {
    _showDetails(
      'Notifications',
      ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final store = widget.store;
          if (store.loading && store.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (store.loadFailed && store.tasks.isEmpty) {
            return TextButton(
              onPressed: store.load,
              child: const Text('Could not load tasks. Try again'),
            );
          }
          final today = DateUtils.dateOnly(DateTime.now());
          final due = store.tasks.where(
            (task) =>
                task.status != TaskStatus.completed &&
                !DateUtils.dateOnly(task.endDate).isAfter(today),
          );
          if (due.isEmpty) {
            return const Text('No open tasks due today or overdue.');
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final task in due)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(task.title),
                  subtitle: Text(
                    DateUtils.isSameDay(task.endDate, today)
                        ? 'Due today'
                        : 'Overdue · ${formatDate(task.endDate)}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showSettings() {
    _showDetails(
      'Settings',
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your tasks and demo profile are stored on this device.'),
          const SizedBox(height: 12),
          SampleTasksButton(store: widget.store),
        ],
      ),
    );
  }

  void _showDetails(String title, Widget child) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: SizedBox(width: 320, child: child),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Profile'),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: AppColors.track,
                  child: Icon(Icons.person, size: 48, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              FutureBuilder<DemoProfile>(
                future: _profile,
                builder: (context, snapshot) {
                  final profile = snapshot.data ?? DemoProfile.defaultProfile;
                  return Column(
                    children: [
                      Text(profile.name, style: AppText.title),
                      Text(profile.email, style: AppText.smallGrey),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              ListenableBuilder(
                listenable: widget.store,
                builder: (context, _) {
                  final store = widget.store;
                  if (store.loading && store.tasks.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (store.loadFailed && store.tasks.isEmpty) {
                    return TextButton(
                      onPressed: store.load,
                      child: const Text('Could not load tasks. Try again'),
                    );
                  }
                  const statuses = [
                    TaskStatus.inProgress,
                    TaskStatus.todo,
                    TaskStatus.completed,
                  ];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, status) in statuses.indexed) ...[
                        if (index > 0) const SizedBox(width: 12),
                        Expanded(
                          child: _StatBox(
                            key: ValueKey('profile-status-${status.name}'),
                            value: store.countBy(status),
                            label: status.label,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              FutureBuilder<DemoProfile>(
                future: _profile,
                builder: (context, snapshot) => _MenuTile(
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: snapshot.connectionState == ConnectionState.done
                      ? () => _editProfile(
                          snapshot.data ?? DemoProfile.defaultProfile,
                        )
                      : null,
                ),
              ),
              _MenuTile(
                icon: Icons.notifications_none,
                title: 'Notifications',
                onTap: _showNotifications,
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: _showSettings,
              ),
              _MenuTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () => _showDetails(
                  'Help & Support',
                  const Text(
                    'Tap + to create a task. Open its options to edit its details, '
                    'change its status or delete it. Calendar groups tasks by their '
                    'due date, and Statistics shows progress across your task list.',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: widget.onSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text('Sign Out'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({super.key, required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: AppText.title.copyWith(color: AppColors.primary),
          ),
          Text(label, textAlign: TextAlign.center, style: AppText.smallGrey),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
      title: Text(title, style: AppText.label),
      trailing: const Icon(Icons.chevron_right, color: Colors.black54),
      enabled: onTap != null,
      onTap: onTap,
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.profile});

  final DemoProfile profile;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final profile = DemoProfile(
      name: _name.text.trim(),
      email: _email.text.trim(),
    );
    try {
      await profile.save();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
    }
    if (mounted) Navigator.pop(context, profile);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      scrollable: true,
      content: Form(
        key: _form,
        canPop: !_saving,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Display name'),
              validator: (value) => Validators.required(value, 'Display name'),
            ),
            TextFormField(
              controller: _email,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value?.trim() ?? '';
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                    ? null
                    : 'Enter a valid email';
              },
            ),
            if (_failed) const Text('Could not save your profile. Try again.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    );
  }
}
