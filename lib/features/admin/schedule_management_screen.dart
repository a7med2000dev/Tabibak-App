import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_chip.dart';

// FR-16: the admin adds and turns off time slots. Overlaps are refused by the server.
class ScheduleManagementScreen extends ConsumerStatefulWidget {
  const ScheduleManagementScreen({super.key});

  @override
  ConsumerState<ScheduleManagementScreen> createState() => _ScheduleManagementScreenState();
}

class _ScheduleManagementScreenState extends ConsumerState<ScheduleManagementScreen> {
  String? doctorId;
  int day = 0;
  TimeOfDay from = const TimeOfDay(hour: 9, minute: 0);
  int minutes = 30;
  bool saving = false;
  String? overlap;

  List<DateTime> get days => List.generate(14, (i) {
        final n = DateTime.now().add(Duration(days: i));
        return DateTime(n.year, n.month, n.day);
      });

  // Checks the new slot against the day's slots before sending (the server checks again).
  String? localOverlap(List<SlotDoc> slots, DateTime start, DateTime end) {
    for (final s in slots.where((s) => s.active)) {
      if (start.isBefore(s.end) && end.isAfter(s.start)) return '${timeText(s.start)} – ${timeText(s.end)}';
    }
    return null;
  }

  Future<void> add(List<SlotDoc> slots) async {
    final t = context.t;
    final d = days[day];
    final start = DateTime(d.year, d.month, d.day, from.hour, from.minute);
    final end = start.add(Duration(minutes: minutes));
    if (start.isBefore(DateTime.now())) {
      showError(context, t.errSlotPast);
      return;
    }
    final clash = localOverlap(slots, start, end);
    if (clash != null) {
      setState(() => overlap = clash);
      return;
    }
    setState(() => saving = true);
    try {
      await ref.read(clinicRepoProvider).createSlot(doctorId!, start, minutes);
      if (mounted) showSuccess(context, t.slotAdded);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      if (e.message == 'slot-overlap') {
        setState(() => overlap = '');
      } else {
        showError(context, errorMessage(context, e));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> toggle(SlotDoc s) async {
    try {
      await ref.read(clinicRepoProvider).setSlotActive(s.id, !s.active);
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final clinicId = ref.watch(adminClinicIdProvider).value;
    final doctors = (ref.watch(allDoctorsProvider).value ?? [])
        .where((d) => d.clinicId == clinicId && d.accountStatus == AccountStatus.active)
        .toList();
    doctorId ??= doctors.isEmpty ? null : doctors.first.uid;
    final slots = doctorId == null ? null : ref.watch(slotsProvider(SlotQuery(doctorId!, days[day])));

    return Scaffold(
      appBar: AppBar(title: Text(t.scheduleManagementTitle)),
      body: doctorId == null
          ? EmptyState(icon: Icons.medical_services_outlined, title: t.noDoctors, message: '')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(t.doctor, style: AppText.label),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: doctorId,
                  items: [for (final d in doctors) DropdownMenuItem(value: d.uid, child: Text('${d.name} – ${d.specialty}'))],
                  onChanged: (v) => setState(() {
                    doctorId = v;
                    overlap = null;
                  }),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, i) => SizedBox(
                      width: 56,
                      child: DayPicker(
                        days: [i == 0 ? t.today : shortDayName(days[i])],
                        dates: ['${days[i].day}'],
                        selected: day == i ? 0 : -1,
                        onSelected: (_) => setState(() {
                          day = i;
                          overlap = null;
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AsyncView(
                  value: slots!,
                  builder: (list) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (list.isEmpty) Text(t.noSlotsThisDay, style: AppText.caption),
                      for (final s in list)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: s.active ? AppColors.surface : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.access_time, color: s.active ? AppColors.teal : AppColors.textTertiary, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Text('${timeText(s.start)} – ${timeText(s.end)}', style: AppText.bodyStrong)),
                              !s.available
                                  ? StatusChip(text: t.booked, color: ChipColor.info)
                                  : s.active
                                      ? StatusChip(text: t.free, color: ChipColor.green)
                                      : StatusChip(text: t.inactive, color: ChipColor.grey),
                              if (s.available)
                                IconButton(
                                  tooltip: s.active ? t.deactivate : t.activate,
                                  onPressed: () => toggle(s),
                                  icon: Icon(s.active ? Icons.block : Icons.check_circle_outline, color: AppColors.textSecondary),
                                )
                              else
                                const SizedBox(width: 48),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      SectionHeader(title: t.addSlotTitle),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final p = await showTimePicker(context: context, initialTime: from);
                                if (p == null) return;
                                setState(() {
                                  from = p;
                                  overlap = null;
                                });
                              },
                              icon: const Icon(Icons.schedule),
                              label: Text('${t.from}: ${timeText(DateTime(2000, 1, 1, from.hour, from.minute))}'),
                              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: minutes,
                              decoration: InputDecoration(labelText: t.slotLength),
                              items: [for (final m in [15, 20, 30, 45, 60]) DropdownMenuItem(value: m, child: Text(t.minutes(m)))],
                              onChanged: (v) => setState(() {
                                minutes = v ?? 30;
                                overlap = null;
                              }),
                            ),
                          ),
                        ],
                      ),
                      if (overlap != null) ...[
                        const SizedBox(height: 8),
                        NoticeBox(
                          type: NoticeType.warning,
                          title: t.overlapTitle,
                          message: overlap!.isEmpty ? t.overlapTextShort : t.overlapWith(overlap!),
                        ),
                      ],
                      const SizedBox(height: 16),
                      AppButton(text: t.addSlot, loading: saving, onPressed: overlap != null ? null : () => add(list)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
