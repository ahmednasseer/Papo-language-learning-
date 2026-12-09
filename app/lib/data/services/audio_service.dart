import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/domain/models/audio_id.dart';

/// Short sounds after an answer («شكل الرد على الإجابة»). Played by their own
/// player so
/// they start instantly and never cut the lesson audio («just_audio وplayer
/// للأصوات»).
enum FeedbackSound { correct, wrongSoft, celebrate }

/// Plays lesson audio from local AAC/M4A files («صيغة AAC mono», «just_audio وplayer للأصوات»).
abstract interface class AudioService {
  Future<Result<void>> play(String audioId, {bool slow = false});

  /// Loads the next clip before its turn («تجهيز الصوت الجاي»). Never fails
  /// loudly.
  Future<void> prepare(String audioId);

  Future<void> playFeedback(FeedbackSound sound);

  /// Plays a recording the learner just made (speaking exercises).
  Future<Result<void>> playFile(String path);

  /// Papo AI replies, spoken by the server's voice («سرعة كلام Papo AI»: slower
  /// on tap).
  Future<Result<void>> playUrl(String url, {bool slow = false});

  Future<void> stop();

  /// «احترام الصامت»: "sound off" in settings silences everything that plays by
  /// itself.
  bool get muted;
  set muted(bool value);

  Future<void> dispose();
}

/// A clip on the device: a downloaded file, or a bundled UI sound.
final class ClipRef {
  const new(this.path, {required this.isAsset});
  final String path;
  final bool isAsset;
}

/// Where each clip lives («الصوت من CDN», ADR-0012).
abstract interface class AudioLocator {
  Future<ClipRef?> clipFor(String audioId);
}

/// Lesson audio comes with the downloaded curriculum; only the short UI
/// sounds (`fx_*`) are bundled, so a missing clip is known without trying
/// to play it.
class ContentAudioLocator implements AudioLocator {
  new({required this._files, AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final ContentFiles _files;
  final AssetBundle _bundle;
  Set<String>? _assets;

  @override
  Future<ClipRef?> clipFor(String audioId) async {
    if (audioId.startsWith('fx_')) {
      final assets = _assets ??= (await AssetManifest.loadFromAssetBundle(
        _bundle,
      )).listAssets().where((a) => a.startsWith('assets/audio/')).toSet();
      final path = 'assets/audio/$audioId.m4a';
      return assets.contains(path) ? ClipRef(path, isAsset: true) : null;
    }
    final file = await _files.localPath('audio/$audioId.m4a');
    return file == null ? null : ClipRef(file, isAsset: false);
  }
}

class JustAudioService implements AudioService {
  new({required this._locator, required this._logger});

  final AudioLocator _locator;
  final AppLogger _logger;
  final AudioPlayer _lesson = AudioPlayer();
  final AudioPlayer _feedback = AudioPlayer();
  final AudioPlayer _recording = AudioPlayer();
  String? _loaded;
  bool _muted = false;

  @override
  bool get muted => _muted;

  @override
  set muted(bool value) => _muted = value;

  Future<ClipRef?> _resolve(String audioId, {required bool slow}) async {
    if (slow) {
      // A recorded slow version wins; otherwise the normal clip plays slower.
      final slowClip = await _locator.clipFor('${audioId}__slow');
      if (slowClip != null) return slowClip;
    }
    return await _locator.clipFor(audioId);
  }

  static Future<void> _load(AudioPlayer player, ClipRef clip) =>
      clip.isAsset ? player.setAsset(clip.path) : player.setFilePath(clip.path);

  @override
  Future<Result<void>> play(String audioId, {bool slow = false}) async {
    final clip = await _resolve(audioId, slow: slow);
    if (clip == null) return const Err(AudioUnavailableFailure());
    final path = clip.path;
    try {
      if (_loaded != path) {
        await _load(_lesson, clip);
        _loaded = path;
      }
      final hasSlowClip = path.endsWith('__slow.m4a');
      await _lesson.setSpeed(slow && !hasSlowClip ? 0.7 : 1);
      await _lesson.seek(Duration.zero);
      await _lesson.play();
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('audio play failed', {'failure': '${e.runtimeType}'});
      return const Err(AudioUnavailableFailure());
    }
  }

  @override
  Future<void> prepare(String audioId) async {
    final clip = await _locator.clipFor(audioId);
    if (clip == null || clip.path == _loaded) return;
    try {
      await _load(_lesson, clip);
      _loaded = clip.path;
    } on Object {
      // Preloading is a bonus; playing will try again.
    }
  }

  @override
  Future<void> playFeedback(FeedbackSound sound) async {
    if (_muted) return;
    final id = switch (sound) {
      FeedbackSound.correct => 'fx_correct',
      FeedbackSound.wrongSoft => 'fx_wrong_soft',
      FeedbackSound.celebrate => 'fx_celebrate',
    };
    final clip = await _locator.clipFor(id);
    if (clip == null) return;
    try {
      await _load(_feedback, clip);
      await _feedback.play();
    } on Object {
      // A missing click sound must never block an answer.
    }
  }

  @override
  Future<Result<void>> playFile(String path) async {
    try {
      await _recording.setFilePath(path);
      await _recording.play();
      return const Ok(null);
    } on Object {
      return const Err(AudioUnavailableFailure());
    }
  }

  @override
  Future<Result<void>> playUrl(String url, {bool slow = false}) async {
    try {
      await _recording.setUrl(url);
      await _recording.setSpeed(slow ? 0.7 : 1);
      await _recording.play();
      return const Ok(null);
    } on Object {
      return const Err(AudioUnavailableFailure());
    }
  }

  @override
  Future<void> stop() async {
    await _lesson.stop();
    await _recording.stop();
  }

  @override
  Future<void> dispose() async {
    await _lesson.dispose();
    await _feedback.dispose();
    await _recording.dispose();
  }
}

/// Audio id for an Arabic instruction line («صوت للتعليمات»).
String instructionAudioId(String key) => 'ar_$key';

/// Re-exported so widgets need one import for audio ids.
typedef GermanAudio = AudioId;
