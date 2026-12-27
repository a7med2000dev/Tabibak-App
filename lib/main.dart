import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/firebase_setup.dart';
import 'core/l10n.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/session.dart';
import 'core/theme/app_theme.dart';
import 'data/drafts.dart';
import 'data/repositories/auth_repository.dart';
import 'l10n/app_localizations.dart';
import 'shared/widgets/common_widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupFirebase();

  final session = Session(AuthRepository());
  await session.loadSettings();
  final router = createRouter(session);

  DraftSender.instance.start();

  runApp(
    ProviderScope(
      overrides: [sessionProvider.overrideWithValue(session)],
      child: TabibakApp(router: router),
    ),
  );
}

class TabibakApp extends StatelessWidget {
  final dynamic router;

  const TabibakApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      theme: AppTheme.light(),
      routerConfig: router,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => _OfflineWrapper(child: child ?? const SizedBox()),
    );
  }
}

// Shows the offline banner on top of every screen when there is no internet.
class _OfflineWrapper extends ConsumerWidget {
  final Widget child;

  const _OfflineWrapper({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    return Column(
      children: [
        if (!online)
          Material(
            child: SafeArea(bottom: false, child: OfflineBanner(text: context.t.offlineBanner)),
          ),
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: !online, child: child),
        ),
      ],
    );
  }
}
