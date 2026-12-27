import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_labels.dart';

class BookingDoneScreen extends ConsumerWidget {
  final String appointmentId;

  const BookingDoneScreen({super.key, required this.appointmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final appt = ref.watch(appointmentProvider(appointmentId));
    return Scaffold(
      body: SafeArea(
        child: AsyncView(
          value: appt,
          builder: (a) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 60),
              const Center(child: IconCircle(icon: Icons.check_circle_outline, color: AppColors.success, background: AppColors.successSoft)),
              const SizedBox(height: 16),
              Text(t.bookingSentTitle, style: AppText.brand, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(t.bookingSentText, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (a != null) Center(child: appointmentChip(context, a.status)),
              const SizedBox(height: 16),
              if (a != null)
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(label: t.doctor, value: a.doctorName),
                      InfoRow(label: t.clinic, value: a.clinicName),
                      InfoRow(label: t.appointment, value: dateTimeText(a.start)),
                      InfoRow(label: t.bookingNumber, value: a.id.substring(0, 8).toUpperCase()),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              AppButton(text: t.viewAppointment, onPressed: () => context.pushReplacement(Routes.appointment(appointmentId))),
              const SizedBox(height: 8),
              AppButton(text: t.backHome, type: ButtonType.ghost, onPressed: () => context.go(Routes.patientHome)),
            ],
          ),
        ),
      ),
    );
  }
}
