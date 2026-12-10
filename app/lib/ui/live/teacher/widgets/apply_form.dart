import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/core/result.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/live/teacher/teacher_view_model.dart';

/// P13: the pitch and the application in 3 steps. After a rejection the
/// Papo team's note is on top and the teacher can apply again.
class ApplyForm extends ConsumerStatefulWidget {
  const new({this.rejectedNote, super.key});

  /// Set after a rejection (may be empty).
  final String? rejectedNote;

  @override
  ConsumerState<ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends ConsumerState<ApplyForm> {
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
        .read(teacherViewModelProvider.notifier)
        .apply(
          name: _name.text.trim(),
          levels: _levels,
          kinds: _kinds,
          certificate: _cert.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = switch (r) {
        Ok() => null,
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
    final note = widget.rejectedNote;
    return ListView(
      padding: EdgeInsetsDirectional.all(m.space4),
      children: [
        if (note != null) ...[
          PapoCard(
            color: c.wrongSurface,
            borderColor: c.wrongAccent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.teacherRejectedTitle,
                  style: text.titleMedium?.copyWith(color: c.wrongInk),
                ),
                if (note.isNotEmpty) ...[
                  SizedBox(height: m.space1),
                  Text(
                    l.teacherRejectedNote(note),
                    style: text.bodyMedium?.copyWith(color: c.wrongInk),
                  ),
                ],
                SizedBox(height: m.space1),
                Text(
                  l.teacherRejectedAgain,
                  style: text.bodyMedium?.copyWith(color: c.wrongInk),
                ),
              ],
            ),
          ),
          SizedBox(height: m.space4),
        ],
        Text(l.teacherHeadline, style: text.headlineSmall),
        SizedBox(height: m.space2),
        Text(l.teacherPitch, style: text.bodyLarge),
        SizedBox(height: m.space3),
        Wrap(
          spacing: m.space2,
          runSpacing: m.space2,
          children: [
            for (final fact in [
              l.teacherFact6,
              l.teacherFact45,
              l.teacherFactBoard,
            ])
              PapoTag(
                label: fact,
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
            DropdownMenuItem(value: 'كلام', child: Text(l.teacherKindSpeaking)),
            DropdownMenuItem(value: 'Goethe', child: Text(l.teacherKindGoethe)),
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
          Semantics(liveRegion: true, child: Text(msg, style: text.bodyMedium)),
        ],
        SizedBox(height: m.space4),
        Text(
          l.teacherPrivacy,
          style: text.bodySmall?.copyWith(color: c.inkMuted),
        ),
      ],
    );
  }
}
