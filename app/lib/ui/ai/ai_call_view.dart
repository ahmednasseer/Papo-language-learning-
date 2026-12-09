import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/ai/ai_chat_view_model.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/haptics.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// Papo AI as a call with a friend (P9-AiVoice, «Papo صاحبك مش أداة»,
/// ADR-0023): Papo in the middle with a face for every feeling, his line as a
/// caption (Arabic on «ترجم»), the learner's line under it, then «أبطأ»،
/// «تاني»، «ترجم»، «ساعدني» («سرعة كلام Papo AI»), and one big talk button
/// («إجراء رئيسي واحد»). Mistakes wait for the end and are reviewed together,
/// hint first («Papo AI ما بيقاطعش», «تلميح قبل الإجابة»). Every Papo line can
/// be reported («مسح الحساب», «أمان Papo AI لكل الأعمار»).
class AiCallView extends ConsumerStatefulWidget {
  const new({required this.state, super.key});

  final AiChatState state;

  @override
  ConsumerState<AiCallView> createState() => _AiCallViewState();
}

class _AiCallViewState extends ConsumerState<AiCallView> {
  final TextEditingController _typed = TextEditingController();
  bool _keyboard = false;
  bool _arabic = false;
  bool _slow = false;
  bool _speaking = false;
  int _spokenCount = 0;

  AiChatState get s => widget.state;

