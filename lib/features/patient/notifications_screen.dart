import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

(IconData, Color, Color) notificationStyle(String type) {
  if (type.contains('confirmed') || type.contains('active')) {
    return (Icons.check_circle_outline, AppColors.success, AppColors.successSoft);
  }
  if (type.contains('cancelled')) return (Icons.close, AppColors.error, AppColors.errorSoft);
  if (type.contains('waiting')) return (Icons.info_outline, AppColors.warning, AppColors.warningSoft);
  if (type.contains('draft')) return (Icons.cloud_upload_outlined, AppColors.info, AppColors.infoSoft);
  return (Icons.chat_bubble_outline, AppColors.teal, AppColors.tealSoft);
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.notificationsTitle), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.patient, index: 3),
      body: AsyncView(
        value: list,
        builder: (items) {
          if (items.isEmpty) {
            return EmptyState(icon: Icons.notifications_none, title: t.emptyNotificationsTitle, message: t.notifPrivacy);
          }
          return ListView(
            children: [
              for (final n in items) ...[
                InkWell(
                  onTap: n.read ? null : () => ref.read(notificationRepoProvider).markRead(n.id),
                  child: Container(
                    color: n.read ? null : AppColors.surface,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(builder: (_) {
                          final s = notificationStyle(n.type);
                          return IconCircle(icon: s.$1, color: s.$2, background: s.$3, size: 40);
                        }),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.title, style: AppText.bodyStrong),
                              Text(n.body, style: AppText.caption),
                              Text(agoText(n.createdAt), style: AppText.caption.copyWith(color: AppColors.textTertiary)),
                            ],
                          ),
                        ),
                        if (!n.read) const CircleAvatar(radius: 4, backgroundColor: AppColors.coral),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
              ],
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t.notifPrivacy, style: AppText.caption.copyWith(color: AppColors.textTertiary), textAlign: TextAlign.center),
              ),
            ],
          );
        },
      ),
    );
  }
}
