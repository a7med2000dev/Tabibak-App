import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'common_widgets.dart';

// Shows loading, error or the data of a provider value (NFR-19).
class AsyncView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final Widget? loading;
  final VoidCallback? onRetry;

  const AsyncView({super.key, required this.value, required this.builder, this.loading, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => loading ?? const LoadingList(),
      error: (e, _) => ErrorBox(onRetry: onRetry),
    );
  }
}

class LoadingList extends StatelessWidget {
  final int count;

  const LoadingList({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < count; i++)
          const Padding(padding: EdgeInsets.only(bottom: 12), child: SkeletonCard()),
      ],
    );
  }
}

class ErrorBox extends StatelessWidget {
  final VoidCallback? onRetry;

  const ErrorBox({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const IconCircle(icon: Icons.warning_amber_rounded, color: AppColors.error, background: AppColors.errorSoft, size: 64),
          const SizedBox(height: 12),
          Text(t.errorTitle, style: AppText.section, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(t.errorText, style: AppText.caption, textAlign: TextAlign.center),
          if (onRetry != null) TextButton(onPressed: onRetry, child: Text(t.retry)),
        ],
      ),
    );
  }
}

void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
