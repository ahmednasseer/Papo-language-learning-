import 'dart:io';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

enum MicPermission { granted, denied, permanentlyDenied }

/// Records the learner's voice for speaking practice («التسجيل بـ record»).
///
/// The permission is asked only right before the first speaking exercise,
/// after Papo explains why («الصلاحية في وقتها», «طمأنة قبل الكلام»).
abstract interface class RecorderService {
  Future<bool> hasPermission();
  Future<MicPermission> requestPermission();
  Future<Result<void>> start(String name);

  /// Path of the finished recording.
  Future<Result<String>> stop();
  Future<void> cancel();
  Future<void> openSettings();
}

class DeviceRecorderService implements RecorderService {
  new({required this._logger});

  final AppLogger _logger;
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Future<bool> hasPermission() async => await Permission.microphone.isGranted;

  @override
  Future<MicPermission> requestPermission() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) return MicPermission.granted;
    if (status.isPermanentlyDenied) return MicPermission.permanentlyDenied;
    return MicPermission.denied;
  }

  @override
  Future<Result<void>> start(String name) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/recordings');
      if (!folder.existsSync()) folder.createSync(recursive: true);
      await _recorder.start(
        // «التسجيل بـ record»: AAC, 16 kHz, mono — small and enough for speech.
        const RecordConfig(sampleRate: 16000, numChannels: 1),
        path: '${folder.path}/$name.m4a',
      );
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('record start failed', {'failure': '${e.runtimeType}'});
      return const Err(PermissionDeniedFailure());
    }
  }

  @override
  Future<Result<String>> stop() async {
    try {
      final path = await _recorder.stop();
      return path == null ? const Err(UnexpectedFailure()) : Ok(path);
    } on Object catch (e) {
      _logger.warn('record stop failed', {'failure': '${e.runtimeType}'});
      return const Err(UnexpectedFailure());
    }
  }

  @override
  Future<void> cancel() => _recorder.cancel();

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}
