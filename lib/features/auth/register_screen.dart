import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/async_view.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool agreed = false;
  bool loading = false;

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await ref.read(authRepoProvider).register(name.text, email.text, password.text);
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.registerTitle)),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.registerSubtitle, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            AppTextField(label: t.fullName, hint: t.fullNameHint, controller: name, validator: (v) => validateName(context, v)),
            const SizedBox(height: 16),
            AppTextField(
              label: t.email,
              hint: 'name@example.com',
              icon: Icons.mail_outline,
              ltr: true,
              controller: email,
              validator: (v) => validateEmail(context, v),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: t.password,
              hint: '••••••••',
              icon: Icons.lock_outline,
              ltr: true,
              password: true,
              controller: password,
              validator: (v) => validatePassword(context, v),
            ),
            const SizedBox(height: 4),
            Text(t.passwordRule, style: AppText.caption),
            const SizedBox(height: 16),
            AppTextField(
              label: t.confirmPassword,
              hint: '••••••••',
              icon: Icons.lock_outline,
              ltr: true,
              password: true,
              validator: (v) => v != password.text ? t.passwordsDontMatch : null,
            ),
            CheckboxListTile(
              value: agreed,
              onChanged: (v) => setState(() => agreed = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.teal,
              title: Text(t.registerPrivacy, style: AppText.body),
            ),
            const SizedBox(height: 8),
            AppButton(text: t.createAccountButton, loading: loading, onPressed: agreed ? register : null),
            TextButton(
              onPressed: () => context.go(Routes.login),
              child: Text(t.haveAccount, style: AppText.bodyStrong.copyWith(color: AppColors.teal)),
            ),
          ],
        ),
      ),
    );
  }
}
