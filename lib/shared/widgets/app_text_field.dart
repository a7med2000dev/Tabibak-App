import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? initialValue;
  final String? errorText;
  final IconData? icon;
  final bool password;
  final bool ltr;
  final bool enabled;
  final int maxLines;
  final bool dropdown;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboard;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.initialValue,
    this.errorText,
    this.icon,
    this.password = false,
    this.ltr = false,
    this.enabled = true,
    this.maxLines = 1,
    this.dropdown = false,
    this.onTap,
    this.controller,
    this.validator,
    this.onChanged,
    this.keyboard,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) Text(label, style: AppText.label),
        if (label.isNotEmpty) const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          enabled: enabled,
          obscureText: password,
          maxLines: maxLines,
          readOnly: dropdown,
          onTap: onTap,
          validator: validator,
          onChanged: onChanged,
          textDirection: ltr ? TextDirection.ltr : null,
          style: AppText.body,
          keyboardType: keyboard ?? (ltr && !password ? TextInputType.emailAddress : null),
          decoration: InputDecoration(
            hintText: hint,
            hintTextDirection: ltr ? TextDirection.ltr : null,
            errorText: errorText,
            errorMaxLines: 2,
            fillColor: enabled ? AppColors.surface : AppColors.surfaceMuted,
            prefixIcon: icon == null ? null : Icon(icon, color: AppColors.textSecondary, size: 20),
            suffixIcon: dropdown ? const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary) : null,
          ),
        ),
      ],
    );
  }
}
