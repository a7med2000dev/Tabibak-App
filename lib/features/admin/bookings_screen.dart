import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../data/statuses.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';

// FR-23, FR-24: the admin confirms or cancels bookings and filters them.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  int filter = 0;
  int when = 0; // 0 today, 1 next 7 days, 2 all
  String? doctorId;
  String? busyId;

  static const _statuses = [
    AppointmentStatus.pending,
    AppointmentStatus.confirmed,
    AppointmentStatus.cancelled,
    AppointmentStatus.completed,
    AppointmentStatus.noShow,
  ];

  Future<void> setStatus(AppointmentDoc a, String status, String message) async {
    setState(() => busyId = a.id);
    try {
      await ref.read(appointmentRepoProvider).setStatus(a.id, status);
      if (mounted) showSuccess(context, message);
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final clinicId = ref.watch(adminClinicIdProvider).value;
    final doctors = (ref.watch(allDoctorsProvider).value ?? []).where((d) => d.clinicId == clinicId).toList();

    return Scaffold(
      appBar: AppBar(title: Text(t.navBookings), automaticallyImplyLeading: false),
      bottomNavigationBar: const AppBottomNav(role: NavRole.admin, index: 3),
      body: clinicId == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FilterChipsRow(
                  items: [t.statusPending, t.statusConfirmed, t.statusCancelled, t.statusCompleted, t.statusNoShow],
                  selected: filter,
                  onSelected: (i) => setState(() => filter = i),
                ),
                const SizedBox(height: 8),
                FilterChipsRow(
                  items: [t.today, t.next7Days, t.all],
                  selected: when,
                  onSelected: (i) => setState(() => when = i),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: doctorId,
                  items: [
                    DropdownMenuItem(value: null, child: Text(t.allDoctors)),
                    for (final d in doctors) DropdownMenuItem(value: d.uid, child: Text(d.name)),
                  ],
                  onChanged: (v) => setState(() => doctorId = v),
                ),
                const SizedBox(height: 12),
                AsyncView(
                  value: ref.watch(clinicAppointmentsProvider(clinicId)),
                  builder: (all) {
                    final now = DateTime.now();
                    var list = all.where((a) => a.status == _statuses[filter]).toList();
                    if (when == 0) list = list.where((a) => sameDay(a.start, now)).toList();
                    if (when == 1) {
                      list = list
                          .where((a) => a.start.isAfter(now.subtract(const Duration(hours: 12))) && a.start.isBefore(now.add(const Duration(days: 7))))
                          .toList();
                    }
                    if (doctorId != null) list = list.where((a) => a.doctorId == doctorId).toList();
                    if (list.isEmpty) return EmptyState(icon: Icons.event_available, title: t.noResults, message: '');
                    return Column(children: [for (final a in list) _card(context, a)]);
                  },
                ),
              ],
            ),
    );
  }

  Widget _card(BuildContext context, AppointmentDoc a) {
    final t = context.t;
    final busy = busyId == a.id;
    final past = a.start.isBefore(DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(a.patientName, style: AppText.bodyStrong)),
                appointmentChip(context, a.status),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                MetaText(icon: Icons.access_time, text: dateTimeText(a.start)),
                MetaText(icon: Icons.medical_services_outlined, text: a.doctorName),
              ],
            ),
            if (a.reason.isNotEmpty || a.consultationId != null) ...[
              const SizedBox(height: 4),
              Text(
                [if (a.reason.isNotEmpty) a.reason, if (a.consultationId != null) t.fromRecommendation].join(' · '),
                style: AppText.caption,
              ),
            ],
            if (a.status == AppointmentStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: AppButton(text: t.confirm, loading: busy, onPressed: () => setStatus(a, 'confirmed', t.bookingConfirmed))),
                  const SizedBox(width: 8),
                  Expanded(child: AppButton(text: t.cancel, type: ButtonType.danger, onPressed: busy ? null : () => setStatus(a, 'cancelled', t.appointmentCancelled))),
                ],
              ),
            ],
            if (a.status == AppointmentStatus.confirmed) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (past) Expanded(child: AppButton(text: t.markCompleted, type: ButtonType.secondary, loading: busy, onPressed: () => setStatus(a, 'completed', t.changesSaved))),
                  if (past) const SizedBox(width: 8),
                  if (past) Expanded(child: AppButton(text: t.markNoShow, type: ButtonType.ghost, onPressed: busy ? null : () => setStatus(a, 'no_show', t.changesSaved))),
                  if (!past) Expanded(child: AppButton(text: t.cancel, type: ButtonType.danger, loading: busy, onPressed: () => setStatus(a, 'cancelled', t.appointmentCancelled))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