  @override
  void didUpdateWidget(AiCallView old) {
    super.didUpdateWidget(old);
    final papo = _papoLines;
    if (papo.length > _spokenCount) {
      _spokenCount = papo.length;
      unawaited(_say(papo.last));
    }
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  List<ChatEntry> get _papoLines => [
    for (final e in s.entries)
      if (!e.fromLearner && !e.failed) e,
  ];

  /// Plays Papo's voice when the server sent one.
  Future<void> _say(ChatEntry e) async {
    final url = e.audioUrl;
    if (url == null) return;
    setState(() => _speaking = true);
    await ref.read(audioServiceProvider).playUrl(url, slow: _slow);
    if (mounted) setState(() => _speaking = false);
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final vm = ref.read(aiChatViewModelProvider.notifier);
    final recording = vm.recording;
    final lastPapo = _papoLines.isEmpty ? null : _papoLines.last;
    final lastLearner = s.entries.lastWhere(
      (e) => e.fromLearner,
      orElse: () => const ChatEntry(fromLearner: true, textDe: ''),
    );
    final mood = recording
        ? PapoMood.listen
        : s.sending
        ? PapoMood.think
        : lastPapo?.mood ?? (s.entries.isEmpty ? PapoMood.wave : PapoMood.idle);
    final phase = recording
        ? l.aiPhaseRec
        : s.sending
        ? l.aiPhaseThink
        : _speaking
        ? l.aiPhasePapo
        : l.aiPhaseYou;
    final corrections = [
      for (final e in s.entries)
        for (final x in e.corrections) x,
    ];
    final busy = s.sending;

    // Papo takes about a quarter of the screen; at large text the whole call
    // scrolls instead of clipping («اختبار RTL بتكبير 2»).
    final papoSize = (MediaQuery.sizeOf(context).height * 0.24).clamp(
      m.nodeSizeCurrent * 1.4,
      m.nodeSizeCurrent * 2.4,
    );
    return ColoredBox(
      color: c.brandSoft,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Header: what Papo remembers · name and phase · the transcript.
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                m.space4,
                m.space3,
                m.space4,
                0,
              ),
              child: Row(
                children: [
                  _RoundButton(
                    icon: PapoIcons.memory,
                    label: l.aiMemoryTitle,
                    onTap: () => _memory(context),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      liveRegion: true,
                      child: Column(
                        children: [
                          Text(
                            'Papo',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            l.aiCallSub(phase),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _RoundButton(
                    icon: PapoIcons.transcript,
                    label: l.aiTranscriptTitle,
                    onTap: () => _transcript(context),
                  ),
                ],
              ),
            ),
            // Papo with his halo; it breathes while he talks or listens.
            Padding(
              padding: EdgeInsetsDirectional.symmetric(vertical: m.space3),
              child: _Halo(
                size: papoSize * 1.3,
                active: recording || _speaking,
                child: PapoMascot(
                  size: papoSize,
                  mood: mood,
                  talking: _speaking,
                  semanticLabel: l.papoName,
                ),
              ),
            ),
            // Captions.
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: m.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Caption(
                    de: lastPapo?.textDe ?? l.aiGreetingDe,
                    ar: lastPapo?.textAr ?? l.aiGreetingAr,
                    showAr: _arabic,
                    onReport: lastPapo == null
                        ? null
                        : () => _report(context, lastPapo),
                  ),
                  if (lastLearner.textDe.isNotEmpty) ...[
                    SizedBox(height: m.space2),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _LearnerLine(text: lastLearner.textDe),
                    ),
                  ],
                  if (s.failure case final f?) ...[
                    SizedBox(height: m.space2),
                    Text(
                      failureMessage(l, f),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: c.wrongInk),
                    ),
                  ],
                ],
              ),
            ),
            if (corrections.isNotEmpty)
              Padding(
                padding: EdgeInsetsDirectional.only(top: m.space2),
                child: ActionChip(
                  avatar: PapoIcon(PapoIcons.replay, color: c.rewardDeep),
                  label: Text(l.aiReviewChip(corrections.length)),
                  backgroundColor: c.rewardSoft,
                  side: BorderSide.none,
                  labelStyle: TextStyle(
                    color: c.rewardDeep,
                    fontWeight: FontWeight.w700,
                  ),
                  onPressed: () => _review(context, corrections),
                ),
              ),
            if (_keyboard)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  m.space4,
                  m.space2,
                  m.space4,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _typed,
                        textDirection: TextDirection.ltr,
                        enabled: !busy,
                        decoration: InputDecoration(
                          hintText: 'Schreib Papo…',
                          hintTextDirection: TextDirection.ltr,
                          filled: true,
                          fillColor: c.card,
                        ),
                        onSubmitted: (_) => _sendTyped(),
                      ),
                    ),
                    SizedBox(width: m.space2),
                    IconButton.filled(
                      tooltip: l.chatSend,
                      onPressed: busy ? null : _sendTyped,
                      icon: const PapoIcon(PapoIcons.send),
                    ),
                  ],
                ),
              ),
            // Learning controls.
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                m.space3,
                m.space3,
                m.space3,
                m.space1,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: m.space2,
                runSpacing: m.space2,
                children: [
                  _Control(
                    icon: PapoIcons.slow,
                    label: l.aiSlower,
                    on: _slow,
                    onTap: () {
                      setState(() => _slow = !_slow);
                      _toast(_slow ? l.aiSlowOn : l.aiSlowOff);
                    },
                  ),
                  _Control(
                    icon: PapoIcons.replay,
                    label: l.aiAgain,
                    onTap: lastPapo?.audioUrl == null
                        ? null
                        : () => unawaited(_say(lastPapo!)),
                  ),
                  _Control(
                    icon: PapoIcons.translate,
                    label: l.aiTranslate,
                    on: _arabic,
                    onTap: () => setState(() => _arabic = !_arabic),
                  ),
                  _Control(
                    icon: PapoIcons.help,
                    label: l.aiHelp,
                    onTap: () => _toast(l.aiHelpHint),
                  ),
                ],
              ),
            ),
            // Keyboard · talk · mute.
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                m.space4,
                m.space1,
                m.space4,
                m.space4,
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: m.space5,
                runSpacing: m.space3,
                children: [
                  _RoundButton(
                    icon: PapoIcons.keyboard,
                    label: l.aiKeyboard,
                    big: true,
                    on: _keyboard,
                    onTap: () => setState(() => _keyboard = !_keyboard),
                  ),
                  _TalkButton(
                    recording: recording,
                    enabled: !busy,
                    label: recording ? l.aiTalkDone : l.aiTalk,
                    hint: busy
                        ? l.aiTalkWait
                        : recording
                        ? l.aiTalkStop
                        : l.aiTalkTap,
                    onTap: () {
                      PapoHaptics.select();
                      unawaited(vm.toggleVoice());
                    },
                  ),
                  _RoundButton(
                    icon: ref.read(audioServiceProvider).muted
                        ? PapoIcons.volumeOff
                        : PapoIcons.speaker,
                    label: ref.read(audioServiceProvider).muted
                        ? l.aiUnmute
                        : l.aiMute,
                    big: true,
                    on: ref.read(audioServiceProvider).muted,
                    onTap: () => setState(() {
                      final audio = ref.read(audioServiceProvider);
                      audio.muted = !audio.muted;
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendTyped() async {
    final text = _typed.text;
    if (text.trim().isEmpty) return;
    _typed.clear();
    await ref.read(aiChatViewModelProvider.notifier).send(text);
  }

  Future<void> _report(BuildContext context, ChatEntry e) async {
    final l = AppLocalizations.of(context);
    await ref
        .read(aiChatViewModelProvider.notifier)
        .report(e, wrongCorrection: false);
    if (mounted) _toast(l.chatReport);
  }

  Future<void> _memory(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final m = context.metrics;
    final c = context.colors;
    Widget row(String label, Widget value) => Container(
      margin: EdgeInsetsDirectional.only(bottom: m.space2),
      padding: EdgeInsetsDirectional.all(m.space3),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(m.radiusCard),
      ),
      child: Row(
        children: [
          Text(label, style: text.titleSmall),
          SizedBox(width: m.space3),
          Expanded(child: value),
        ],
      ),
    );
    return showPapoSheet<void>(
      context,
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.aiMemoryTitle, style: text.titleLarge),
          Text(
            l.aiMemoryBody,
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          row(l.aiMemoryLevelLabel, Text(s.level, style: text.bodyLarge)),
          row(
            l.aiMemoryTripsLabel,
            s.memoryMistakes.isEmpty
                ? Text(l.aiMemoryNothing, style: text.bodyLarge)
                : GermanText(
                    s.memoryMistakes.map((e) => e.correctAnswer).join(' · '),
                    style: text.bodyLarge,
                  ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.aiOk),
          ),
        ],
      ),
    );
  }

  Future<void> _transcript(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final m = context.metrics;
    final c = context.colors;
    return showPapoSheet<void>(
      context,
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.aiTranscriptTitle, style: text.titleLarge),
          Text(
            l.aiTranscriptNote,
            style: text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space3),
          for (final e in s.entries)
            Align(
              alignment: e.fromLearner
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                margin: EdgeInsetsDirectional.only(bottom: m.space2),
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: m.space3,
                  vertical: m.space2,
                ),
                decoration: BoxDecoration(
                  color: e.fromLearner ? c.brandSoft : c.background,
                  borderRadius: BorderRadius.circular(m.radiusCard),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GermanText(e.textDe, style: text.bodyLarge),
                    if (!e.fromLearner)
                      TextButton(
                        onPressed: () => _report(context, e),
                        child: Text(l.chatReport),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _review(BuildContext context, List<AiCorrection> list) =>
      showPapoSheet<void>(context, builder: (_) => _ReviewSheet(list: list));
}

/// The halo behind Papo: still, or breathing slowly while someone talks.
/// With "reduce motion" it stays still («مدد الحركة»).
class _Halo extends StatefulWidget {
  const new({required this.size, required this.active, required this.child});

  final double size;
  final bool active;
  final Widget child;

  @override
  State<_Halo> createState() => _HaloState();
}

class _HaloState extends State<_Halo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didUpdateWidget(_Halo old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.active && !context.motion.reduced) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c
        ..stop()
        ..value = 0.5;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = widget.size;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) => Transform.scale(
              scale: 0.96 + 0.08 * _c.value,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: c.brandRing.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const new({
    required this.de,
    required this.ar,
    required this.showAr,
    this.onReport,
  });

  final String de;
  final String ar;
  final bool showAr;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      onLongPress: onReport,
      child: PapoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GermanText(
              de,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            if (showAr && ar.isNotEmpty) ...[
              SizedBox(height: m.space1),
              Text(ar, style: text.bodyMedium?.copyWith(color: c.inkMuted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _LearnerLine extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.85,
      ),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: m.space3,
        vertical: m.space2,
      ),
      decoration: BoxDecoration(
        color: c.brand,
        borderRadius: BorderRadius.circular(m.radiusLarge),
      ),
      child: GermanText(
        text,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: c.onBrand),
      ),
    );
  }
}

/// A round 52dp control with its label under it (P9: أبطأ، تاني، ترجم،
/// ساعدني). On = dark fill.
class _Control extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on = false,
  });

  final PapoIconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      toggled: on,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: m.minTouch + m.space2),
          child: Column(
            children: [
              Container(
                width: m.minTouch + 4,
                height: m.minTouch + 4,
                decoration: BoxDecoration(
                  color: on ? c.inverse : c.card,
                  shape: BoxShape.circle,
                  boxShadow: c.shadow(PapoElevation.floating),
                ),
                alignment: Alignment.center,
                child: PapoIcon(
                  icon,
                  color: on
                      ? c.onInverse
                      : enabled
                      ? c.ink
                      : c.lockedInk,
                ),
              ),
              SizedBox(height: m.space1),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.big = false,
    this.on = false,
  });

  final PapoIconData icon;
  final String label;
  final VoidCallback onTap;
  final bool big;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final size = big ? m.minTouch + m.space5 : m.minTouch;
    return Semantics(
      button: true,
      toggled: big ? on : null,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: on ? c.inverse : c.card,
            shape: BoxShape.circle,
            boxShadow: c.shadow(PapoElevation.floating),
          ),
          alignment: Alignment.center,
          child: PapoIcon(icon, color: on ? c.onInverse : c.ink),
        ),
      ),
    );
  }
}

