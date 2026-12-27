import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

final _slotProvider = StreamProvider.family<SlotDoc?, String>((ref, id) {
  return ref.watch(clinicRepoProvider).slot(id);
});

class BookingScreen extends ConsumerStatefulWidget {
  final String slotId;
  final String? consultationId;

  const BookingScreen({super.key, required this.slotId, this.consultationId});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final reason = TextEditingController();
  bool loading = false;

  Future<void> confirm() async {
    setState(() => loading = true);
    try {
      final id = await ref.read(appointmentRepoProvider).book(widget.slotId, reason.text, consultationId: widget.consultationId);
      if (mounted) context.pushReplacement(Routes.bookingDone(id));
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      if (e.message == 'slot-taken') {
        showConflictSheet(context);
      } else {
        showError(context, errorMessage(context, e));
      }
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final slot = ref.watch(_slotProvider(widget.slotId));
    return Scaffold(
      appBar: AppBar(title: Text(t.bookingTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(text: t.confirmBooking, loading: loading, onPressed: confirm),
        ),
      ),
      body: AsyncView(
        value: slot,
        builder: (s) {
          if (s == null) return EmptyState(icon: Icons.event_busy, title: t.slotTakenTitle, message: t.slotTakenText);
          final doctor = ref.watch(doctorProvider(s.doctorId)).value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  children: [
                    InfoRow(label: t.doctor, value: doctor == null ? '' : '${doctor.name} – ${doctor.specialty}'),
                    InfoRow(label: t.clinic, value: doctor?.clinicName ?? ''),
                    InfoRow(label: t.appointment, value: dateTimeText(s.start)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(label: t.visitReason, hint: t.visitReasonHint, maxLines: 3, controller: reason),
              const SizedBox(height: 16),
              NoticeBox(type: NoticeType.info, message: t.bookingInfo),
            ],
          );
        },
      ),
    );
  }

  void showConflictSheet(BuildContext context) {
    final t = context.t;
    showAppSheet(context, [
      const Center(child: IconCircle(icon: Icons.event_busy, color: AppColors.warning, background: AppColors.warningSoft, size: 56)),
      const SizedBox(height: 12),
      Text(t.slotTakenTitle, style: AppText.title, textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(t.slotTakenText, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
      const SizedBox(height: 16),
      AppButton(
        text: t.chooseAnotherTime,
        onPressed: () {
          Navigator.pop(context);
          context.pop();
        },
      ),
    ]);
  }
}
