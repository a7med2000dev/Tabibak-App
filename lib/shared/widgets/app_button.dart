import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum ButtonType { primary, coral, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final bool loading;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.teal;
    Color fg = Colors.white;
    Color? borderColor;

    if (type == ButtonType.coral) bg = AppColors.coral;
    if (type == ButtonType.secondary) {
      bg = Colors.white;
      fg = AppColors.teal;
      borderColor = AppColors.teal;
    }
    if (type == ButtonType.ghost) {
      bg = Colors.transparent;
      fg = AppColors.teal;
    }
    if (type == ButtonType.danger) {
      bg = Colors.white;
      fg = AppColors.error;
      borderColor = AppColors.error;
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: loading ? () {} : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textTertiary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor, width: 1.5),
          ),
        ),
        child: loading
            ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon, size: 20),
                  if (icon != null) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: AppText.button.copyWith(color: onPressed == null ? AppColors.textTertiary : fg),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