/// The big 84dp talk button: brand, green while recording, with the hint
/// under it.
class _TalkButton extends StatelessWidget {
  const new({
    required this.recording,
    required this.enabled,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final bool recording;
  final bool enabled;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final motion = context.motion;
    final face = !enabled
        ? c.brandRing
        : recording
        ? c.correctAccent
        : c.brand;
    final edge = recording ? c.correctInk : c.brandDeep;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            child: AnimatedContainer(
              duration: motion.select,
              width: m.nodeSizeCurrent,
              height: m.nodeSizeCurrent,
              decoration: BoxDecoration(
                color: face,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: edge, offset: Offset(0, m.nodeEdge - 1)),
                ],
              ),
              alignment: Alignment.center,
              child: PapoIcon(
                recording ? PapoIcons.stop : PapoIcons.mic,
                color: c.onBrand,
                size: m.iconLarge,
              ),
            ),
          ),
        ),
        SizedBox(height: m.space2),
        Text(
          hint,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: c.brandText),
        ),
      ],
    );
  }
}

/// «نراجعها سوا»: the mistakes of this call, hint first, the fix on tap
/// («تلميح قبل الإجابة», «نصحّح الغلط بس»).
class _ReviewSheet extends StatefulWidget {
  const new({required this.list});

  final List<AiCorrection> list;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final Set<int> _open = {};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.aiReviewTogether, style: text.titleLarge),
        Text(
          l.aiReviewHow,
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space3),
        for (final (i, x) in widget.list.indexed)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: m.space2),
            child: PapoCard(
              onTap: () => setState(
                () => _open.contains(i) ? _open.remove(i) : _open.add(i),
              ),
              semanticsLabel: _open.contains(i) ? x.fixed : x.original,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GermanText(
                    x.original,
                    style: text.bodyLarge?.copyWith(color: c.wrongInk),
                  ),
                  if (_open.contains(i)) ...[
                    GermanText(
                      x.fixed,
                      style: text.bodyLarge?.copyWith(
                        color: c.correctInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (x.ruleAr.isNotEmpty)
                      Text(x.ruleAr, style: text.bodySmall),
                  ] else
                    Text(
                      l.aiReviewReveal,
                      style: text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
                ],
              ),
            ),
          ),
        Text(
          '✓ ${l.aiReviewSaved}',
          style: text.bodyMedium?.copyWith(color: c.correctInk),
        ),
      ],
    );
  }
}
