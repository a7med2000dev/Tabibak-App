import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final birth = TextEditingController();
  final area = TextEditingController();
  final phone = TextEditingController();
  String gender = '';
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    name.text = ref.read(sessionProvider).name;
    try {
      final p = await ref.read(authRepoProvider).patientProfile();
      birth.text = p['birthDate'] ?? '';
      area.text = p['area'] ?? '';
      phone.text = p['phone'] ?? '';
      gender = p['gender'] ?? '';
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> save() async {
    final t = context.t;
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final repo = ref.read(authRepoProvider);
      await repo.updateName(name.text);
      await repo.savePatientProfile({
        'birthDate': birth.text.trim(),
        'area': area.text.trim(),
        'phone': phone.text.trim(),
        'gender': gender,
      });
      if (!mounted) return;
      showSuccess(context, t.changesSaved);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> pickBirth() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      initialDate: DateTime(1995),
    );
    if (d != null) birth.text = '${d.day}/${d.month}/${d.year}';
  }

  @override
  void dispose() {
    name.dispose();
    birth.dispose();
    area.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final session = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.editProfile)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(text: t.saveChanges, loading: saving, onPressed: loading ? null : save),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(child: AvatarCircle(initials: session.profile?.initials ?? '?', size: 80)),
                  const SizedBox(height: 16),
                  AppTextField(label: t.fullName, controller: name, validator: (v) => validateName(context, v)),
                  const SizedBox(height: 16),
                  AppTextField(label: t.email, initialValue: session.profile?.email, ltr: true, enabled: false),
                  const SizedBox(height: 4),
                  Text(t.emailLocked, style: AppText.caption),
                  const SizedBox(height: 16),
                  AppTextField(label: t.birthDate, controller: birth, dropdown: true, onTap: pickBirth),
                  const SizedBox(height: 16),
                  Text(t.gender, style: AppText.label),
                  const SizedBox(height: 6),
                  SegmentTabs(
                    items: [t.male, t.female],
                    selected: gender == 'female' ? 1 : (gender == 'male' ? 0 : -1),
                    onChanged: (i) => setState(() => gender = i == 0 ? 'male' : 'female'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: t.area, controller: area, hint: t.areaHint),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: t.phoneOptional,
                    controller: phone,
                    ltr: true,
                    keyboard: TextInputType.phone,
                    hint: '059xxxxxxx',
                    validator: (v) => validatePhone(context, v),
                  ),
                ],
              ),
            ),
    );
  }
}
