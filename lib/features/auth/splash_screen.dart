import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

// Shown while the app checks the signed-in user. The router moves on by itself.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: AppColors.teal,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
              child: const Icon(Icons.medical_services_outlined, color: AppColors.teal, size: 48),
            ),
            const SizedBox(height: 16),
            Text(t.appName, style: AppText.brand.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text(t.appTagline, style: AppText.body.copyWith(color: Colors.white70)),
            const SizedBox(height: 32),
            const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)),
          ],
        ),
      ),
    );
  }
}
