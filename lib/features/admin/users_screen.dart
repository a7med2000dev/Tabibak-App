import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  int filter = 0;
  String search = '';

  void manage(AppUserDoc u) {
    final t = context.t;
    final suspend = u.accountStatus == AccountStatus.active;
    showAppSheet(context, [
      Text(u.displayName, style: AppText.title),
      Text(u.email, style: AppText.caption, textDirection: TextDirection.ltr),
      const SizedBox(height: 16),
      AppButton(
        text: suspend ? t.suspend : t.reactivate,
        type: suspend ? ButtonType.danger : ButtonType.primary,
        onPressed: () async {
          Navigator.pop(context);
          try {
            await ref.read(clinicRepoProvider).setUserStatus(u.uid, suspend ? 'suspended' : 'active');
            if (mounted) showSuccess(context, t.changesSaved);
          } catch (e) {
            if (mounted) showError(context, errorMessage(context, e));
          }
        },
      ),
      AppButton(text: t.cancel, type: ButtonType.ghost, onPressed: () => Navigator.pop(context)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final users = ref.watch(usersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.navUsers), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.admin, index: 4),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => search = v.trim()),
            decoration: InputDecoration(hintText: t.searchUser, prefixIcon: const Icon(Icons.search)),
          ),
          const SizedBox(height: 12),
          FilterChipsRow(
            items: [t.all, t.patients, t.doctors, t.statusSuspended],
            selected: filter,
            onSelected: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 12),
          AsyncView(
            value: users,
            builder: (all) {
              var list = all.where((u) => u.role != 'admin').toList();
              if (filter == 1) list = list.where((u) => u.role == 'patient').toList();
              if (filter == 2) list = list.where((u) => u.role == 'doctor').toList();
              if (filter == 3) list = list.where((u) => u.accountStatus == AccountStatus.suspended).toList();
              if (search.isNotEmpty) list = list.where((u) => u.displayName.contains(search) || u.email.contains(search)).toList();
              if (list.isEmpty) return EmptyState(icon: Icons.search, title: t.noResults, message: '');
              return AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final u in list) ...[
                      ListTile(
                        minTileHeight: 72,
                        onTap: () => manage(u),
                        leading: AvatarCircle(initials: u.initials, size: 40),
                        title: Text(u.displayName, style: AppText.bodyStrong),
                        subtitle: Text(
                          '${u.email}\n${u.role == 'doctor' ? t.roleDoctor : t.rolePatient}',
                          style: AppText.caption,
                        ),
                        trailing: accountChip(context, u.accountStatus),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          NoticeBox(type: NoticeType.info, message: t.rolesNote),
        ],
      ),
    );
  }
}
