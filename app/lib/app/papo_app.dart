import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/app/router.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/launch_peek.dart';

class PapoApp extends ConsumerStatefulWidget {
  const new({this.router, super.key});

  /// Tests pass their own router to start on any screen.
  final GoRouter? router;

  @override
  ConsumerState<PapoApp> createState() => _PapoAppState();
}

class _PapoAppState extends ConsumerState<PapoApp> {
  late final GoRouter _router =
      widget.router ??
      buildRouter(
        onboardingDone: () =>
            ref.read(settingsControllerProvider).value?.onboardingDone ?? true,
        signedIn: () => ref.read(authServiceProvider).currentUser != null,
      );

  StreamSubscription<Object?>? _authChanges;

  @override
  void initState() {
    super.initState();
    ref.read(loggerProvider).info('start');
    // Signing in or out moves between the sign-in gate and the app
    // (ADR-0032).
    _authChanges = ref
        .read(authServiceProvider)
        .changes
        .listen((_) => _router.refresh());
    // «أول شاشة من الكاش»: non-UI work waits until after the first frame.
    // «مواعيد المزامنة»: sync when the app opens; offline simply leaves events
    // queued.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ref.read(outboxSyncerProvider).run());
      // ADR-0009: store purchases (also unfinished ones from an earlier
      // run) are credited by the server, then finished.
      ref
          .read(gemShopRepositoryProvider)
          .start(
            adult: () =>
                ref.read(profileControllerProvider).value?.adultConfirmed ??
                false,
          );
    });
  }

  @override
  void dispose() {
    unawaited(_authChanges?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Re-check the onboarding redirect once settings are loaded.
    ref.listen(settingsControllerProvider, (prev, next) {
      if (prev?.value?.onboardingDone != next.value?.onboardingDone) {
        _router.refresh();
      }
    });
    final settings = ref.watch(settingsControllerProvider).value;
    final spacing = settings?.extraSpacing ?? false;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildPapoTheme(extraSpacing: spacing),
      darkTheme: buildPapoTheme(
        extraSpacing: spacing,
        brightness: Brightness.dark,
      ),
      themeMode: (settings?.darkMode ?? false)
          ? ThemeMode.dark
          : ThemeMode.light,
      // «النصوص من ARB», «اتجاه الواجهة»: Arabic, right-to-left, from the first
      // frame.
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // The app-open hello: Papo peeks up once per cold start.
      builder: (context, child) => LaunchPeek(child: child!),
      routerConfig: _router,
    );
  }
}
