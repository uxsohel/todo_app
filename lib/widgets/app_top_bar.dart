import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.backEnabled = true,
    this.actions,
  });

  final String title;
  final bool showBack;
  final bool backEnabled;
  final List<Widget>? actions;

  static const _dividerHeight = 1.0;

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + _dividerHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      centerTitle: false,
      titleSpacing: showBack ? 4 : 20,
      titleTextStyle: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w600),
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: backEnabled
                  ? () => Navigator.of(context).maybePop()
                  : null,
              icon: const BackButtonIcon(),
            )
          : null,
      actions: actions,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_dividerHeight),
        child: Container(
          height: _dividerHeight,
          color: Colors.black.withValues(alpha: 0.08),
        ),
      ),
    );
  }
}
