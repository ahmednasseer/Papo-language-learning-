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
import 'package:papo/ui/live/class_time.dart';
import 'package:papo/ui/live/teacher/teacher_view_model.dart';

/// An approved teacher makes a class: title, level, kind, day and time,
/// seats (6 at most, «اللايف 6 بالكتير») and a price from the fixed list,
/// free included («السعر ظاهر وثابت», ADR-0004). The server checks it all
/// again.
class NewClassScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NewClassScreen> createState() => _NewClassScreenState();
}

class _NewClassScreenState extends ConsumerState<NewClassScreen> {
  final _title = TextEditingController();
  final _titleDe = TextEditingController();
  String _level = classLevels.first;
  LiveKind _kind = LiveKind.group;
  int _dayOffset = 1;
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  int _seats = 6;
  int _price = 0;
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _titleDe.dispose();
    super.dispose();
  }

  DateTime _startsAt(DateTime now) {
    final day = DateUtils.dateOnly(now).add(Duration(days: _dayOffset));
    return DateTime(day.year, day.month, day.day, _time.hour, _time.minute);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final now = ref.read(clockProvider).now();
    final starts = _startsAt(now);
    if (_title.text.trim().length < 3) {
      setState(() => _message = l.classRefusedTitle);
      return;
    }
    if (starts.isBefore(now.add(const Duration(minutes: 15)))) {
      setState(() => _message = l.classRefusedTime);
      return;
    }
    setState(() => _busy = true);
    final r = await ref
        .read(teacherViewModelProvider.notifier)
        .createClass(
          NewClass(
            titleAr: _title.text.trim(),
            titleDe: _titleDe.text.trim(),
            level: _level,
            startsAt: starts,
            seatsMax: _seats,
            priceGems: _price,
            kind: _kind,
          ),
        );
    if (!mounted) return;
    switch (r) {
      case Ok():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.teacherClassMade)));
        context.pop();
      case Err(:final failure):
        setState(() {
          _busy = false;
          _message = failureMessage(l, failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final now = ref.watch(clockProvider).now();
    final starts = _startsAt(now);

    Widget chips<T>(List<(T, String)> options, T value, ValueChanged<T> on) =>
        Wrap(
          spacing: m.space2,
          runSpacing: m.space2,
          children: [
            for (final (v, label) in options)
              ChoiceChip(
                label: Text(label),
                selected: v == value,
                onSelected: (_) => setState(() => on(v)),
              ),
          ],
        );

    return Scaffold(
      appBar: PapoTopBar(title: l.newClassTitle, onBack: () => context.pop()),
      body: ListView(
        padding: EdgeInsetsDirectional.all(m.space4),
        children: [
          TextField(
            controller: _title,
            maxLength: 80,
            decoration: InputDecoration(labelText: l.newClassName),
          ),
          SizedBox(height: m.space2),
          TextField(
            controller: _titleDe,
            maxLength: 80,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l.newClassNameDe),
          ),
          SizedBox(height: m.space3),
          SectionTitle(l.newClassLevel),
          chips([for (final v in classLevels) (v, v)], _level, (v) {
            _level = v;
          }),
          SizedBox(height: m.space3),
          SectionTitle(l.newClassKind),
          chips(
            [
              (LiveKind.group, l.liveKindGroup),
              (LiveKind.talk, l.liveKindTalk),
              (LiveKind.course, l.liveKindCourse),
            ],
            _kind,
            (v) => _kind = v,
          ),
          SizedBox(height: m.space3),
          SectionTitle(l.newClassDay),
          chips(
            [
              for (var d = 0; d < 7; d++)
                (d, classDay(l, now.add(Duration(days: d)), now)),
            ],
            _dayOffset,
            (v) => _dayOffset = v,
          ),
          SizedBox(height: m.space2),
          OutlinedButton.icon(
            onPressed: _pickTime,
            icon: const PapoIcon(PapoIcons.clock),
            label: Text(l.newClassTime(classTime(l, starts))),
          ),
          SizedBox(height: m.space3),
          SectionTitle(l.newClassSeats),
          Row(
            children: [
              IconButton(
                tooltip: l.newClassSeatsLess,
                onPressed: _seats > 1 ? () => setState(() => _seats--) : null,
                icon: const PapoIcon(PapoIcons.minus),
              ),
              Expanded(
                child: Text(
                  l.liveSeats(_seats, 6),
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: l.newClassSeatsMore,
                onPressed: _seats < 6 ? () => setState(() => _seats++) : null,
                icon: const PapoIcon(PapoIcons.plus),
              ),
            ],
          ),
          SizedBox(height: m.space3),
          SectionTitle(l.newClassPrice),
          chips(
            [
              for (final p in classPrices)
                (p, p == 0 ? l.liveFree : l.livePrice(p)),
            ],
            _price,
            (v) => _price = v,
          ),
          SizedBox(height: m.space2),
          Text(
            l.newClassPriceNote,
            style: text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          SizedBox(height: m.space4),
          PapoCard(
            child: Text(
              l.newClassSummary(classDay(l, starts, now), classTime(l, starts)),
              style: text.bodyLarge,
            ),
          ),
          if (_message case final msg?) ...[
            SizedBox(height: m.space2),
            Semantics(
              liveRegion: true,
              child: Text(
                msg,
                style: text.bodyMedium?.copyWith(color: c.wrongInk),
              ),
            ),
          ],
          SizedBox(height: m.space3),
          PapoButton(
            label: l.newClassCreate,
            onPressed: _busy ? null : _create,
          ),
        ],
      ),
    );
  }
}
