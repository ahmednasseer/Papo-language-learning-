import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/core/failure_message.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_button.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

sealed class DownloadState {
  const new();
}

final class DownloadIdle extends DownloadState {
  const new();
}

final class DownloadChecking extends DownloadState {
  const new();
}

/// On mobile data: the learner sees the size and says yes first («التعلم
/// أوفلاين»).
final class DownloadNeedsMobileOk extends DownloadState {
  const new(this.update);
  final ContentUpdate update;
}

/// A real byte count («شريط تنزيل حقيقي»).
final class DownloadRunning extends DownloadState {
  const new(this.done, this.total);
  final int done;
  final int total;
  double get fraction => total == 0 ? 0 : (done / total).clamp(0, 1);
}

final class DownloadDone extends DownloadState {
  const new();
}

final class DownloadFailed extends DownloadState {
  const new(this.failure);
  final AppFailure failure;
}

/// Checks the CDN, then downloads and swaps the curriculum (ADR-0012).
class ContentDownloadController extends Notifier<DownloadState> {
  @override
  DownloadState build() => const DownloadIdle();

  Future<void> start() async {
    if (state is DownloadChecking || state is DownloadRunning) return;
    state = const DownloadChecking();
    final checked = await ref.read(contentDownloaderProvider).check();
    switch (checked) {
      case Err(:final failure):
        state = DownloadFailed(failure);
      case Ok(:final value) when value.needsMobileDataOk && !value.nothingToDo:
        state = DownloadNeedsMobileOk(value);
      case Ok(:final value):
        await _run(value, mobileDataOk: value.nothingToDo);
    }
  }

  Future<void> acceptMobileData() async {
    if (state case DownloadNeedsMobileOk(:final update)) {
      await _run(update, mobileDataOk: true);
    }
  }

  void waitForWifi() => state = const DownloadIdle();

  Future<void> _run(ContentUpdate update, {required bool mobileDataOk}) async {
    state = DownloadRunning(0, update.bytes);
    final r = await ref
        .read(contentDownloaderProvider)
        .download(
          update,
          mobileDataOk: mobileDataOk || !update.needsMobileDataOk,
          onProgress: (done, total) => state = DownloadRunning(done, total),
        );
    switch (r) {
      case Ok():
        state = const DownloadDone();
        // Everything that read content reads the new version now.
        ref.read(contentVersionProvider.notifier).bump();
      case Err(:final failure):
        state = DownloadFailed(failure);
    }
  }
}

final contentDownloadProvider =
    NotifierProvider<ContentDownloadController, DownloadState>(
      ContentDownloadController.new,
    );

String _megabytes(int bytes) =>
    (bytes / 1000000).clamp(0.1, double.infinity).toStringAsFixed(1);

/// Shown instead of the lesson path while no curriculum is on the phone
/// yet: calm, with one next step («كل حالة مكتوبة»). Starts by itself on Wi‑Fi.
class ContentDownloadPanel extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ContentDownloadPanel> createState() =>
      _ContentDownloadPanelState();
}

class _ContentDownloadPanelState extends ConsumerState<ContentDownloadPanel> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() {
        if (mounted && ref.read(contentDownloadProvider) is DownloadIdle) {
          return ref.read(contentDownloadProvider.notifier).start();
        }
        return null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = context.metrics;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final s = ref.watch(contentDownloadProvider);
    final ctrl = ref.read(contentDownloadProvider.notifier);

    final (String body, List<Widget> actions) = switch (s) {
      DownloadIdle() || DownloadDone() => (
        l.contentEmptyBody,
        [PapoButton(label: l.contentDownload, onPressed: ctrl.start)],
      ),
      DownloadChecking() => (l.contentChecking, const <Widget>[]),
      DownloadNeedsMobileOk(:final update) => (
        l.contentMobileAsk(_megabytes(update.bytes)),
        [
          PapoButton(
            label: l.contentDownloadNow,
            onPressed: ctrl.acceptMobileData,
          ),
          SizedBox(height: m.space2),
          PapoButton(
            label: l.contentWaitWifi,
            tone: PapoButtonTone.quiet,
            onPressed: ctrl.waitForWifi,
          ),
        ],
      ),
      DownloadRunning(:final fraction) => (
        l.contentDownloading((fraction * 100).round()),
        [
          Semantics(
            label: l.contentDownloading((fraction * 100).round()),
            excludeSemantics: true,
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: m.space2,
              color: c.brand,
              backgroundColor: c.brandSoft,
              borderRadius: BorderRadius.circular(m.space2),
            ),
          ),
        ],
      ),
      DownloadFailed(:final failure) => (
        failureMessage(l, failure),
        [PapoButton(label: l.retry, onPressed: ctrl.start)],
      ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(m.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PapoMascot(size: m.nodeSizeCurrent * 1.4),
            SizedBox(height: m.space4),
            Semantics(
              header: true,
              child: Text(
                l.contentEmptyTitle,
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
            ),
            SizedBox(height: m.space2),
            Semantics(
              liveRegion: true,
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: text.bodyLarge,
              ),
            ),
            SizedBox(height: m.space5),
            ...actions,
          ],
        ),
      ),
    );
  }
}
