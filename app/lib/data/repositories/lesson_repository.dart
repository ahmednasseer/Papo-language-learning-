import 'dart:convert';
import 'dart:isolate';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_codec.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// Reads content packs downloaded from S3/CloudFront and checked by hash
/// («الصوت من CDN», «باقات المحتوى بـ hash», ADR-0012). Nothing is bundled in
/// the app.
abstract interface class LessonRepository {
  /// Every pack on the device the learner may see, in unit order.
  Future<Result<List<ContentPack>>> packs();

  Future<Result<Lesson>> lesson(String lessonId);
}

/// Loads raw pack JSON. Split out so tests feed JSON straight from disk.
abstract interface class PackSource {
  /// Empty before the first download: the home screen then offers it.
  Future<List<String>> readAll();
}

/// Every unit pack in the installed manifest (ADR-0012).
class DownloadedPackSource implements PackSource {
  const new(this._files);

  final ContentFiles _files;

  @override
  Future<List<String>> readAll() async {
    final m = await _files.installed();
    if (m == null) return const [];
    return [for (final f in m.ofKind('pack')) ?await _files.readText(f.path)];
  }
}

class PackLessonRepository implements LessonRepository {
  new({
    required this._source,
    required this._showDrafts,
    required this._logger,
    this.decodeOffMainIsolate = true,
  });

  final PackSource _source;

  /// «المحتوى المعتمد بس يوصل»: prod shows approved content only; dev/staging show drafts so
  /// reviewers can try them in the app.
  final bool _showDrafts;
  final AppLogger _logger;

  /// «الشغل التقيل في isolate». Widget tests turn it off: they cannot wait on
  /// real isolates.
  final bool decodeOffMainIsolate;
  List<ContentPack>? _cache;

  @override
  Future<Result<List<ContentPack>>> packs() async {
    final cached = _cache;
    if (cached != null) return Ok(cached);
    try {
      final raw = await _source.readAll();
      // «الشغل التقيل في isolate»: JSON parsing runs off the UI isolate.
      List<ContentPack> decodeAll() => [
        for (final r in raw)
          ContentCodec.decode((jsonDecode(r) as Map).cast<String, Object?>()),
      ];
      final decoded = decodeOffMainIsolate
          ? await Isolate.run(decodeAll)
          : decodeAll();
      final visible = [
        for (final p in decoded)
          if (_showDrafts || p.status.reachesLearners) p,
      ]..sort((a, b) => a.unit.compareTo(b.unit));
      final packs = List<ContentPack>.unmodifiable(visible);
      _cache = packs;
      return Ok(packs);
    } on FormatException catch (e) {
      _logger.error('content pack rejected', {'failure': e.message});
      return const Err(ContentCorruptFailure());
    } on Object catch (e) {
      _logger.error('content load failed', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<Result<Lesson>> lesson(String lessonId) async {
    final result = await packs();
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final packs):
        for (final p in packs) {
          final l = p.lessons[lessonId];
          if (l != null) return Ok(l);
        }
        return Err(ContentMissingFailure(lessonId));
    }
  }
}
