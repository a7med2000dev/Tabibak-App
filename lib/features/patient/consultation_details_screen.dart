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
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/consultation_parts.dart';
import '../../shared/widgets/status_labels.dart';

class ConsultationDetailsScreen extends ConsumerWidget {
  final String consultationId;

  const ConsultationDetailsScreen({super.key, required this.consultationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final consultation = ref.watch(consultationProvider(consultationId));
    final repo = ref.read(consultationRepoProvider);
    final uid = ref.read(sessionProvider).uid;

    return AsyncView(
      value: consultation,
      builder: (c) {
        if (c == null) return Scaffold(appBar: AppBar(), body: const ErrorBox());
        return Scaffold(
          appBar: AppBar(title: Text(t.consultationDetailsTitle)),
          bottomNavigationBar: MessageComposer(
            enabled: c.status != ConsultationStatus.closed,
            onSend: (text) => repo.sendMessage(c.id, text, 'patient'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.title, style: AppText.section)),
                        consultationChip(context, c.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      children: [
                        MetaText(icon: Icons.medical_services_outlined, text: c.doctorName),
                        MetaText(icon: Icons.access_time, text: agoText(c.createdAt)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoticeBox(type: NoticeType.emergency, title: t.notForEmergencies, message: t.emergencyText),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.complaintAndSymptoms, style: AppText.bodyStrong),
                    const SizedBox(height: 6),
                    Text('${c.symptoms}\n${t.duration}: ${c.duration}', style: AppText.body.copyWith(color: AppColors.textSecondary)),
                    if (c.notes.isNotEmpty) Text('${t.notes}: ${c.notes}', style: AppText.caption),
                    const SizedBox(height: 10),
                    FilesList(stream: repo.files(c.id, uid)),
                  ],
                ),
              ),
              if (c.status == ConsultationStatus.waitingForPatient) ...[
                const SizedBox(height: 12),
                NoticeBox(type: NoticeType.warning, title: t.doctorNeedsInfo, message: t.replyBelow),
              ],
              const SizedBox(height: 16),
              SectionHeader(title: t.conversation),
              const SizedBox(height: 8),
              MessagesList(consultationId: c.id, myRole: 'patient'),
              if (c.status == ConsultationStatus.appointmentRecommended) ...[
                const SizedBox(height: 8),
                AppCard(
                  color: AppColors.tealSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MetaText(icon: Icons.calendar_today_outlined, text: t.doctorRecommendsVisit, color: AppColors.tealDark),
                      const SizedBox(height: 10),
                      AppButton(
                        text: t.bookNow,
                        type: ButtonType.coral,
                        onPressed: () => context.push(Routes.doctorProfile(c.doctorId, consultationId: c.id)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
