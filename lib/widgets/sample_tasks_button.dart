import 'package:flutter/material.dart';

import '../data/task_store.dart';

class SampleTasksButton extends StatefulWidget {
  const SampleTasksButton({super.key, required this.store});

  final TaskStore store;

  @override
  State<SampleTasksButton> createState() => _SampleTasksButtonState();
}

class _SampleTasksButtonState extends State<SampleTasksButton> {
  bool _adding = false;
  bool _failed = false;

  Future<void> _add() async {
    setState(() {
      _adding = true;
      _failed = false;
    });
    try {
      await widget.store.addSampleTasks();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final disabled =
            _adding ||
            store.loading ||
            store.loadFailed ||
            store.hasSampleTasks;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              onPressed: disabled ? null : _add,
              child: Text(
                _adding
                    ? 'Adding sample tasks…'
                    : store.hasSampleTasks
                    ? 'Sample tasks added'
                    : 'Add sample tasks',
              ),
            ),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: const Text('Could not add sample tasks. Try again.'),
              ),
          ],
        );
      },
    );
  }
}
