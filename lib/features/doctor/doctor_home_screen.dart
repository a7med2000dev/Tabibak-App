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
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

class DoctorHomeScreen extends ConsumerWidget {
  const DoctorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(sessionProvider);
    final consultations = ref.watch(doctorConsultationsProvider).value ?? [];
    final appointments = ref.watch(doctorAppointmentsProvider);
    final now = DateTime.now();

    final newCount = consultations.where((c) => c.status == ConsultationStatus.submitted).length;
    final waiting = consultations.where((c) => c.status == ConsultationStatus.waitingForPatient).length;
    final answeredWeek = consultations
        .where((c) => c.status == ConsultationStatus.answered && c.createdAt.isAfter(now.subtract(const Duration(days: 7))))
        .length;
    final todayList = (appointments.value ?? [])
        .where((a) => sameDay(a.start, now) && a.status != AppointmentStatus.cancelled)
        .toList();
    final toReview = consultations
        .where((c) => c.status == ConsultationStatus.submitted || c.status == ConsultationStatus.underReview)
        .take(3)
        .toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.goodMorning(session.name), style: AppText.title),
            Text(t.doctorHomeSubtitle, style: AppText.caption),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(role: NavRole.doctor, index: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: StatCard(icon: Icons.chat_bubble_outline, value: '$newCount', label: t.statNewConsultations, color: AppColors.teal, background: AppColors.tealSoft)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(icon: Icons.access_time, value: '$waiting', label: t.statusWaitingForPatient, color: AppColors.coral, background: AppColors.coralSoft)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatCard(icon: Icons.calendar_today_outlined, value: '${todayList.length}', label: t.statTodayAppointments, color: AppColors.info, background: AppColors.infoSoft)),
              const SizedBox(width: 12),
              Expanded(child: StatCard(icon: Icons.check_circle_outline, value: '$answeredWeek', label: t.statAnsweredWeek, color: AppColors.success, background: AppColors.successSoft)),
            ],
          ),
          const SizedBox(height: 8),
          SectionHeader(title: t.needsReview, action: t.viewAll, onAction: () => context.go(Routes.doctorQueue)),
          if (toReview.isEmpty) Text(t.nothingToReview, style: AppText.caption),
          for (final c in toReview)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ConsultationCard(item: c, forDoctor: true, onTap: () => context.push(Routes.doctorReview(c.id))),
            ),
          SectionHeader(title: t.todayAppointments, action: t.navSchedule, onAction: () => context.go(Routes.doctorSchedule)),
          AsyncView(
            value: appointments,
            builder: (_) => todayList.isEmpty
                ? Text(t.noAppointmentsToday, style: AppText.caption)
                : Column(
                    children: [
                      for (final a in todayList)
                        Padding(padding: const EdgeInsets.only(bottom: 12), child: AppointmentCard(item: a, forDoctor: true)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
