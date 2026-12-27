import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum ChipColor { amber, teal, info, coral, green, red, grey }

class StatusChip extends StatelessWidget {
  final String text;
  final ChipColor color;

  const StatusChip({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    Color fg = AppColors.neutral;
    Color bg = AppColors.neutralSoft;
    if (color == ChipColor.amber) {
      fg = AppColors.warning;
      bg = AppColors.warningSoft;
    } else if (color == ChipColor.teal) {
      fg = AppColors.tealDark;
      bg = AppColors.tealSoft;
    } else if (color == ChipColor.info) {
      fg = AppColors.info;
      bg = AppColors.infoSoft;
    } else if (color == ChipColor.coral) {
      fg = AppColors.coral;
      bg = AppColors.coralSoft;
    } else if (color == ChipColor.green) {
      fg = AppColors.success;
      bg = AppColors.successSoft;
    } else if (color == ChipColor.red) {
      fg = AppColors.error;
      bg = AppColors.errorSoft;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3, backgroundColor: fg),
          const SizedBox(width: 6),
          Text(text, style: AppText.captionStrong.copyWith(color: fg)),
        ],
      ),
    );
  }
}
