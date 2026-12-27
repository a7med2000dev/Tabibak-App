import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/drafts.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/common_widgets.dart';

Future<void> logout(WidgetRef ref) async {
  await DraftStore.clearAll();
  await ref.read(authRepoProvider).logout();
}

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.myAccount), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.patient, index: 4),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Row(
              children: [
                AvatarCircle(initials: session.profile?.initials ?? '?', size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(session.name, style: AppText.title),
                      Text(session.profile?.email ?? '', style: AppText.body, textDirection: TextDirection.ltr),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(icon: Icons.edit_outlined, text: t.editProfile, onTap: () => context.push(Routes.editProfile)),
                SettingsTile(icon: Icons.lock_outline, text: t.changePassword, onTap: () => context.push(Routes.changePassword)),
                SettingsTile(icon: Icons.auto_awesome, text: t.aiTitle, onTap: () => context.push(Routes.assistant)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(icon: Icons.info_outline, text: t.serviceLimits, onTap: () => context.push(Routes.limits)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: SettingsTile(icon: Icons.logout, text: t.logout, danger: true, onTap: () => logout(ref)),
          ),
        ],
      ),
    );
  }
}
