import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.minLines = 1,
    this.maxLines = 1,
    this.optional = false,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final int minLines;
  final int maxLines;
  final bool optional;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final border = _border(AppColors.border);
    final error = _border(Theme.of(context).colorScheme.error);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (optional)
                  TextSpan(text: ' (optional)', style: AppText.smallGrey),
              ],
            ),
            style: AppText.label,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: optional ? '$label, optional' : label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            minLines: minLines,
            maxLines: maxLines,
            readOnly: readOnly,
            enableInteractiveSelection: !readOnly,
            textInputAction: maxLines == 1
                ? TextInputAction.next
                : TextInputAction.newline,
            onTap: onTap,
            style: AppText.input,
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppText.input.copyWith(color: AppColors.textGrey),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: _border(AppColors.primary),
              errorBorder: error,
              focusedErrorBorder: error,
              suffixIcon: suffixIcon,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 44,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
