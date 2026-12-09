import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/core/widgets/svga/svga_view.dart';
import 'package:papo/ui/home/home_view_model.dart';
import 'package:papo/ui/shop/gem_packs_section.dart';

final FutureProvider<Result<List<LiveClass>>> liveClassesProvider =
    FutureProvider.autoDispose<Result<List<LiveClass>>>(
      (ref) => ref.watch(liveServiceProvider).classes(),
    );

final FutureProvider<Result<List<TeacherNote>>> _notesProvider =
    FutureProvider.autoDispose<Result<List<TeacherNote>>>(
      (ref) => ref.watch(liveServiceProvider).notesFromLastClass(),
    );

/// Tab 4 "لايف" (P10-Live): the class that is live now on top, prep and
/// after-class practice with Papo AI («Papo AI مساحة آمنة»), filters, and
/// class cards with the real seat count and the gem price («اللايف 6
/// بالكتير», «السعر ظاهر وثابت»). Open from day one; each class has its
/// price, and cancelling before it starts gives every gem back («الميزات
/// بالجواهر مش بالأيام»). The gem number is shown, not a door to the shop
/// («باب واحد لكل صفحة»).
class LiveScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final gems = ref.watch(homeViewModelProvider).value?.progress.gems ?? 0;
    final classes = ref.watch(liveClassesProvider);
    final notes = ref.watch(_notesProvider).value;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              m.space4,
              m.space4,
              m.space4,
              m.space2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(l.liveTitle, style: text.headlineSmall),
                      ),
                      Text(
                        l.liveSubtitle,
                        style: text.bodyMedium?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: l.gemsCount(gems),
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      PapoIcon(PapoIcons.gem, size: m.space5),
                      SizedBox(width: m.space1),
                      Text(
                        PapoNumbers.format(gems),
                        style: text.titleMedium?.copyWith(color: c.gemDeep),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (classes) {
              AsyncValue(value: Err(:final failure)) => ListView(
                padding: EdgeInsetsDirectional.all(m.space4),
                children: [
                  PapoCard(
                    color: c.brandSoft,
                    borderColor: c.brandSoft,
                    child: Text(
                      failureMessage(l, failure),
                      style: text.bodyMedium,
                    ),
                  ),
                  SizedBox(height: m.space4),
                  const _TeacherRow(),
                ],
              ),
              AsyncValue(value: Ok(value: final list)) => _Browse(
                classes: list,
                notes: notes,
                gems: gems,
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ],
      ),
    );
  }
}

enum _Filter { all, mine, a1, a2, b1, goethe, talk }

class _Browse extends ConsumerStatefulWidget {
  const new({required this.classes, required this.notes, required this.gems});

  final List<LiveClass> classes;
  final Result<List<TeacherNote>>? notes;
  final int gems;

  @override
  ConsumerState<_Browse> createState() => _BrowseState();
}

class _BrowseState extends ConsumerState<_Browse> {
  _Filter _filter = _Filter.all;

