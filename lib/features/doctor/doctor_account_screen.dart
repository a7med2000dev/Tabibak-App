import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../patient/patient_profile_screen.dart';

class DoctorAccountScreen extends ConsumerWidget {
  const DoctorAccountScreen({super.key});

  void editBio(BuildContext context, WidgetRef ref, String uid, String current) {
    final t = context.t;
    final controller = TextEditingController(text: current);
    showAppSheet(context, [
      Text(t.editBio, style: AppText.title),
      const SizedBox(height: 12),
      AppTextField(label: t.about, controller: controller, maxLines: 4),
      const SizedBox(height: 16),
      AppButton(
        text: t.saveChanges,
        onPressed: () async {
          Navigator.pop(context);
          try {
            await ref.read(clinicRepoProvider).updateDoctorBio(uid, controller.text.trim());
            if (context.mounted) showSuccess(context, t.changesSaved);
          } catch (e) {
            if (context.mounted) showError(context, errorMessage(context, e));
          }
        },
      ),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(sessionProvider);
    final doctor = ref.watch(doctorProvider(session.uid));

    return Scaffold(
      appBar: AppBar(title: Text(t.myAccount), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.doctor, index: 3),
      body: AsyncView(
        value: doctor,
        builder: (d) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                children: [
                  AvatarCircle(initials: d?.initials ?? '?', size: 72),
                  const SizedBox(height: 8),
                  Text(d?.name ?? session.name, style: AppText.title),
                  Text(session.profile?.email ?? '', style: AppText.body.copyWith(color: AppColors.textSecondary), textDirection: TextDirection.ltr),
                  const SizedBox(height: 6),
                  MetaText(icon: Icons.verified_user_outlined, text: t.verifiedAccount, color: AppColors.success),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (d != null)
              AppCard(
                child: Column(
                  children: [
                    InfoRow(label: t.specialty, value: d.specialty),
                    InfoRow(label: t.clinic, value: d.clinicName),
                    InfoRow(label: t.experience, value: '${d.experience}'),
                    InfoRow(label: t.licenseNumber, value: d.license),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(t.adminOnlyFields, style: AppText.caption.copyWith(color: AppColors.textTertiary)),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsTile(icon: Icons.edit_outlined, text: t.editBio, onTap: () => editBio(context, ref, session.uid, d?.bio ?? '')),
                  SettingsTile(icon: Icons.lock_outline, text: t.changePassword, onTap: () => context.push(Routes.changePassword)),
                  SettingsTile(icon: Icons.logout, text: t.logout, danger: true, onTap: () => logout(ref)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
