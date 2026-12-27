import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/status_chip.dart';
import '../patient/patient_profile_screen.dart';

class MessageScreen extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String message;
  final Widget? extra;
  final String button1;
  final String button2;
  final VoidCallback? onButton1;
  final VoidCallback? onButton2;

  const MessageScreen({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.message,
    required this.button1,
    required this.button2,
    this.extra,
    this.onButton1,
    this.onButton2,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconCircle(icon: icon, color: color, background: background),
              const SizedBox(height: 16),
              Text(title, style: AppText.brand, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(message, style: AppText.body.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
              if (extra != null) const SizedBox(height: 12),
              ?extra,
              const SizedBox(height: 24),
              AppButton(text: button1, type: ButtonType.secondary, onPressed: onButton1 ?? () {}),
              const SizedBox(height: 8),
              AppButton(text: button2, type: ButtonType.ghost, onPressed: onButton2 ?? () {}),
            ],
          ),
        ),
      ),
    );
  }
}

// FR-21: a doctor waiting for the clinic admin to verify the account.
class PendingAccountScreen extends ConsumerWidget {
  const PendingAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return MessageScreen(
      icon: Icons.access_time,
      color: AppColors.warning,
      background: AppColors.warningSoft,
      title: t.pendingTitle,
      message: t.pendingText,
      extra: StatusChip(text: t.statusPendingVerification, color: ChipColor.amber),
      button1: t.contactClinic,
      button2: t.logout,
      onButton1: () => launchUrl(Uri.parse('tel:082861234')),
      onButton2: () => logout(ref),
    );
  }
}

// FR-21: a suspended account.
class SuspendedAccountScreen extends ConsumerWidget {
  const SuspendedAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return MessageScreen(
      icon: Icons.lock_outline,
      color: AppColors.error,
      background: AppColors.errorSoft,
      title: t.suspendedTitle,
      message: t.suspendedText,
      extra: StatusChip(text: t.statusSuspended, color: ChipColor.red),
      button1: t.contactClinic,
      button2: t.logout,
      onButton1: () => launchUrl(Uri.parse('tel:082861234')),
      onButton2: () => logout(ref),
    );
  }
}