  bool _matches(LiveClass x) => switch (_filter) {
    _Filter.all => true,
    _Filter.mine => x.booked,
    _Filter.a1 => x.level == 'A1',
    _Filter.a2 => x.level == 'A2',
    _Filter.b1 => x.level == 'B1',
    _Filter.goethe => x.level.toLowerCase().contains('goethe'),
    _Filter.talk => x.kind == LiveKind.talk,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final live = widget.classes.where((x) => x.isLive(now)).firstOrNull;
    final rest = [
      for (final x in widget.classes)
        if (x != live && _matches(x)) x,
    ];
    final bookedSoon = widget.classes.any((x) => x.booked && !x.isLive(now));
    final notes = switch (widget.notes) {
      Ok(:final value) => value,
      _ => const <TeacherNote>[],
    };
    final mine = widget.classes.where((x) => x.booked).length;
    final chips = <(_Filter, String)>[
      (_Filter.all, l.liveTabAll),
      (_Filter.mine, l.liveFilterMine(mine)),
      (_Filter.a1, l.liveFilterLevel('A1')),
      (_Filter.a2, l.liveFilterLevel('A2')),
      (_Filter.b1, l.liveFilterLevel('B1')),
      (_Filter.goethe, l.liveFilterLevel('Goethe')),
      (_Filter.talk, l.liveFilterTalk),
    ];
    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        m.space4,
        m.space2,
        m.space4,
        m.space6,
      ),
      children: [
        if (live != null) ...[
          _LiveNowCard(item: live),
          SizedBox(height: m.space3),
        ],
        if (bookedSoon || live != null) ...[
          _PapoCard(
            title: l.livePrepTitle,
            body: l.livePrepBody,
            onTap: () => context.go('/ai'),
          ),
          SizedBox(height: m.space2),
        ],
        if (notes.isNotEmpty) ...[
          _PapoCard(
            title: l.liveAfterTitle,
            body: l.liveAfterClass(notes.length),
            onTap: () => context.go('/ai'),
          ),
          SizedBox(height: m.space2),
        ],
        SizedBox(height: m.space2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (f, label) in chips)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: m.space2),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text(label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: m.space3),
        if (rest.isEmpty)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: m.space4),
            child: Text(
              _filter == _Filter.mine
                  ? '${l.liveNoneBooked}\n${l.liveNoneBookedHint}'
                  : l.liveNoClasses,
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
          ),
        for (final x in rest) ...[
          _ClassCard(item: x, gems: widget.gems, all: widget.classes),
          SizedBox(height: m.space3),
        ],
        Text(
          l.liveGemsNote,
          style: text.bodySmall?.copyWith(color: context.colors.inkMuted),
        ),
        SizedBox(height: m.space3),
        const _TeacherRow(),
      ],
    );
  }
}

/// The class that is live right now (P10 top card).
class _LiveNowCard extends ConsumerWidget {
  const new({required this.item});

