import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// Sign in with Google or Facebook: no password to remember («دخول من غير
/// باسورد»). An account is required before the first lesson, and there is no
/// guest mode (ADR-0032). Apple shows on iOS only, where the App Store asks
/// for it next to Google and Facebook.
Future<void> showSignInSheet(BuildContext context, {bool returning = false}) =>
    showPapoSheet<void>(
      context,
      builder: (_) => _SignInPanel(returning: returning, inSheet: true),
    );

/// The gate the router opens for a learner without an account (ADR-0032).
class SignInScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(m.space5),
            child: const _SignInPanel(returning: false, inSheet: false),
          ),
        ),
      ),
    );
  }
}

class _SignInPanel extends ConsumerStatefulWidget {
  const new({required this.returning, required this.inSheet});

  final bool returning;
  final bool inSheet;

  @override
  ConsumerState<_SignInPanel> createState() => _SignInPanelState();
}

class _SignInPanelState extends ConsumerState<_SignInPanel> {
  bool _busy = false;
  String? _message;

  Future<void> _run(Future<Result<Object?>> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await action();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    switch (result) {
      case Ok():
        // A returning learner skips the onboarding questions.
        if (widget.returning) {
          await ref
              .read(settingsControllerProvider.notifier)
              .change((s) => s.copyWith(onboardingDone: true));
        }
        if (!mounted) return;
        if (widget.inSheet) Navigator.of(context).pop();
      // On the gate page the router moves on by itself.
      case Err(:final failure):
        setState(() {
          _busy = false;
          // Closing the Google or Facebook window is not an error.
          _message = failure is SignInFailure && failure.cancelled
              ? null
              : failureMessage(l, failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final auth = ref.watch(authServiceProvider);
    final title = widget.returning
        ? l.signInWelcomeBack
        : widget.inSheet
        ? l.signInSaveTitle
        : l.signInRequiredTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.headlineSmall,
            textAlign: widget.inSheet ? TextAlign.start : TextAlign.center,
          ),
        ),
        SizedBox(height: m.space1),
        Text(
          l.signInSaveBody,
          textAlign: widget.inSheet ? TextAlign.start : TextAlign.center,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space4),
        // Papo stands right over the buttons, so the account feels like
        // keeping a friend's notes, not a form («Papo صاحبك مش أداة»).
        _PapoOverButtons(big: !widget.inSheet),
        SizedBox(height: m.space3),
        if (!auth.available)
          PapoCard(
            color: c.brandSoft,
            borderColor: c.brandSoft,
            child: Text(l.signInUnavailable, style: text.bodyMedium),
          )
        else ...[
          PapoButton(
            label: l.signInGoogle,
            onPressed: _busy ? null : () => _run(auth.signInWithGoogle),
          ),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.signInFacebook,
            tone: PapoButtonTone.quiet,
            onPressed: _busy ? null : () => _run(auth.signInWithFacebook),
          ),
          if (Platform.isIOS || Platform.isMacOS) ...[
            SizedBox(height: m.space2),
            PapoButton(
              label: l.signInApple,
              tone: PapoButtonTone.quiet,
              onPressed: _busy ? null : () => _run(auth.signInWithApple),
            ),
          ],
        ],
        if (_message case final msg?) ...[
          SizedBox(height: m.space3),
          Semantics(
            liveRegion: true,
            child: Text(
              msg,
              style: text.bodyMedium?.copyWith(color: c.wrongInk),
            ),
          ),
        ],
        if (widget.inSheet) ...[
          SizedBox(height: m.space2),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.signInLater),
          ),
        ],
      ],
    );
  }
}

/// Papo with one line in a bubble, just above the sign-in buttons.
class _PapoOverButtons extends StatelessWidget {
  const new({required this.big});

  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final size = m.nodeSizeCurrent * (big ? 1.5 : 1.1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PapoMascot(size: size, mood: PapoMood.happy),
        SizedBox(width: m.space2),
        Expanded(
          child: Container(
            margin: EdgeInsetsDirectional.only(bottom: size * 0.35),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: m.space3,
              vertical: m.space2,
            ),
            decoration: BoxDecoration(
              color: c.card,
              border: Border.all(color: c.border, width: 2),
              borderRadius: BorderRadius.circular(m.radiusSmall),
            ),
            child: Text(
              l.signInPapoLine,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }
}
