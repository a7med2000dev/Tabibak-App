import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.watch(sessionProvider);
    final appointments = ref.watch(myAppointmentsProvider);
    final consultations = ref.watch(myConsultationsProvider);
    final unread = ref.watch(notificationsProvider).value?.where((n) => !n.read).length ?? 0;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.hello(session.name.split(' ').first), style: AppText.title),
            Text(t.homeSubtitle, style: AppText.caption),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.go(Routes.notifications),
            icon: Badge(isLabelVisible: unread > 0, smallSize: 8, backgroundColor: AppColors.coral, child: const Icon(Icons.notifications_none)),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(role: NavRole.patient, index: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.local_hospital_outlined,
                  title: t.bookAppointment,
                  subtitle: t.browseClinics,
                  filled: true,
                  onTap: () => context.go(Routes.clinics),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.chat_bubble_outline,
                  title: t.newConsultation,
                  subtitle: t.sendSymptoms,
                  onTap: () => context.push(Routes.newConsultation()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push(Routes.assistant),
            color: AppColors.infoSoft,
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.info),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.aiTitle, style: AppText.bodyStrong.copyWith(color: AppColors.info)),
                      Text(t.aiHomeHint, style: AppText.caption),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: AppColors.info),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SectionHeader(title: t.nextAppointment, action: t.viewAll, onAction: () => context.go(Routes.history)),
          AsyncView(
            value: appointments,
            loading: const LoadingList(count: 1),
            builder: (list) {
              final upcoming = list
                  .where((a) =>
                      (a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed) &&
                      a.start.isAfter(DateTime.now()))
                  .toList()
                ..sort((a, b) => a.start.compareTo(b.start));
              if (upcoming.isEmpty) return Text(t.noUpcomingAppointments, style: AppText.caption);
              final a = upcoming.first;
              return AppointmentCard(item: a, onTap: () => context.push(Routes.appointment(a.id)));
            },
          ),
          const SizedBox(height: 8),
          SectionHeader(title: t.activeConsultations, action: t.viewAll, onAction: () => context.go(Routes.history)),
          AsyncView(
            value: consultations,
            builder: (list) {
              final active = list.where((c) => c.status != ConsultationStatus.closed).take(3).toList();
              if (active.isEmpty) return Text(t.emptyConsultationsText, style: AppText.caption);
              return Column(
                children: [
                  for (final c in active)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ConsultationCard(item: c, onTap: () => context.push(Routes.consultation(c.id))),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.title, required this.subtitle, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.textPrimary;
    return AppCard(
      onTap: onTap,
      color: filled ? AppColors.teal : AppColors.surface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: filled ? Colors.white : AppColors.teal),
          const SizedBox(height: 10),
          Text(title, style: AppText.bodyStrong.copyWith(color: fg)),
          Text(subtitle, style: AppText.caption.copyWith(color: filled ? Colors.white70 : AppColors.textSecondary)),
        ],
      ),
    );
  }
}
