import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int tab = 0;
  int filter = 0;
  int period = 0; // 0: all, 1: last 3 months, 2: last month

  bool inPeriod(DateTime d) {
    if (period == 0) return true;
    final days = period == 1 ? 90 : 30;
    return d.isAfter(DateTime.now().subtract(Duration(days: days)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.historyTitle), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.patient, index: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentTabs(
            items: [t.consultations, t.appointments],
            selected: tab,
            onChanged: (i) => setState(() {
              tab = i;
              filter = 0;
            }),
          ),
          const SizedBox(height: 12),
          FilterChipsRow(
            items: tab == 0
                ? [t.all, t.activeFilter, t.statusAnswered, t.statusClosed]
                : [t.all, t.upcoming, t.completedFilter, t.cancelledFilter],
            selected: filter,
            onSelected: (i) => setState(() => filter = i),
          ),
          const SizedBox(height: 8),
          FilterChipsRow(
            items: [t.periodAll, t.periodLast3Months, t.periodLastMonth],
            selected: period,
            onSelected: (i) => setState(() => period = i),
          ),
          const SizedBox(height: 12),
          if (tab == 0) _consultations(context) else _appointments(context),
        ],
      ),
    );
  }

  Widget _consultations(BuildContext context) {
    final t = context.t;
    return AsyncView(
      value: ref.watch(myConsultationsProvider),
      builder: (all) {
        if (all.isEmpty) {
          return Column(
            children: [
              EmptyState(icon: Icons.chat_bubble_outline, title: t.emptyConsultationsTitle, message: t.emptyConsultationsText),
              AppButton(text: t.startConsultation, onPressed: () => context.push(Routes.newConsultation())),
            ],
          );
        }
        var list = all.where((c) => inPeriod(c.createdAt)).toList();
        if (filter == 1) {
          list = list
              .where((c) => c.status != ConsultationStatus.closed && c.status != ConsultationStatus.answered)
              .toList();
        }
        if (filter == 2) list = list.where((c) => c.status == ConsultationStatus.answered).toList();
        if (filter == 3) list = list.where((c) => c.status == ConsultationStatus.closed).toList();
        if (list.isEmpty) return EmptyState(icon: Icons.search, title: t.noResults, message: t.noResultsText);
        return Column(
          children: [
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ConsultationCard(item: c, onTap: () => context.push(Routes.consultation(c.id))),
              ),
          ],
        );
      },
    );
  }

  Widget _appointments(BuildContext context) {
    final t = context.t;
    return AsyncView(
      value: ref.watch(myAppointmentsProvider),
      builder: (all) {
        if (all.isEmpty) {
          return Column(
            children: [
              EmptyState(icon: Icons.calendar_today_outlined, title: t.emptyAppointmentsTitle, message: t.emptyAppointmentsText),
              AppButton(text: t.bookAppointment, onPressed: () => context.go(Routes.clinics)),
            ],
          );
        }
        var list = all.where((a) => inPeriod(a.start)).toList();
        final now = DateTime.now();
        if (filter == 1) {
          list = list
              .where((a) =>
                  a.start.isAfter(now) &&
                  (a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed))
              .toList();
        }
        if (filter == 2) list = list.where((a) => a.status == AppointmentStatus.completed).toList();
        if (filter == 3) {
          list = list
              .where((a) => a.status == AppointmentStatus.cancelled || a.status == AppointmentStatus.noShow)
              .toList();
        }
        if (list.isEmpty) return EmptyState(icon: Icons.search, title: t.noResults, message: t.noResultsText);
        return Column(
          children: [
            for (final a in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppointmentCard(item: a, onTap: () => context.push(Routes.appointment(a.id))),
              ),
          ],
        );
      },
    );
  }
}
