import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/common_widgets.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final session = ref.read(sessionProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const IconCircle(icon: Icons.local_hospital_outlined, color: AppColors.teal, background: AppColors.tealSoft, size: 220),
              const SizedBox(height: 24),
              Text(t.onboardingTitle, style: AppText.brand, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(t.onboardingText, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
              const Spacer(),
              AppButton(
                text: t.next,
                onPressed: () async {
                  await session.markOnboardingSeen();
                  if (context.mounted) context.go(Routes.limits);
                },
              ),
              const SizedBox(height: 8),
              AppButton(
                text: t.skip,
                type: ButtonType.ghost,
                onPressed: () async {
                  await session.markOnboardingSeen();
                  if (context.mounted) context.go(Routes.login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
