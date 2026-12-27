import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';
import '../patient/patient_profile_screen.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final clinicId = ref.watch(adminClinicIdProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Text(t.adminTitle, style: AppText.title),
        actions: [IconButton(tooltip: t.logout, onPressed: () => logout(ref), icon: const Icon(Icons.logout))],
      ),
      bottomNavigationBar: const AppBottomNav(role: NavRole.admin, index: 0),
      body: AsyncView(
        value: clinicId,
        builder: (id) {
          if (id == null) return EmptyState(icon: Icons.local_hospital_outlined, title: t.noClinicLinked, message: '');
          final clinic = ref.watch(clinicProvider(id)).value;
          final appointments = ref.watch(clinicAppointmentsProvider(id)).value ?? [];
          final doctors = ref.watch(allDoctorsProvider).value?.where((d) => d.clinicId == id).toList() ?? [];
          final now = DateTime.now();
          final today = appointments.where((a) => sameDay(a.start, now) && a.status != AppointmentStatus.cancelled).toList();
          final pending = appointments.where((a) => a.status == AppointmentStatus.pending).length;
          final active = doctors.where((d) => d.accountStatus == AccountStatus.active).length;
          final toVerify = doctors.where((d) => d.accountStatus == AccountStatus.pendingVerification).length;
          final stale = clinic != null && now.difference(clinic.infoUpdatedAt).inDays >= 3;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (clinic != null) Text(clinic.name, style: AppText.section),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: StatCard(icon: Icons.calendar_today_outlined, value: '${today.length}', label: t.statTodayBookings, color: AppColors.teal, background: AppColors.tealSoft)),
                  const SizedBox(width: 12),
                  Expanded(child: StatCard(icon: Icons.access_time, value: '$pending', label: t.statusPending, color: AppColors.warning, background: AppColors.warningSoft)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: StatCard(icon: Icons.medical_services_outlined, value: '$active', label: t.statActiveDoctors, color: AppColors.info, background: AppColors.infoSoft)),
                  const SizedBox(width: 12),
                  Expanded(child: StatCard(icon: Icons.verified_user_outlined, value: '$toVerify', label: t.statusPendingVerification, color: AppColors.coral, background: AppColors.coralSoft)),
                ],
              ),
              const SizedBox(height: 8),
              SectionHeader(title: t.needsAction),
              const SizedBox(height: 4),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (toVerify > 0)
                      SettingsTile(icon: Icons.verified_user_outlined, text: t.taskVerifyDoctors(toVerify), onTap: () => context.go(Routes.adminDoctors)),
                    if (pending > 0)
                      SettingsTile(icon: Icons.calendar_today_outlined, text: t.taskConfirmBookings(pending), onTap: () => context.go(Routes.adminBookings)),
                    if (stale) SettingsTile(icon: Icons.local_hospital_outlined, text: t.taskUpdateClinic, onTap: () => context.go(Routes.adminClinic)),
                    SettingsTile(icon: Icons.schedule, text: t.manageSchedules, onTap: () => context.push(Routes.adminSchedule)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SectionHeader(title: t.todayBookings, action: t.viewAll, onAction: () => context.go(Routes.adminBookings)),
              if (today.isEmpty) Text(t.noAppointmentsToday, style: AppText.caption),
              for (final a in today)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: AppointmentCard(item: a, forDoctor: true)),
            ],
          );
        },
      ),
    );
  }
}
