import 'package:flutter/material.dart';

import 'core/app_colors.dart';
import 'data/database_helper.dart';
import 'data/demo_session.dart';
import 'data/task_repository.dart';
import 'data/task_store.dart';
import 'screens/main_shell.dart';
import 'screens/sign_in_screen.dart';
import 'widgets/app_logo.dart';

void main() => runApp(const TodoApp());

class TodoApp extends StatefulWidget {
  const TodoApp({super.key, this.repository});

  final TaskRepository? repository;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final _session = DemoSession();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final TaskStore _tasks;
  late Future<bool> _restoring;
  bool? _activeSession;
  bool _savingSession = false;

  @override
  void initState() {
    super.initState();
    _tasks = TaskStore(widget.repository ?? DatabaseHelper.instance)..load();
    _restoring = _session.restore();
  }

  @override
  void dispose() {
    _tasks.dispose();
    super.dispose();
  }

  Future<void> _setSession(bool active) async {
    if (_savingSession) return;
    setState(() => _savingSession = true);
    try {
      await _session.setActive(active);
      if (mounted) setState(() => _activeSession = active);
    } catch (_) {
      if (!mounted) return;
      _messenger.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Could not update the session. Try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingSession = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      scaffoldMessengerKey: _messenger,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
            .copyWith(primary: AppColors.primary, surface: Colors.white),
      ),
      home: FutureBuilder<bool>(
        future: _restoring,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: AppLogo(size: 131)));
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not restore the demo session.'),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _restoring = _session.restore();
                        });
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (_activeSession ?? snapshot.data ?? false) {
            return MainShell(
              store: _tasks,
              onSignOut: _savingSession ? null : () => _setSession(false),
            );
          }
          return SignInScreen(
            onContinue: _savingSession ? null : () => _setSession(true),
          );
        },
      ),
    );
  }
}
