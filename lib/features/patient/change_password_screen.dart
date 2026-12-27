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

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final current = TextEditingController();
  final newPass = TextEditingController();
  bool saving = false;
  int strength = 0;

  int measure(String v) {
    var s = 0;
    if (v.length >= 8) s++;
    if (RegExp(r'\d').hasMatch(v)) s++;
    if (RegExp(r'[A-Z]').hasMatch(v) || RegExp(r'[a-z]').hasMatch(v)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(v) || v.length >= 12) s++;
    return s;
  }

  Future<void> save() async {
    final t = context.t;
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await ref.read(authRepoProvider).changePassword(current.text, newPass.text);
      if (!mounted) return;
      showSuccess(context, t.passwordChanged);
      context.pop();
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    current.dispose();
    newPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final color = strength >= 3 ? AppColors.success : (strength == 2 ? AppColors.warning : AppColors.error);
    return Scaffold(
      appBar: AppBar(title: Text(t.changePassword)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(text: t.updatePassword, loading: saving, onPressed: save),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.passwordAdvice, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppTextField(
              label: t.currentPassword,
              icon: Icons.lock_outline,
              ltr: true,
              password: true,
              controller: current,
              validator: (v) => validateRequired(context, v),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: t.newPassword,
              icon: Icons.lock_outline,
              ltr: true,
              password: true,
              controller: newPass,
              onChanged: (v) => setState(() => strength = measure(v)),
              validator: (v) => validatePassword(context, v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      color: i < strength ? color : AppColors.border,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(t.passwordRule, style: AppText.caption),
            const SizedBox(height: 16),
            AppTextField(
              label: t.confirmNewPassword,
              icon: Icons.lock_outline,
              ltr: true,
              password: true,
              validator: (v) => v != newPass.text ? t.passwordsDontMatch : null,
            ),
          ],
        ),
      ),
    );
  }
}
