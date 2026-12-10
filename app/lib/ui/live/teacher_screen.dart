import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/live/teacher/teacher_view_model.dart';
import 'package:papo/ui/live/teacher/widgets/apply_form.dart';
import 'package:papo/ui/live/teacher/widgets/teacher_dashboard.dart';
import 'package:papo/ui/live/teacher/widgets/teacher_pending.dart';

/// "إنت مدرّس؟" (P13): teachers as partners, not competitors («منافسنا السنتر
/// ومعهد Goethe», «النمو من غير إعلانات»). One screen for the whole teacher
/// journey («مفيش مسار مقطوع»): apply, wait for approval, then the
/// dashboard with the teacher's classes. Teachers see the text of learners'
/// mistakes only, never their voice («الصوت من غير بصمة»).
class TeacherScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(teacherViewModelProvider);
    final vm = ref.read(teacherViewModelProvider.notifier);
    return Scaffold(
      appBar: PapoTopBar(title: l.teacherTitle, onBack: () => context.pop()),
      body: switch (state) {
        AsyncData(:final value) => switch (value.status) {
          TeacherStatus.none || TeacherStatus.rejected => ApplyForm(
            rejectedNote: value.status == TeacherStatus.rejected
                ? value.note
                : null,
          ),
          TeacherStatus.pending => TeacherPending(
            name: value.name,
            onRefresh: vm.refresh,
          ),
          TeacherStatus.approved => TeacherDashboardView(state: value),
        },
        AsyncError(:final error) => _Unavailable(
          failure: error is TeacherLoadError
              ? error.failure
              : const UnexpectedFailure(),
          onRetry: vm.refresh,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// No backend in this build, or no network: say which, and what to do.
class _Unavailable extends StatelessWidget {
  const new({required this.failure, required this.onRetry});
  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space5),
      children: [
        Center(child: IconTile(PapoIcons.teacher, size: m.iconTile * 1.5)),
        SizedBox(height: m.space4),
        Semantics(
          header: true,
          child: Text(
            failure is NotSetUpFailure
                ? l.teacherNotSetUpTitle
                : l.liveUnavailableOtherTitle,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: m.space2),
        Text(
          failureMessage(l, failure),
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: m.space2),
        Text(l.teacherPitch, style: text.bodyMedium),
        SizedBox(height: m.space5),
        if (failure is! NotSetUpFailure)
          PapoButton(label: l.liveTryAgain, onPressed: onRetry),
        TextButton(
          onPressed: () => context.go('/live'),
          child: Text(l.liveBackToClasses),
        ),
      ],
    );
  }
}
