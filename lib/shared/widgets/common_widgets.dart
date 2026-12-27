import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum NoticeType { emergency, info, draft, success, error, warning }

class NoticeBox extends StatelessWidget {
  final NoticeType type;
  final String message;
  final String? title;

  const NoticeBox({super.key, required this.type, required this.message, this.title});

  @override
  Widget build(BuildContext context) {
    Color fg = AppColors.info;
    Color bg = AppColors.infoSoft;
    IconData icon = Icons.info_outline;

    if (type == NoticeType.emergency || type == NoticeType.error) {
      fg = AppColors.error;
      bg = AppColors.errorSoft;
      icon = Icons.warning_amber_rounded;
    } else if (type == NoticeType.draft) {
      fg = AppColors.warning;
      bg = AppColors.warningSoft;
      icon = Icons.cloud_upload_outlined;
    } else if (type == NoticeType.warning) {
      fg = AppColors.warning;
      bg = AppColors.warningSoft;
      icon = Icons.warning_amber_rounded;
    } else if (type == NoticeType.success) {
      fg = AppColors.success;
      bg = AppColors.successSoft;
      icon = Icons.check_circle_outline;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: type == NoticeType.emergency ? Border.all(color: fg) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) Text(title!, style: AppText.bodyStrong.copyWith(color: fg)),
                Text(message, style: AppText.caption.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  final String text;

  const OfflineBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.textPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppText.captionStrong.copyWith(color: Colors.white))),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppText.section)),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: AppText.bodyStrong.copyWith(color: AppColors.teal)),
          ),
      ],
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: AppText.body.copyWith(color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: AppText.bodyStrong, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  final String initials;
  final double size;

  const AvatarCircle({super.key, required this.initials, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.tealSoft,
      child: Text(initials, style: AppText.bodyStrong.copyWith(color: AppColors.tealDark)),
    );
  }
}

class IconCircle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  const IconCircle({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.45),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          IconCircle(icon: icon, color: AppColors.teal, background: AppColors.tealSoft, size: 88),
          const SizedBox(height: 12),
          Text(title, style: AppText.section, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class MetaText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const MetaText({super.key, required this.icon, required this.text, this.color = AppColors.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: AppText.caption.copyWith(color: color))),
      ],
    );
  }
}

class FilterChipsRow extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int>? onSelected;

  const FilterChipsRow({super.key, required this.items, this.selected = 0, this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final on = index == selected;
          return ChoiceChip(
            label: Text(items[index]),
            selected: on,
            showCheckmark: false,
            onSelected: (_) => onSelected?.call(index),
            labelStyle: AppText.captionStrong.copyWith(color: on ? Colors.white : AppColors.textPrimary),
            selectedColor: AppColors.teal,
            backgroundColor: AppColors.surface,
            side: BorderSide(color: on ? AppColors.teal : AppColors.border),
            shape: const StadiumBorder(),
          );
        },
      ),
    );
  }
}

class SegmentTabs extends StatelessWidget {
  final List<String> items;
  final int selected;
  final ValueChanged<int> onChanged;

  const SegmentTabs({super.key, required this.items, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? AppColors.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    items[i],
                    style: i == selected
                        ? AppText.bodyStrong.copyWith(color: AppColors.teal)
                        : AppText.body.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SlotChip extends StatelessWidget {
  final String time;
  final bool selected;
  final bool available;
  final VoidCallback? onTap;

  const SlotChip({super.key, required this.time, this.selected = false, this.available = true, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: available ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.teal : (available ? AppColors.surface : AppColors.surfaceMuted),
          borderRadius: BorderRadius.circular(12),
          border: selected || !available ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          time,
          style: AppText.bodyStrong.copyWith(
            color: selected ? Colors.white : (available ? AppColors.textPrimary : AppColors.textTertiary),
            decoration: available ? null : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}

class SlotGrid extends StatelessWidget {
  final List<String> times;
  final List<bool> available;
  final int selected;
  final ValueChanged<int> onSelected;

  const SlotGrid({
    super.key,
    required this.times,
    required this.available,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        for (int i = 0; i < times.length; i++)
          SlotChip(
            time: times[i],
            available: available[i],
            selected: i == selected,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

class DayPicker extends StatelessWidget {
  final List<String> days;
  final List<String> dates;
  final int selected;
  final ValueChanged<int> onSelected;

  const DayPicker({
    super.key,
    required this.days,
    required this.dates,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < days.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                onTap: () => onSelected(i),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: i == selected ? AppColors.teal : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: i == selected ? null : Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(days[i], style: AppText.caption.copyWith(color: i == selected ? Colors.white70 : AppColors.textSecondary)),
                      Text(dates[i], style: AppText.section.copyWith(color: i == selected ? Colors.white : AppColors.textPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line(double width) => Container(
          width: width,
          height: 12,
          decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(6)),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const CircleAvatar(radius: 24, backgroundColor: AppColors.surfaceMuted),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [line(180), const SizedBox(height: 10), line(120)],
          ),
        ],
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool danger;
  final VoidCallback? onTap;

  const SettingsTile({super.key, required this.icon, required this.text, this.danger = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.teal;
    return ListTile(
      onTap: onTap,
      minTileHeight: 56,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: danger ? AppColors.errorSoft : AppColors.tealSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(text, style: AppText.body.copyWith(color: danger ? AppColors.error : AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_left, color: AppColors.textTertiary),
    );
  }
}

class BottomSheetBox extends StatelessWidget {
  final List<Widget> children;

  const BottomSheetBox({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

void showAppSheet(BuildContext context, List<Widget> children) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => BottomSheetBox(children: children),
  );
}

void showSuccess(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: AppColors.textPrimary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
