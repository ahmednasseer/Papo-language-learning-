import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

/// A 9:16 Arabic card for WhatsApp status and TikTok («كروت المشاركة»), built
/// on
/// abilities, not points («ملخص الشهر والسنة»). Shown first, shared only on
/// tap.
Future<void> showShareCard(
  BuildContext context, {
  required String title,
  required List<String> lines,
}) => showDialog<void>(
  context: context,
  builder: (_) => _ShareCardDialog(title: title, lines: lines),
);

class _ShareCardDialog extends ConsumerStatefulWidget {
  const new({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  ConsumerState<_ShareCardDialog> createState() => _ShareCardDialogState();
}

class _ShareCardDialogState extends ConsumerState<_ShareCardDialog> {
  final GlobalKey _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    final l = AppLocalizations.of(context);
    final ro = _boundary.currentContext?.findRenderObject();
    if (ro is RenderRepaintBoundary) {
      final image = await ro.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes != null) {
        await ref
            .read(exportServiceProvider)
            .shareImage(
              'papo-card.png',
              bytes.buffer.asUint8List(),
              text: l.shareCardText,
            );
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = context.metrics;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Dialog(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(m.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: _boundary,
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: Container(
                  padding: EdgeInsetsDirectional.all(m.space5),
                  decoration: BoxDecoration(
                    color: c.brand,
                    borderRadius: BorderRadius.circular(m.radiusLarge),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PapoMascot(
                        size: m.nodeSizeCurrent * 1.2,
                        mood: PapoMood.celebrate,
                      ),
                      SizedBox(height: m.space4),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(color: c.onBrand),
                      ),
                      SizedBox(height: m.space3),
                      for (final line in widget.lines)
                        Padding(
                          padding: EdgeInsetsDirectional.only(bottom: m.space1),
                          child: Text(
                            line,
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(color: c.onBrand),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        'Papo',
                        style: text.titleLarge?.copyWith(color: c.onBrand),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: m.space3),
            PapoButton(label: l.shareNow, onPressed: _busy ? null : _share),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.signInLater),
            ),
          ],
        ),
      ),
    );
  }
}
