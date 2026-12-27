import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/common_widgets.dart';

class ServiceLimitsScreen extends StatelessWidget {
  const ServiceLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final points = [
      [Icons.warning_amber_rounded, t.limitsPoint1],
      [Icons.medical_services_outlined, t.limitsPoint2],
      [Icons.calendar_today_outlined, t.limitsPoint3],
      [Icons.lock_outline, t.limitsPoint4],
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const IconCircle(icon: Icons.info_outline, color: AppColors.warning, background: AppColors.warningSoft, size: 80),
              const SizedBox(height: 16),
              Text(t.limitsTitle, style: AppText.brand),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    for (final p in points)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(p[0] as IconData, color: AppColors.teal, size: 20),
                            const SizedBox(width: 10),
                            Expanded(child: Text(p[1] as String, style: AppText.body)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: t.agree,
                onPressed: () => context.canPop() ? context.pop() : context.go(Routes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