  final LiveClass item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final mins = DateTime.now().difference(item.startsAt).inMinutes;
    final onBrand = text.bodyMedium?.copyWith(color: c.onBrand);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.brand,
        borderRadius: BorderRadius.circular(m.radiusLarge),
        boxShadow: [BoxShadow(color: c.brandDeep, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(m.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PapoTag(
                  label: 'LIVE',
                  background: c.wrongAccent,
                  foreground: c.onBrand,
                ),
                SizedBox(width: m.space1),
                const SvgaIcon(
                  'live_dot',
                  fallback: PapoIcons.liveDot,
                  size: 18,
                ),
                SizedBox(width: m.space2),
                Expanded(
                  child: Text(
                    l.liveStarted(mins, item.seatsTaken, item.seatsMax),
                    style: text.bodySmall?.copyWith(color: c.onBrand),
                  ),
                ),
              ],
            ),
            SizedBox(height: m.space2),
            Text(
              item.titleAr,
              style: text.titleLarge?.copyWith(color: c.onBrand),
            ),
            GermanText('${item.titleDe} · ${item.level}', style: onBrand),
            SizedBox(height: m.space2),
            Row(
              children: [
                _Avatar(name: item.teacherName, light: true),
                SizedBox(width: m.space2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.teacherName,
                        style: text.titleSmall?.copyWith(color: c.onBrand),
                      ),
                      Text(
                        '★ ${item.teacherRating.toStringAsFixed(1)} · '
                        '${l.liveCertified}',
                        style: text.bodySmall?.copyWith(color: c.onBrand),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: m.space3),
            PapoButton(
              label: item.booked ? l.liveJoin : l.liveBook,
              tone: PapoButtonTone.quiet,
              onPressed: item.booked
                  ? () => context.push('/live/room/${item.id}')
                  : () => _book(context, ref, item),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card that sends the learner to practise with Papo AI (prep and after).
class _PapoCard extends StatelessWidget {
  const new({required this.title, required this.body, required this.onTap});

  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return PapoCard(
      color: c.brandSoft,
      borderColor: c.brandSoft,
      onTap: onTap,
      semanticsLabel: '$title. $body',
      child: ExcludeSemantics(
        child: Row(
          children: [
            const IconTile(PapoIcons.ai),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  Text(body, style: text.bodySmall),
                ],
              ),
            ),
            PapoIcon(PapoIcons.chevron, color: c.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _ClassCard extends ConsumerWidget {
  const new({required this.item, required this.gems, required this.all});

  final LiveClass item;
  final int gems;
  final List<LiveClass> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final at = item.startsAt;
    final today = DateUtils.dateOnly(DateTime.now());
    final dayDiff = DateUtils.dateOnly(at).difference(today).inDays;
    final day = switch (dayDiff) {
      0 => l.liveToday,
      1 => l.liveTomorrow,
      _ => DateFormat.EEEE('ar').format(at),
    };
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final time = '$hour:${at.minute.toString().padLeft(2, '0')}';
    final ampm = at.hour < 12 ? l.liveAm : l.livePm;
    final left = (item.seatsMax - item.seatsTaken).clamp(0, item.seatsMax);
    final fill = item.seatsTaken / item.seatsMax;
    final full = left == 0 && !item.booked;
    final kind = switch (item.kind) {
      LiveKind.group => l.liveKindGroup,
      LiveKind.talk => l.liveKindTalk,
      LiveKind.course => l.liveKindCourse,
    };
    return PapoCard(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: m.minTouch + m.space4,
              padding: EdgeInsetsDirectional.symmetric(vertical: m.space2),
              decoration: BoxDecoration(
                color: c.brandSoft,
                borderRadius: BorderRadius.circular(m.radiusSmall),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day,
                    style: text.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    time,
                    style: text.titleMedium?.copyWith(color: c.brandText),
                  ),
                  Text(ampm, style: text.labelSmall),
                ],
              ),
            ),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: m.space1,
                    runSpacing: m.space1,
                    children: [
                      PapoTag(
                        label: item.level,
                        background: c.gemSoft,
                        foreground: c.gemDeep,
                      ),
                      PapoTag(
                        label: kind,
                        background: c.background,
                        foreground: c.inkMuted,
                      ),
                    ],
                  ),
                  SizedBox(height: m.space1),
                  Text(item.titleAr, style: text.titleMedium),
                  if (item.titleDe.isNotEmpty)
                    GermanText(
                      item.titleDe,
                      style: text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsetsDirectional.zero,
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: () => _teacher(context, item, all),
                    child: Text(
                      l.liveTeacherLine(
                        item.teacherName,
                        item.teacherRating.toStringAsFixed(1),
                      ),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(m.radiusPill),
                    child: LinearProgressIndicator(
                      value: fill.clamp(0, 1),
                      minHeight: 6,
                      backgroundColor: c.locked,
                      color: fill > 0.8 ? c.rewardDeep : c.brand,
                      semanticsLabel: l.liveSeatsLeft(left, item.seatsMax),
                    ),
                  ),
                  SizedBox(height: m.space2),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: m.space2,
                    runSpacing: m.space1,
                    children: [
                      Text(
                        full
                            ? l.liveFull
                            : l.liveSeatsLeft(left, item.seatsMax),
                        style: text.bodySmall?.copyWith(
                          color: left <= 2 ? c.wrongInk : c.inkMuted,
                        ),
                      ),
                      FilledButton(
                        style: item.booked
                            ? FilledButton.styleFrom(
                                backgroundColor: c.correctSurface,
                                foregroundColor: c.correctInk,
                              )
                            : null,
                        onPressed: full
                            ? null
                            : item.booked
                            ? () => _cancel(context, ref, item)
                            : () => _book(context, ref, item),
                        child: Text(
                          item.booked
                              ? l.liveBooked
                              : item.priceGems == 0
                              ? l.liveBookFree
                              : l.liveBookPrice(item.priceGems),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Booking: free classes book in one tap; priced ones show a sheet with the
/// price and the balance after it before anything is taken («السعر ظاهر
/// وثابت»). Short of gems: learning first, gem packs second.
Future<void> _book(BuildContext context, WidgetRef ref, LiveClass item) async {
  final l = AppLocalizations.of(context);
  if (item.priceGems > 0) {
    final gems = ref.read(homeViewModelProvider).value?.progress.gems ?? 0;
    final ok = await showPapoSheet<bool>(
      context,
      builder: (ctx) => _BookSheet(item: item, gems: gems),
    );
    if (!(ok ?? false)) return;
  }
  final r = await ref.read(liveServiceProvider).book(item.id);
  ref.invalidate(liveClassesProvider);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (r) {
        Ok() => l.liveBookedToast,
        Err(:final failure) => failureMessage(l, failure),
      }),
    ),
  );
}

Future<void> _cancel(
  BuildContext context,
  WidgetRef ref,
  LiveClass item,
) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.liveCancelTitle(item.titleAr)),
      content: Text(l.liveCancelBody(item.priceGems)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.shopNotNow),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l.liveCancelYes),
        ),
      ],
    ),
  );
  if (!(ok ?? false)) return;
  final r = await ref.read(liveServiceProvider).cancel(item.id);
  ref.invalidate(liveClassesProvider);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (r) {
        Ok() => l.liveCancelledToast,
        Err(:final failure) => failureMessage(l, failure),
      }),
    ),
  );
}

