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
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';
import 'clinic_details_screen.dart';

class AppointmentDetailsScreen extends ConsumerWidget {
  final String appointmentId;

  const AppointmentDetailsScreen({super.key, required this.appointmentId});

  void showCancelSheet(BuildContext context, WidgetRef ref, AppointmentDoc a) {
    final t = context.t;
    showAppSheet(context, [
      const Center(child: IconCircle(icon: Icons.warning_amber_rounded, color: AppColors.error, background: AppColors.errorSoft, size: 56)),
      const SizedBox(height: 12),
      Text(t.cancelTitle, style: AppText.title, textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(t.cancelText, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
      const SizedBox(height: 16),
      AppButton(
        text: t.yesCancel,
        type: ButtonType.danger,
        onPressed: () async {
          Navigator.pop(context);
          try {
            await ref.read(appointmentRepoProvider).cancel(a.id);
            if (context.mounted) showSuccess(context, t.appointmentCancelled);
          } catch (e) {
            if (context.mounted) showError(context, errorMessage(context, e));
          }
        },
      ),
      AppButton(text: t.goBack, type: ButtonType.ghost, onPressed: () => Navigator.pop(context)),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final appt = ref.watch(appointmentProvider(appointmentId));

    return AsyncView(
      value: appt,
      builder: (a) {
        if (a == null) return Scaffold(appBar: AppBar(), body: const ErrorBox());
        final clinic = ref.watch(clinicProvider(a.clinicId)).value;
        final canCancel = (a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed) &&
            a.start.isAfter(DateTime.now().add(const Duration(hours: 2)));

        return Scaffold(
          appBar: AppBar(title: Text(t.appointmentDetailsTitle)),
          bottomNavigationBar: canCancel
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AppButton(text: t.cancelAppointment, type: ButtonType.danger, onPressed: () => showCancelSheet(context, ref, a)),
                  ),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 76,
                      decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${a.start.day}', style: AppText.brand.copyWith(color: AppColors.tealDark, height: 1.1)),
                          Text(monthName(a.start), style: AppText.captionStrong.copyWith(color: AppColors.tealDark)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${dayName(a.start)}، ${timeText(a.start)}', style: AppText.title),
                    const SizedBox(height: 8),
                    appointmentChip(context, a.status),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    InfoRow(label: t.doctor, value: a.doctorName),
                    InfoRow(label: t.clinic, value: a.clinicName),
                    if (clinic != null) InfoRow(label: t.address, value: '${clinic.address}، ${clinic.area}'),
                    if (a.reason.isNotEmpty) InfoRow(label: t.visitReason, value: a.reason),
                    InfoRow(label: t.bookingNumber, value: a.id.substring(0, 8).toUpperCase()),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (clinic != null)
                AppButton(text: t.openInMaps, type: ButtonType.secondary, icon: Icons.open_in_new, onPressed: () => openMaps(context, clinic)),
              const SizedBox(height: 12),
              NoticeBox(type: NoticeType.info, message: t.cancelRule),
            ],
          ),
        );
      },
    );
  }
}
