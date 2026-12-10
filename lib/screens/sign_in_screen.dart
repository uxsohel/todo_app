import 'package:flutter/material.dart';

import '../core/app_text.dart';
import '../widgets/app_logo.dart';
import '../widgets/primary_button.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key, required this.onContinue});

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 108),
                  const SizedBox(height: 24),
                  Text('Todo App', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Create and track tasks stored on this device.',
                    textAlign: TextAlign.center,
                    style: AppText.body14,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Continue as demo user',
                    onPressed: onContinue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
