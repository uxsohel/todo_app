import 'package:flutter/material.dart';

import '../data/task_store.dart';
import '../widgets/app_bottom_nav.dart';
import 'calendar_screen.dart';
import 'create_task_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store, required this.onSignOut});

  final TaskStore store;
  final VoidCallback? onSignOut;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Future<void> _addTask() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(store: widget.store),
      ),
    );
    if (saved == true && mounted) setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(store: widget.store),
          CalendarScreen(store: widget.store),
          StatisticsScreen(store: widget.store),
          ProfileScreen(store: widget.store, onSignOut: widget.onSignOut),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => AppBottomNav(
          currentIndex: _index,
          onTap: (index) => setState(() => _index = index),
          onAddTap: widget.store.loading || widget.store.loadFailed
              ? null
              : _addTask,
        ),
      ),
    );
  }
}
