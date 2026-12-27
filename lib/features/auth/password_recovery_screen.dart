import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  ConsumerState<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends ConsumerState<PasswordRecoveryScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  bool sent = false;
  bool loading = false;

  Future<void> send() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await ref.read(authRepoProvider).sendReset(email.text);
      if (mounted) setState(() => sent = true);
    } catch (e) {
      // Same message whether the email exists or not (no account guessing).
      if (mounted) setState(() => sent = true);
      if (e.toString().contains('network') && mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.recoveryTitle)),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 16),
            const Center(child: IconCircle(icon: Icons.lock_outline, color: AppColors.teal, background: AppColors.tealSoft, size: 72)),
            const SizedBox(height: 16),
            Text(t.recoveryHeading, style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(t.recoveryText, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            AppTextField(
              label: t.email,
              hint: 'name@example.com',
              icon: Icons.mail_outline,
              ltr: true,
              controller: email,
              validator: (v) => validateEmail(context, v),
            ),
            const SizedBox(height: 16),
            AppButton(text: t.sendLink, loading: loading, onPressed: send),
            const SizedBox(height: 16),
            if (sent) NoticeBox(type: NoticeType.success, message: t.recoverySent),
          ],
        ),
      ),
    );
  }
}
