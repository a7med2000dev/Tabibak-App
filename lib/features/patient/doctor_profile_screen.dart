import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

class DoctorProfileScreen extends ConsumerStatefulWidget {
  final String doctorId;
  final String? consultationId;

  const DoctorProfileScreen({super.key, required this.doctorId, this.consultationId});

  @override
  ConsumerState<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends ConsumerState<DoctorProfileScreen> {
  int day = 0;
  SlotDoc? selected;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final doctor = ref.watch(doctorProvider(widget.doctorId));
    final days = List.generate(7, (i) {
      final n = DateTime.now().add(Duration(days: i));
      return DateTime(n.year, n.month, n.day);
    });
    final slots = ref.watch(slotsProvider(SlotQuery(widget.doctorId, days[day])));

    return Scaffold(
      appBar: AppBar(title: Text(t.doctorProfileTitle)),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  text: selected == null ? t.chooseTime : t.bookAt(timeText(selected!.start)),
                  type: ButtonType.coral,
                  onPressed: selected == null
                      ? null
                      : () => context.push(Routes.booking(selected!.id, consultationId: widget.consultationId)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: t.sendConsultation,
                  type: ButtonType.secondary,
                  onPressed: () => context.push(Routes.newConsultation(doctorId: widget.doctorId)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: AsyncView(
        value: doctor,
        builder: (d) {
          if (d == null) return EmptyState(icon: Icons.search, title: t.noResults, message: '');
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  children: [
                    AvatarCircle(initials: d.initials, size: 72),
                    const SizedBox(height: 8),
                    Text(d.name, style: AppText.title),
                    Text('${d.specialty} · ${d.clinicName}', style: AppText.body.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    MetaText(icon: Icons.verified_user_outlined, text: t.verifiedDoctor, color: AppColors.success),
                  ],
                ),
              ),
              if (d.bio.isNotEmpty) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.about, style: AppText.section),
                      const SizedBox(height: 6),
                      Text(d.bio, style: AppText.body.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SectionHeader(title: t.availableSlots),
              const SizedBox(height: 8),
              DayPicker(
                days: [for (final x in days) x == days[0] ? t.today : shortDayName(x)],
                dates: [for (final x in days) '${x.day}'],
                selected: day,
                onSelected: (i) => setState(() {
                  day = i;
                  selected = null;
                }),
              ),
              const SizedBox(height: 12),
              AsyncView(
                value: slots,
                loading: const Center(child: CircularProgressIndicator()),
                builder: (list) {
                  final future = list.where((s) => s.start.isAfter(DateTime.now())).toList();
                  if (future.isEmpty) {
                    return EmptyState(icon: Icons.event_busy, title: t.noSlots, message: t.noSlotsText);
                  }
                  return SlotGrid(
                    times: [for (final s in future) timeText(s.start)],
                    available: [for (final s in future) s.available],
                    selected: selected == null ? -1 : future.indexWhere((s) => s.id == selected!.id),
                    onSelected: (i) => setState(() => selected = future[i]),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
