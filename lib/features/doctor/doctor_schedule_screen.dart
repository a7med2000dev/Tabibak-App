import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';

class DoctorScheduleScreen extends ConsumerStatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  ConsumerState<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends ConsumerState<DoctorScheduleScreen> {
  int day = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final days = List.generate(7, (i) {
      final n = DateTime.now().add(Duration(days: i));
      return DateTime(n.year, n.month, n.day);
    });
    final appointments = ref.watch(doctorAppointmentsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.navSchedule), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.doctor, index: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DayPicker(
            days: [for (final d in days) d == days[0] ? t.today : shortDayName(d)],
            dates: [for (final d in days) '${d.day}'],
            selected: day,
            onSelected: (i) => setState(() => day = i),
          ),
          const SizedBox(height: 12),
          AsyncView(
            value: appointments,
            builder: (all) {
              final list = all.where((a) => sameDay(a.start, days[day])).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetaText(icon: Icons.calendar_today_outlined, text: '${dateText(days[day])} · ${t.scheduleCount(list.length)}'),
                  const SizedBox(height: 12),
                  if (list.isEmpty) EmptyState(icon: Icons.event_available, title: t.noAppointmentsToday, message: ''),
                  for (final a in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 64, child: Text(timeText(a.start), style: AppText.bodyStrong)),
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(a.patientName, style: AppText.bodyStrong)),
                                      appointmentChip(context, a.status),
                                    ],
                                  ),
                                  if (a.reason.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(a.reason, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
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
