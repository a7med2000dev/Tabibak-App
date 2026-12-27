import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';
import '../../shared/widgets/common_widgets.dart';

// Adds a doctor by email only. The account stays "pending verification"
// until the admin activates it. The doctor sets a password with
// "forgot password" on the login screen.
class AddDoctorScreen extends ConsumerStatefulWidget {
  const AddDoctorScreen({super.key});

  @override
  ConsumerState<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends ConsumerState<AddDoctorScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final name = TextEditingController();
  final specialty = TextEditingController();
  final license = TextEditingController();
  bool saving = false;

  Future<void> send() async {
    final t = context.t;
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await ref.read(clinicRepoProvider).inviteDoctor({
        'email': email.text.trim(),
        'name': name.text.trim(),
        'specialty': specialty.text.trim(),
        'license': license.text.trim(),
      });
      if (!mounted) return;
      showSuccess(context, t.inviteSent);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [email, name, specialty, license]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.addDoctor)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(text: t.sendInvite, loading: saving, onPressed: send),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.addDoctorText, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppTextField(
              label: t.doctorEmail,
              hint: 'doctor@example.com',
              icon: Icons.mail_outline,
              ltr: true,
              controller: email,
              validator: (v) => validateEmail(context, v),
            ),
            const SizedBox(height: 16),
            AppTextField(label: t.fullName, hint: t.doctorNameHint, controller: name, validator: (v) => validateName(context, v)),
            const SizedBox(height: 16),
            AppTextField(label: t.specialty, hint: t.specialtyHint, controller: specialty, validator: (v) => validateRequired(context, v)),
            const SizedBox(height: 16),
            AppTextField(label: t.licenseNumber, hint: 'PS-GZ-…', ltr: true, controller: license),
            const SizedBox(height: 16),
            NoticeBox(type: NoticeType.info, message: t.addDoctorPasswordNote),
          ],
        ),
      ),
    );
  }
}
