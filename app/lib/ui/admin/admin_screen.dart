import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/admin_service.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/admin/admin_view_model.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/state_message.dart';

/// «طلبات المدرّسين» (ADR-0035): pending first, oldest first; approve in one
/// tap, reject with an optional short note the teacher will read.
class AdminScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final state = ref.watch(adminViewModelProvider);
    return Scaffold(
      appBar: PapoTopBar(title: l.adminTitle, onBack: () => context.pop()),
      body: switch (state) {
        AsyncData(:final value) when value.isEmpty => StateMessage(
          message: l.adminEmpty,
          actionLabel: l.adminCancel,
          onAction: () => context.pop(),
        ),
        AsyncData(:final value) => ListView.separated(
          padding: EdgeInsetsDirectional.all(m.space4),
          itemCount: value.length,
          separatorBuilder: (_, _) => SizedBox(height: m.space3),
          itemBuilder: (context, i) => _ApplicationCard(app: value[i]),
        ),
        AsyncError(:final error) => StateMessage(
          message: switch (error) {
            AdminLoadError(failure: PermissionDeniedFailure()) => l.adminOnly,
            AdminLoadError(:final failure) => failureMessage(l, failure),
            _ => l.failureUnexpected,
          },
          actionLabel: l.adminCancel,
          onAction: () => context.pop(),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  const new({required this.app});
  final TeacherApplicationView app;

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref, {
    required bool approve,
  }) async {
    final l = AppLocalizations.of(context);
    var note = '';
    if (!approve) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.adminRejectTitle(app.name)),
          content: TextField(
            controller: controller,
            maxLength: 200,
            decoration: InputDecoration(labelText: l.adminRejectNote),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l.adminCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.adminReject),
            ),
          ],
        ),
      );
      note = controller.text.trim();
      controller.dispose();
      if (!(ok ?? false)) return;
    }
    final r = await ref
        .read(adminViewModelProvider.notifier)
        .decide(app.userId, approve: approve, note: note);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          Ok() when approve => l.adminApprovedSnack(app.name),
          Ok() => l.adminRejectedSnack(app.name),
          Err(:final failure) => failureMessage(l, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final (label, bg, fg) = switch (app.status) {
      TeacherStatus.approved => (
        l.adminApproved,
        c.correctSurface,
        c.correctInk,
      ),
      TeacherStatus.rejected => (l.adminRejected, c.wrongSurface, c.wrongInk),
      _ => (l.adminPending, c.rewardSoft, c.rewardDeep),
    };
    return PapoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(app.name, style: text.titleMedium)),
              PapoTag(label: label, background: bg, foreground: fg),
            ],
          ),
          SizedBox(height: m.space1),
          Text(
            '${app.levels} · ${app.kinds} · '
            '${DateFormat.yMMMd('ar').format(app.appliedAt)}',
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          Text(l.adminCert(app.certificate), style: text.bodyMedium),
          if (app.status == TeacherStatus.pending) ...[
            SizedBox(height: m.space3),
            Row(
              children: [
                Expanded(
                  child: PapoButton(
                    label: l.adminApprove,
                    tone: PapoButtonTone.correct,
                    onPressed: () => _decide(context, ref, approve: true),
                  ),
                ),
                SizedBox(width: m.space2),
                Expanded(
                  child: PapoButton(
                    label: l.adminReject,
                    tone: PapoButtonTone.quiet,
                    onPressed: () => _decide(context, ref, approve: false),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
