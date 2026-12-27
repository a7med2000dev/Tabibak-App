import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../data/drafts.dart';
import '../../data/file_prep.dart';
import '../../data/models.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/common_widgets.dart';

class _Picked {
  final File file;
  final String name;
  final int originalSize;
  final int size;
  double progress = 0;

  _Picked(this.file, this.name, this.originalSize, this.size);
}

class NewConsultationScreen extends ConsumerStatefulWidget {
  final String? doctorId;

  const NewConsultationScreen({super.key, this.doctorId});

  @override
  ConsumerState<NewConsultationScreen> createState() => _NewConsultationScreenState();
}

class _NewConsultationScreenState extends ConsumerState<NewConsultationScreen> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final symptoms = TextEditingController();
  final notes = TextEditingController();
  String? duration;
  String? doctorId;
  final files = <_Picked>[];
  String? fileError;
  bool sending = false;
  bool savedAsDraft = false;

  @override
  void initState() {
    super.initState();
    doctorId = widget.doctorId;
  }

  @override
  void dispose() {
    title.dispose();
    symptoms.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> pickFile() async {
    final t = context.t;
    final picked = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedExtensions);
    if (picked == null || picked.path == null) return;
    final originalSize = await picked.length() ?? 0;
    final check = checkFile(picked.name, originalSize);
    if (check != FileCheck.ok) {
      setState(() => fileError = check == FileCheck.badType ? t.fileRejected : t.fileTooBig);
      return;
    }
    final file = await compressIfImage(File(picked.path!));
    final name = file.path == picked.path ? picked.name : '${p.basenameWithoutExtension(picked.name)}.jpg';
    final size = await file.length();
    setState(() {
      fileError = null;
      files.add(_Picked(file, name, originalSize, size));
    });
  }

  Future<void> send(DoctorDoc doctor) async {
    final t = context.t;
    if (!formKey.currentState!.validate()) return;
    if (duration == null) {
      showError(context, t.chooseDuration);
      return;
    }
    final session = ref.read(sessionProvider);
    setState(() => sending = true);

    final offline = (await Connectivity().checkConnectivity()).contains(ConnectivityResult.none);
    try {
      if (offline) {
        // FR-33: keep it on the phone and send it when the internet comes back.
        await DraftStore.save(Draft(
          patientId: session.uid,
          patientName: session.name,
          doctorId: doctor.uid,
          doctorName: doctor.name,
          title: title.text.trim(),
          symptoms: symptoms.text.trim(),
          duration: duration!,
          notes: notes.text.trim(),
          files: [for (final f in files) f.file.path],
        ));
        setState(() => savedAsDraft = true);
        return;
      }

      final repo = ref.read(consultationRepoProvider);
      final id = await repo.create(
        patientName: session.name,
        doctorId: doctor.uid,
        doctorName: doctor.name,
        title: title.text.trim(),
        symptoms: symptoms.text.trim(),
        duration: duration!,
        notes: notes.text.trim(),
      );
      for (final f in files) {
        await repo.uploadFile(
          consultationId: id,
          doctorId: doctor.uid,
          file: f.file,
          name: f.name,
          contentType: contentTypeOf(f.name),
          onProgress: (v) => setState(() => f.progress = v),
        );
      }
      if (!mounted) return;
      showSuccess(context, t.consultationSent);
      context.pushReplacement(Routes.consultation(id));
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void chooseDoctor(List<DoctorDoc> doctors) {
    final t = context.t;
    showAppSheet(context, [
      Text(t.chooseDoctor, style: AppText.title),
      const SizedBox(height: 12),
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final d in doctors)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DoctorCard(
                  doctor: d,
                  extra: d.clinicName,
                  onTap: () {
                    setState(() => doctorId = d.uid);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final doctors = ref.watch(activeDoctorsProvider);

    if (savedAsDraft) {
      return Scaffold(
        appBar: AppBar(title: Text(t.newConsultation)),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              NoticeBox(type: NoticeType.draft, title: t.savedAsDraft, message: t.draftText),
              const SizedBox(height: 16),
              AppButton(text: t.ok, onPressed: () => context.go(Routes.patientHome)),
            ],
          ),
        ),
      );
    }

    return AsyncView(
      value: doctors,
      builder: (list) {
        final doctor = list.where((d) => d.uid == doctorId).firstOrNull;
        final durations = [t.durationToday, t.duration1to3, t.durationWeek, t.durationMonth, t.durationLonger];
        return Scaffold(
          appBar: AppBar(title: Text(t.newConsultation)),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton(
                text: t.sendConsultationButton,
                loading: sending,
                onPressed: doctor == null ? null : () => send(doctor),
              ),
            ),
          ),
          body: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                NoticeBox(type: NoticeType.emergency, title: t.notForEmergencies, message: t.emergencyText),
                const SizedBox(height: 16),
                Text(t.doctor, style: AppText.label),
                const SizedBox(height: 6),
                doctor == null
                    ? OutlinedButton.icon(
                        onPressed: () => chooseDoctor(list),
                        icon: const Icon(Icons.person_search_outlined),
                        label: Text(t.chooseDoctor),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      )
                    : DoctorCard(doctor: doctor, extra: t.changeDoctor, onTap: () => chooseDoctor(list)),
                const SizedBox(height: 16),
                AppTextField(
                  label: t.mainComplaint,
                  hint: t.mainComplaintHint,
                  controller: title,
                  validator: (v) => validateRequired(context, v),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: t.symptoms,
                  hint: t.symptomsHint,
                  maxLines: 4,
                  controller: symptoms,
                  validator: (v) => (v == null || v.trim().length < 10) ? t.symptomsTooShort : null,
                ),
                const SizedBox(height: 16),
                Text(t.duration, style: AppText.label),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in durations)
                      ChoiceChip(
                        label: Text(d),
                        selected: duration == d,
                        onSelected: (_) => setState(() => duration = d),
                        selectedColor: AppColors.tealSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(label: t.notesOptional, hint: t.notesHint, controller: notes, maxLines: 2),
                const SizedBox(height: 16),
                Text(t.attachments, style: AppText.label),
                const SizedBox(height: 6),
                for (final f in files)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FileTile(
                      name: f.name,
                      image: isImageName(f.name),
                      info: sending
                          ? t.uploading((f.progress * 100).round())
                          : (f.size < f.originalSize
                              ? t.compressedInfo(sizeText(f.size), sizeText(f.originalSize))
                              : sizeText(f.size)),
                      state: sending ? FileState.uploading : FileState.normal,
                      progress: f.progress,
                      onAction: sending ? null : () => setState(() => files.remove(f)),
                    ),
                  ),
                if (fileError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FileTile(name: t.fileNotAdded, info: fileError!, state: FileState.rejected),
                  ),
                if (files.length < 5)
                  OutlinedButton.icon(
                    onPressed: sending ? null : pickFile,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(t.attachFile),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(64),
                      foregroundColor: AppColors.teal,
                      side: const BorderSide(color: AppColors.teal),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(t.allowedFiles, style: AppText.caption, textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      },
    );
  }
}