class _BookSheet extends StatelessWidget {
  const new({required this.item, required this.gems});

  final LiveClass item;
  final int gems;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final enough = gems >= item.priceGems;
    Widget row(String a, String b, {Color? color}) => Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: m.space1),
      child: Row(
        children: [
          Expanded(child: Text(a, style: text.bodyLarge)),
          Text(b, style: text.titleMedium?.copyWith(color: color)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.liveBookTitle(item.titleAr), style: text.titleLarge),
        Text(
          l.liveTeacherLine(
            item.teacherName,
            item.teacherRating.toStringAsFixed(1),
          ),
          style: text.bodyMedium?.copyWith(color: c.inkMuted),
        ),
        SizedBox(height: m.space3),
        row(
          l.liveBookSheetPrice,
          l.livePrice(item.priceGems),
          color: c.gemDeep,
        ),
        row(
          l.liveBookSheetAfter,
          enough
              ? l.livePrice(gems - item.priceGems)
              : l.liveBookSheetNotEnough,
          color: enough ? null : c.wrongInk,
        ),
        SizedBox(height: m.space4),
        if (enough)
          PapoButton(
            label: l.liveBookSheetConfirm(item.priceGems),
            onPressed: () => Navigator.of(context).pop(true),
          )
        else ...[
          Text(
            l.liveBookSheetNeed(item.priceGems - gems),
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.gateEarn,
            onPressed: () {
              Navigator.of(context).pop(false);
              context.go('/learn');
            },
          ),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.gateBuyGems,
            tone: PapoButtonTone.quiet,
            onPressed: () {
              Navigator.of(context).pop(false);
              unawaited(showGemPacksSheet(context));
            },
          ),
        ],
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.shopNotNow),
        ),
      ],
    );
  }
}

Future<void> _teacher(
  BuildContext context,
  LiveClass item,
  List<LiveClass> all,
) {
  final l = AppLocalizations.of(context);
  final m = context.metrics;
  final c = context.colors;
  final text = Theme.of(context).textTheme;
  final upcoming = all.where((x) => x.teacherName == item.teacherName).length;
  Widget stat(String value, String label) => Expanded(
    child: Container(
      padding: EdgeInsetsDirectional.all(m.space2),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(m.radiusSmall),
      ),
      child: Column(
        children: [
          Text(value, style: text.titleMedium),
          Text(label, style: text.bodySmall),
        ],
      ),
    ),
  );
  return showPapoSheet<void>(
    context,
    builder: (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Avatar(name: item.teacherName),
            SizedBox(width: m.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.teacherName, style: text.titleLarge),
                  if (item.teacherBio.isNotEmpty)
                    Text(item.teacherBio, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: m.space3),
        Row(
          children: [
            stat(
              '★ ${item.teacherRating.toStringAsFixed(1)}',
              l.liveTeacherRating,
            ),
            SizedBox(width: m.space2),
            stat(
              PapoNumbers.format(item.teacherStudents),
              l.liveTeacherStudents,
            ),
            SizedBox(width: m.space2),
            stat('$upcoming', l.liveTeacherUpcoming),
          ],
        ),
      ],
    ),
  );
}

class _Avatar extends StatelessWidget {
  const new({required this.name, this.light = false});

  final String name;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    // «م. سارة علي» → «س»: the first letter of the name, not of the title.
    final words = [
      for (final w in name.trim().split(' '))
        if (w.isNotEmpty && !w.endsWith('.')) w,
    ];
    final initial = words.isEmpty ? '؟' : words.first.characters.first;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: m.space5,
        backgroundColor: light ? c.onBrand : c.brandSoft,
        child: Text(
          initial,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: c.brandText),
        ),
      ),
    );
  }
}

/// The one door to the teacher pages («باب واحد لكل صفحة»), at the end of
/// the list in every state.
class _TeacherRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => NavRow(
    icon: PapoIcons.teacher,
    title: AppLocalizations.of(context).liveTeacherCta,
    onTap: () => context.push('/teacher'),
  );
}
