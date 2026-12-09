import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// «Papo بيحفظ كلماتك وصوتك»: the learner can take their words and progress
/// with them — what
/// keeps them is the value, not being locked in. «كروت المشاركة»: share cards.
abstract interface class ExportService {
  Future<Result<void>> shareJson(
    String fileName,
    Map<String, Object?> data, {
    String? text,
  });
  Future<Result<void>> shareImage(
    String fileName,
    Uint8List png, {
    String? text,
  });
  Future<Result<void>> shareFiles(List<String> paths, {String? text});
}

class DeviceExportService implements ExportService {
  new({required this._logger});

  final AppLogger _logger;

  Future<Result<void>> _share(ShareParams params) async {
    try {
      await SharePlus.instance.share(params);
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('share failed', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  Future<String> _temp(String name) async =>
      '${(await getTemporaryDirectory()).path}/$name';

  @override
  Future<Result<void>> shareJson(
    String fileName,
    Map<String, Object?> data, {
    String? text,
  }) async {
    final path = await _temp(fileName);
    await File(path)
        .writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return await _share(
      ShareParams(
        files: [XFile(path, mimeType: 'application/json')],
        text: text,
      ),
    );
  }

  @override
  Future<Result<void>> shareImage(
    String fileName,
    Uint8List png, {
    String? text,
  }) async {
    final path = await _temp(fileName);
    await File(path).writeAsBytes(png);
    return await _share(
      ShareParams(
        files: [XFile(path, mimeType: 'image/png')],
        text: text,
      ),
    );
  }

  @override
  Future<Result<void>> shareFiles(List<String> paths, {String? text}) =>
      _share(ShareParams(files: [for (final p in paths) XFile(p)], text: text));
}
