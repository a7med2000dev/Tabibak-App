import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import 'async_view.dart';
import 'cards.dart';
import 'common_widgets.dart';

// Parts shared by the patient's consultation screen and the doctor's review screen.

class MessagesList extends ConsumerWidget {
  final String consultationId;
  final String myRole;

  const MessagesList({super.key, required this.consultationId, required this.myRole});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final messages = ref.watch(messagesProvider(consultationId));
    return AsyncView(
      value: messages,
      loading: const Center(child: CircularProgressIndicator()),
      builder: (list) {
        if (list.isEmpty) return Text(t.noMessages, style: AppText.caption);
        return Column(
          children: [
            for (final m in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _message(context, m),
              ),
          ],
        );
      },
    );
  }

  Widget _message(BuildContext context, MessageDoc m) {
    final t = context.t;
    final mine = m.senderRole == myRole;
    final who = m.senderRole == 'doctor' ? t.doctor : t.patient;
    if (m.kind == 'info_request') {
      return NoticeBox(type: NoticeType.warning, title: t.doctorNeedsInfo, message: m.text);
    }
    if (m.kind == 'recommendation') {
      return NoticeBox(type: NoticeType.info, title: t.doctorRecommendsVisit, message: m.text);
    }
    return MessageBubble(text: m.text, time: '$who · ${timeText(m.createdAt)}', mine: mine);
  }
}

class FilesList extends ConsumerWidget {
  final Stream<List<FileDoc>> stream;

  const FilesList({super.key, required this.stream});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return StreamBuilder<List<FileDoc>>(
      stream: stream,
      builder: (context, snap) {
        final list = snap.data ?? [];
        if (list.isEmpty) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.attachedFiles(list.length), style: AppText.label),
            const SizedBox(height: 6),
            for (final f in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FileTile(
                  name: f.name,
                  info: sizeText(f.size),
                  image: f.isImage,
                  action: Icons.visibility_outlined,
                  onAction: () => openMedicalFile(context, ref, f),
                ),
              ),
          ],
        );
      },
    );
  }
}

// Downloads the private file (no public link) and opens it:
// images inside the app, PDFs with the phone's PDF viewer (FR-08).
Future<void> openMedicalFile(BuildContext context, WidgetRef ref, FileDoc f) async {
  final t = context.t;
  try {
    final bytes = await ref.read(consultationRepoProvider).fileBytes(f.storagePath);
    if (!context.mounted) return;
    if (f.isImage) {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          insetPadding: const EdgeInsets.all(12),
          child: InteractiveViewer(child: Image.memory(bytes)),
        ),
      );
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${f.name}');
    await file.writeAsBytes(bytes, flush: true);
    await OpenFilex.open(file.path);
  } catch (_) {
    if (context.mounted) showError(context, t.fileOpenError);
  }
}

class MessageComposer extends StatefulWidget {
  final Future<void> Function(String text) onSend;
  final bool enabled;

  const MessageComposer({super.key, required this.onSend, this.enabled = true});

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final controller = TextEditingController();
  bool sending = false;

  Future<void> send() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    setState(() => sending = true);
    try {
      await widget.onSend(text);
      controller.clear();
    } catch (_) {
      if (mounted) showError(context, context.t.messageSendError);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (!widget.enabled) return const SizedBox();
    return SafeArea(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: t.writeMessage,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: sending ? null : send,
              style: IconButton.styleFrom(backgroundColor: AppColors.teal, minimumSize: const Size(48, 48)),
              icon: sending
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
