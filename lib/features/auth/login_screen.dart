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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool agreed = false;
  bool loading = false;

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await ref.read(authRepoProvider).login(email.text, password.text);
      // The router opens the right home screen for the user's role.
    } catch (e) {
      if (mounted) showError(context, errorMessage(context, e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(20)),
                  child: const Icon(Icons.medical_services_outlined, color: Colors.white, size: 32),
                ),
              ),
              const SizedBox(height: 12),
              Text(t.loginTitle, style: AppText.brand),
              Text(t.loginSubtitle, style: AppText.body.copyWith(color: AppColors.textSecondary)),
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
              AppTextField(
                label: t.password,
                hint: '••••••••',
                icon: Icons.lock_outline,
                ltr: true,
                password: true,
                controller: password,
                validator: (v) => validateRequired(context, v),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => context.push(Routes.recovery),
                  child: Text(t.forgotPassword, style: AppText.bodyStrong.copyWith(color: AppColors.teal)),
                ),
              ),
              CheckboxListTile(
                value: agreed,
                onChanged: (v) => setState(() => agreed = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.teal,
                title: Text(t.loginPrivacy, style: AppText.body),
              ),
              const SizedBox(height: 8),
              AppButton(text: t.login, loading: loading, onPressed: agreed ? login : null),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(t.noAccount, style: AppText.body.copyWith(color: AppColors.textSecondary)),
                  TextButton(
                    onPressed: () => context.push(Routes.register),
                    child: Text(t.createAccount, style: AppText.bodyStrong.copyWith(color: AppColors.teal)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
