import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onAddTap;

  Widget _item(int index, String label, IconData icon, IconData selectedIcon) {
    final selected = currentIndex == index;
    return IconButton(
      tooltip: label,
      color: Colors.black,
      isSelected: selected,
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon, color: AppColors.primary),
      onPressed: () => onTap(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 69,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _item(0, 'Tasks', Icons.home_outlined, Icons.home_rounded),
                _item(1, 'Calendar', Icons.calendar_today_outlined, Icons.calendar_today),
                IconButton.filled(
                  tooltip: 'Create task',
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(53),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onAddTap,
                  icon: const Icon(Icons.add, size: 28),
                ),
                _item(2, 'Statistics', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
                _item(3, 'Profile', Icons.person_outline, Icons.person),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
