import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

// AI assistant: helps find a clinic, doctor and time, and write a clear
// consultation. It never diagnoses. Booking is always done by the patient.
class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final controller = TextEditingController();
  final scroll = ScrollController();
  final messages = <AiMessage>[];
  List<String> doctorIds = [];
  bool consent = false;
  bool thinking = false;

  Future<void> send([String? preset]) async {
    final text = (preset ?? controller.text).trim();
    if (text.isEmpty || thinking) return;
    controller.clear();
    setState(() {
      messages.add(AiMessage(role: 'user', text: text));
      thinking = true;
      doctorIds = [];
    });
    _scrollDown();
    try {
      final reply = await ref.read(aiRepoProvider).ask(messages);
      setState(() {
        messages.add(AiMessage(role: 'assistant', text: reply.text, emergency: reply.emergency));
        doctorIds = reply.doctorIds;
      });
    } catch (e) {
      if (mounted) {
        setState(() => messages.removeLast());
        controller.text = text;
        showErrorMessage(e);
      }
    } finally {
      if (mounted) setState(() => thinking = false);
      _scrollDown();
    }
  }

  void showErrorMessage(Object e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(context, e))));
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    if (!consent) {
      return Scaffold(
        appBar: AppBar(title: Text(t.aiTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 24),
            const Center(child: IconCircle(icon: Icons.auto_awesome, color: AppColors.info, background: AppColors.infoSoft, size: 88)),
            const SizedBox(height: 16),
            Text(t.aiTitle, style: AppText.brand, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(t.aiIntro, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            NoticeBox(type: NoticeType.emergency, title: t.notForEmergencies, message: t.emergencyText),
            const SizedBox(height: 12),
            NoticeBox(type: NoticeType.info, title: t.aiNotDoctor, message: t.aiConsent),
            const SizedBox(height: 16),
            AppButton(text: t.aiAgree, onPressed: () => setState(() => consent = true)),
          ],
        ),
      );
    }

    final suggestions = [t.aiSuggest1, t.aiSuggest2, t.aiSuggest3];

    return Scaffold(
      appBar: AppBar(title: Text(t.aiTitle)),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                  decoration: InputDecoration(
                    hintText: t.aiHint,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: thinking ? null : () => send(),
                style: IconButton.styleFrom(backgroundColor: AppColors.teal, minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.send, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        controller: scroll,
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.aiNotDoctorShort, style: AppText.caption, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          if (messages.isEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final s in suggestions) ActionChip(label: Text(s), onPressed: () => send(s))],
            ),
          for (final m in messages)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: m.emergency
                  ? Column(
                      children: [
                        NoticeBox(type: NoticeType.emergency, title: t.notForEmergencies, message: m.text),
                        const SizedBox(height: 8),
                        AppButton(
                          text: t.callAmbulance,
                          type: ButtonType.danger,
                          icon: Icons.call,
                          onPressed: () => launchUrl(Uri.parse('tel:101')),
                        ),
                      ],
                    )
                  : MessageBubble(
                      text: m.text,
                      time: m.role == 'user' ? t.you : t.aiTitle,
                      mine: m.role == 'user',
                      color: m.role == 'user' ? AppColors.surface : AppColors.infoSoft,
                    ),
            ),
          if (thinking)
            Row(
              children: [
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 8),
                Text(t.aiThinking, style: AppText.caption),
              ],
            ),
          for (final id in doctorIds) _DoctorLink(doctorId: id),
        ],
      ),
    );
  }
}

class _DoctorLink extends ConsumerWidget {
  final String doctorId;

  const _DoctorLink({required this.doctorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctor = ref.watch(doctorProvider(doctorId)).value;
    final today = ref.watch(doctorsTodayProvider).value ?? <String>{};
    if (doctor == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DoctorCard(
        doctor: doctor,
        availableToday: today.contains(doctor.uid),
        onTap: () => context.push(Routes.doctorProfile(doctor.uid)),
      ),
    );
  }
}
