import 'package:flutter/material.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/german_text.dart';

/// Text field for German answers with ä ö ü ß keys, left-to-right
/// («اتجاه الواجهة»). Autocorrect is off: it would "fix" German into Arabic.
class GermanAnswerField extends StatefulWidget {
  const new({
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<GermanAnswerField> createState() => _GermanAnswerFieldState();
}

class _GermanAnswerFieldState extends State<GermanAnswerField> {
  static const List<String> _umlauts = ['ä', 'ö', 'ü', 'ß'];

  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(GermanAnswerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cleared after a hint: keep the field in step with the ViewModel.
    if (widget.value != _controller.text) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insert(String ch) {
    final value = _controller.value;
    final start = value.selection.isValid
        ? value.selection.start
        : value.text.length;
    final end = value.selection.isValid ? value.selection.end : start;
    final next = value.text.replaceRange(start, end, ch);
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          textDirection: TextDirection.ltr,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.text,
          style: text.bodyLarge,
          decoration: InputDecoration(labelText: l10n.exListenField),
        ),
        SizedBox(height: m.space3),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: m.space2,
            runSpacing: m.space2,
            children: [
              for (final ch in _umlauts)
                SizedBox(
                  width: m.minTouch,
                  height: m.minTouch,
                  child: OutlinedButton(
                    onPressed: widget.enabled ? () => _insert(ch) : null,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsetsDirectional.zero,
                      foregroundColor: c.ink,
                      side: BorderSide(color: c.border, width: 2),
                    ),
                    child: GermanText(ch, style: text.titleMedium),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
