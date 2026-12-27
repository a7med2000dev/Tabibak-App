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
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/consultation_parts.dart';
import '../../shared/widgets/status_labels.dart';

class DoctorReviewScreen extends ConsumerStatefulWidget {
  final String consultationId;

  const DoctorReviewScreen({super.key, required this.consultationId});

  @override
  ConsumerState<DoctorReviewScreen> createState() => _DoctorReviewScreenState();
}

class _DoctorReviewScreenState extends ConsumerState<DoctorReviewScreen> {
  final reply = TextEditingController();
  bool busy = false;
  bool started = false;

  Future<void> run(String action, String successText, {String text = ''}) async {
    setState(() => busy = true);
    try {
      await ref.read(consultationRepoProvider).doctorAction(widget.consultationId, action, text: text);
      if (!mounted) return;
      if (successText.isNotEmpty) showSuccess(context, successText);
      if (action == 'reply') reply.clear();
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // Opening a new consultation moves it to "under review".
  void markStarted(ConsultationDoc c) {
    if (started || c.status != ConsultationStatus.submitted) return;
    started = true;
    ref.read(consultationRepoProvider).doctorAction(c.id, 'start_review').catchError((_) {});
  }

  void textSheet({required String title, required String body, required String button, required ButtonType type, required void Function(String) onSend}) {
    final t = context.t;
    final controller = TextEditingController();
    showAppSheet(context, [
      Text(title, style: AppText.title),
      const SizedBox(height: 6),
      Text(body, style: AppText.body.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 16),
      AppTextField(label: t.noteToPatient, maxLines: 3, hint: t.noteHint, controller: controller),
      const SizedBox(height: 16),
      AppButton(
        text: button,
        type: type,
        onPressed: () {
          if (controller.text.trim().isEmpty) return;
          Navigator.pop(context);
          onSend(controller.text.trim());
        },
      ),
      AppButton(text: t.cancel, type: ButtonType.ghost, onPressed: () => Navigator.pop(context)),
    ]);
  }

  @override
  void dispose() {
    reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final consultation = ref.watch(consultationProvider(widget.consultationId));
    final repo = ref.read(consultationRepoProvider);
    final uid = ref.read(sessionProvider).uid;

    return AsyncView(
      value: consultation,
      builder: (c) {
        if (c == null) return Scaffold(appBar: AppBar(), body: const ErrorBox());
        markStarted(c);
        final open = c.status != ConsultationStatus.closed;

        return Scaffold(
          appBar: AppBar(
            title: Text(t.reviewTitle),
            actions: [
              if (open)
                TextButton(
                  onPressed: busy ? null : () => run('close', t.consultationClosed),
                  child: Text(t.closeConsultation),
                ),
            ],
          ),
          bottomNavigationBar: open
              ? SafeArea(
                  child: Container(
                    color: AppColors.surface,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppButton(
                          text: t.sendReply,
                          loading: busy,
                          onPressed: () {
                            if (reply.text.trim().isEmpty) return;
                            run('reply', t.replySent, text: reply.text.trim());
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: t.requestInfo,
                                type: ButtonType.secondary,
                                onPressed: busy
                                    ? null
                                    : () => textSheet(
                                          title: t.requestInfoTitle,
                                          body: t.requestInfoText,
                                          button: t.sendRequest,
                                          type: ButtonType.primary,
                                          onSend: (x) => run('request_info', t.requestSent, text: x),
                                        ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppButton(
                                text: t.recommendVisit,
                                type: ButtonType.coral,
                                onPressed: busy
                                    ? null
                                    : () => textSheet(
                                          title: t.recommendTitle,
                                          body: t.recommendText,
                                          button: t.confirmRecommendation,
                                          type: ButtonType.coral,
                                          onSend: (x) => run('recommend_visit', t.recommendationSent, text: x),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Row(
                  children: [
                    AvatarCircle(initials: c.patientName.isEmpty ? '?' : c.patientName[0]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.patientName, style: AppText.bodyStrong),
                          Text(agoText(c.createdAt), style: AppText.caption),
                        ],
                      ),
                    ),
                    consultationChip(context, c.status),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoticeBox(type: NoticeType.emergency, title: t.notForEmergencies, message: t.doctorEmergencyText),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final f in [
                      [t.mainComplaint, c.title],
                      [t.symptoms, c.symptoms],
                      [t.duration, c.duration],
                      if (c.notes.isNotEmpty) [t.notes, c.notes],
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(f[0], style: AppText.caption),
                            Text(f[1], style: AppText.body),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilesList(stream: repo.filesForDoctor(c.id, uid)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionHeader(title: t.conversation),
              const SizedBox(height: 8),
              MessagesList(consultationId: c.id, myRole: 'doctor'),
              if (open) ...[
                const SizedBox(height: 16),
                AppTextField(label: t.yourReply, hint: t.replyHint, maxLines: 4, controller: reply),
              ],
            ],
          ),
        );
      },
    );
  }
}
