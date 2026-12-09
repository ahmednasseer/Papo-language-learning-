import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';

/// "إنت مدرّس؟" (P13): teachers as partners, not competitors («منافسنا السنتر
/// ومعهد Goethe»,
/// «النمو من غير إعلانات»). Apply in 3 steps. Teachers see the text of
/// learners' mistakes
/// only, never their voice («الصوت من غير بصمة»).
final FutureProvider<Result<TeacherDashboard>> _dashboardProvider =
    FutureProvider.autoDispose<Result<TeacherDashboard>>(
      (ref) => ref.watch(liveServiceProvider).dashboard(),
    );

class TeacherScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends ConsumerState<TeacherScreen> {
  final _name = TextEditingController();
  final _cert = TextEditingController();
  String _levels = 'A1–A2';
  String _kinds = 'كلام';
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _cert.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final l = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty || _cert.text.trim().isEmpty) {
      setState(() => _message = l.teacherFillAll);
      return;
    }
    setState(() => _busy = true);
    final r = await ref
        .read(liveServiceProvider)
        .applyAsTeacher(
          name: _name.text.trim(),
          levels: _levels,
          kinds: _kinds,
          certificate: _cert.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = switch (r) {
        Ok() => l.teacherSent,
        Err(:final failure) => failureMessage(l, failure),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PapoTopBar(title: l.teacherTitle, onBack: () => context.pop()),
      body: ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          if (ref.watch(_dashboardProvider).value case Ok(value: final d)) ...[
            SectionTitle(l.teacherBoard),
            PapoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.nextClassTitleAr, style: text.titleMedium),
                  Text(l.liveSeats(d.nextClassSeats, 6), style: text.bodySmall),
                  SizedBox(height: m.space2),
                  Text(
                    l.teacherSuggestion(d.suggestionAr),
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            SizedBox(height: m.space3),
            SectionTitle(l.teacherRecurring),
            Text(
              l.teacherPrivacy,
              style: text.bodySmall?.copyWith(color: c.inkMuted),
            ),
            for (final (mistake, count) in d.recurringMistakes)
              ListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                title: Text('\u2068$mistake\u2069'),
                trailing: Text('$count'),
              ),
            Text(
              l.teacherToReview(d.correctionsToReview),
              style: text.bodyMedium,
            ),
            const Divider(),
          ],
          Text(l.teacherHeadline, style: text.headlineSmall),
          SizedBox(height: m.space2),
          Text(l.teacherPitch, style: text.bodyLarge),
          SizedBox(height: m.space3),
          Wrap(
            spacing: m.space2,
            runSpacing: m.space2,
            children: [
              PapoTag(
                label: l.teacherFact6,
                background: c.brandSoft,
                foreground: c.brandDeep,
              ),
              PapoTag(
                label: l.teacherFact45,
                background: c.brandSoft,
                foreground: c.brandDeep,
              ),
              PapoTag(
                label: l.teacherFactBoard,
                background: c.brandSoft,
                foreground: c.brandDeep,
              ),
            ],
          ),
          SizedBox(height: m.space4),
          SectionTitle(l.teacherApply),
          SizedBox(height: m.space2),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.teacherName),
          ),
          SizedBox(height: m.space2),
          DropdownButtonFormField<String>(
            icon: const PapoIcon(PapoIcons.chevronDown),
            initialValue: _levels,
            decoration: InputDecoration(labelText: l.teacherLevels),
            items: [
              for (final v in const ['A1–A2', 'B1–B2', 'A1–B2'])
                DropdownMenuItem(value: v, child: Text(v)),
            ],
            onChanged: (v) => setState(() => _levels = v ?? _levels),
          ),
          SizedBox(height: m.space2),
          DropdownButtonFormField<String>(
            icon: const PapoIcon(PapoIcons.chevronDown),
            initialValue: _kinds,
            decoration: InputDecoration(labelText: l.teacherKinds),
            items: [
              DropdownMenuItem(
                value: 'كلام',
                child: Text(l.teacherKindSpeaking),
              ),
              DropdownMenuItem(
                value: 'Goethe',
                child: Text(l.teacherKindGoethe),
              ),
              DropdownMenuItem(
                value: 'نطق',
                child: Text(l.teacherKindPronunciation),
              ),
            ],
            onChanged: (v) => setState(() => _kinds = v ?? _kinds),
          ),
          SizedBox(height: m.space2),
          TextField(
            controller: _cert,
            decoration: InputDecoration(labelText: l.teacherCert),
          ),
          SizedBox(height: m.space2),
          Text(
            l.teacherAfter,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          PapoButton(label: l.teacherSubmit, onPressed: _busy ? null : _apply),
          if (_message case final msg?) ...[
            SizedBox(height: m.space2),
            Semantics(
              liveRegion: true,
              child: Text(msg, style: text.bodyMedium),
            ),
          ],
          SizedBox(height: m.space5),
          SectionTitle(l.teacherReviewTitle),
          Text(l.teacherReviewBody, style: text.bodyMedium),
          SizedBox(height: m.space2),
          Text(
            l.teacherPrivacy,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}
