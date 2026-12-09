import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';

/// One file of the curriculum, as the server's manifest lists it («باقات
/// المحتوى بـ hash»).
final class ContentFile {
  const new({
    required this.path,
    required this.sha256,
    required this.bytes,
    required this.kind,
  });

  factory fromJson(Map<String, Object?> j) {
    final path = j['path'];
    final sha = j['sha256'];
    final bytes = j['bytes'];
    final kind = j['kind'];
    if (path is! String ||
        sha is! String ||
        bytes is! int ||
        kind is! String ||
        !_sha.hasMatch(sha) ||
        !_safePath.hasMatch(path)) {
      throw const FormatException('bad manifest entry');
    }
    return ContentFile(path: path, sha256: sha, bytes: bytes, kind: kind);
  }

  static final RegExp _sha = RegExp(r'^[0-9a-f]{64}$');

  /// `packs/a1_u1.json`, `audio/de_x.m4a`: no `..`, no absolute paths.
  static final RegExp _safePath = RegExp(
    r'^(packs|audio|images)/[A-Za-z0-9_.-]+$',
  );

  /// Logical path, e.g. `images/kaffee.svg`.
  final String path;
  final String sha256;
  final int bytes;

  /// `pack`, `stories`, `assessment`, `audio` or `image`.
  final String kind;

  String get extension {
    final dot = path.lastIndexOf('.');
    return dot < 0 ? '' : path.substring(dot);
  }

  /// Where the CDN keeps it: named by its hash, so it never changes.
  String get remoteKey => 'content/files/$sha256$extension';
  String get localName => '$sha256$extension';

  Map<String, Object?> toJson() => {
    'path': path,
    'sha256': sha256,
    'bytes': bytes,
    'kind': kind,
  };
}

/// `content/manifest.json`: a version and a sha256 per file («باقات المحتوى بـ hash»).
final class ContentManifest {
  const new({required this.version, required this.files});

  factory fromJson(Map<String, Object?> j) {
    final version = j['version'];
    final files = j['files'];
    if (version is! int || files is! List) {
      throw const FormatException('bad manifest');
    }
    return ContentManifest(
      version: version,
      files: [
        for (final f in files)
          ContentFile.fromJson((f! as Map).cast<String, Object?>()),
      ],
    );
  }

  final int version;
  final List<ContentFile> files;

  ContentFile? byPath(String path) {
    for (final f in files) {
      if (f.path == path) return f;
    }
    return null;
  }

  Iterable<ContentFile> ofKind(String kind) =>
      files.where((f) => f.kind == kind);

  int get totalBytes => files.fold(0, (s, f) => s + f.bytes);

  Map<String, Object?> toJson() => {
    'schema': 1,
    'version': version,
    'files': [for (final f in files) f.toJson()],
  };
}

/// Read access to the downloaded curriculum. Lessons, stories, exams,
/// audio and pictures all read through this (ADR-0012).
abstract interface class ContentFiles {
  /// The version on the device, or null before the first download.
  Future<ContentManifest?> installed();
  Future<String?> readText(String path);

  /// Absolute file path for audio and pictures, or null if not downloaded.
  Future<String?> localPath(String path);
}

enum NetworkKind { wifi, mobile, none }

/// «التعلم أوفلاين»: packs download on Wi‑Fi by default.
abstract interface class NetworkInfo {
  Future<NetworkKind> current();
}

/// What a download would bring, before it starts (shown with its size).
final class ContentUpdate {
  const new({
    required this.manifest,
    required this.missing,
    required this.network,
  });
  final ContentManifest manifest;
  final List<ContentFile> missing;
  final NetworkKind network;

  int get bytes => missing.fold(0, (s, f) => s + f.bytes);
  bool get nothingToDo => missing.isEmpty;

  /// On mobile data the learner says yes first, seeing the size («التعلم
  /// أوفلاين»).
  bool get needsMobileDataOk => network == NetworkKind.mobile;
}

/// A real byte count for the progress bar («شريط تنزيل حقيقي»).
typedef DownloadProgress = void Function(int doneBytes, int totalBytes);

/// The curriculum on the device, downloaded from CloudFront (ADR-0012,
/// «الصوت من CDN», «باقات المحتوى بـ hash»):
/// - every file is checked against its sha256 before it is kept;
/// - files live under their hash, so old and new versions sit side by side;
/// - the new manifest is written last, with a rename: one swap, only after
///   every file of the version is on the device. A failed download leaves
///   the old version working.
class ContentStore implements ContentFiles, ContentDownloader {
  new({
    required this._root,
    required this._cdnBase,
    required this._network,
    required this._logger,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Future<Directory> Function() _root;
  final Uri _cdnBase;
  final NetworkInfo _network;
  final AppLogger _logger;
  final http.Client _client;
  ContentManifest? _installed;
  bool _loaded = false;

  Future<Directory> _dir(String name) async {
    final d = Directory('${(await _root()).path}/$name');
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }

  Future<File> _manifestFile() async =>
      File('${(await _root()).path}/manifest.json');

  @override
  Future<ContentManifest?> installed() async {
    if (_loaded) return _installed;
    final f = await _manifestFile();
    if (f.existsSync()) {
      try {
        _installed = ContentManifest.fromJson(
          (jsonDecode(await f.readAsString()) as Map).cast<String, Object?>(),
        );
      } on Object catch (e) {
        // A broken local manifest is treated as "nothing downloaded".
        _logger.warn('content manifest unreadable', {
          'failure': '${e.runtimeType}',
        });
        _installed = null;
      }
    }
    _loaded = true;
    return _installed;
  }

  Future<File?> _fileFor(String path) async {
    final m = await installed();
    final entry = m?.byPath(path);
    if (entry == null) return null;
    final f = File('${(await _dir('files')).path}/${entry.localName}');
    return f.existsSync() ? f : null;
  }

  @override
  Future<String?> readText(String path) async {
    final f = await _fileFor(path);
    return f == null ? null : await f.readAsString();
  }

  @override
  Future<String?> localPath(String path) async => (await _fileFor(path))?.path;

  /// Asks the CDN for its manifest and works out what is missing.
  @override
  Future<Result<ContentUpdate>> check() async {
    final network = await _network.current();
    if (network == NetworkKind.none) return const Err(OfflineFailure());
    try {
      final r = await _client
          .get(_cdnBase.resolve('content/manifest.json'))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return const Err(OfflineFailure());
      final remote = ContentManifest.fromJson(
        (jsonDecode(utf8.decode(r.bodyBytes)) as Map).cast<String, Object?>(),
      );
      final files = await _dir('files');
      final missing = [
        for (final f in remote.files)
          if (!File('${files.path}/${f.localName}').existsSync()) f,
      ];
      return Ok(
        ContentUpdate(manifest: remote, missing: missing, network: network),
      );
    } on FormatException {
      return const Err(ContentCorruptFailure());
    } on Object catch (e) {
      _logger.warn('content check failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  /// Downloads every missing file, checks each hash, then swaps the
  /// manifest. [mobileDataOk] must be true on mobile data («التعلم أوفلاين»).
  @override
  Future<Result<void>> download(
    ContentUpdate update, {
    required bool mobileDataOk,
    DownloadProgress? onProgress,
  }) async {
    if (update.needsMobileDataOk && !mobileDataOk) {
      return const Err(PermissionDeniedFailure());
    }
    final files = await _dir('files');
    final staging = await _dir('staging');
    final total = update.bytes;
    var done = 0;
    onProgress?.call(0, total);
    try {
      for (final f in update.missing) {
        final part = File('${staging.path}/${f.localName}.part');
        final ok = await _fetchChecked(f, part, (n) {
          done += n;
          onProgress?.call(done, total);
        });
        if (!ok) {
          if (part.existsSync()) await part.delete();
          _logger.error('content hash mismatch', {'path': f.path});
          return const Err(ContentCorruptFailure());
        }
        await part.rename('${files.path}/${f.localName}');
      }
      // «باقات المحتوى بـ hash»: the one swap, after every file is here and
      // checked.
      final m = await _manifestFile();
      final tmp = File('${m.path}.new');
      await tmp.writeAsString(
        jsonEncode(update.manifest.toJson()),
        flush: true,
      );
      await tmp.rename(m.path);
      _installed = update.manifest;
      _loaded = true;
      await _removeUnused(update.manifest, files);
      onProgress?.call(total, total);
      return const Ok(null);
    } on Object catch (e) {
      _logger.warn('content download failed', {'failure': '${e.runtimeType}'});
      return const Err(OfflineFailure());
    }
  }

  Future<bool> _fetchChecked(
    ContentFile f,
    File dest,
    void Function(int bytes) onBytes,
  ) async {
    final response = await _client
        .send(http.Request('GET', _cdnBase.resolve(f.remoteKey)))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw const HttpException('status');
    final sink = dest.openWrite();
    final digestOut = _DigestSink();
    final hasher = sha256.startChunkedConversion(digestOut);
    var size = 0;
    try {
      await for (final chunk in response.stream) {
        size += chunk.length;
        // A file bigger than the manifest says is wrong; stop early.
        if (size > f.bytes) return false;
        hasher.add(chunk);
        sink.add(chunk);
        onBytes(chunk.length);
      }
    } finally {
      await sink.close();
    }
    hasher.close();
    return size == f.bytes && digestOut.value.toString() == f.sha256;
  }

  /// «حد للكاش»: files no version uses any more are deleted.
  Future<void> _removeUnused(ContentManifest m, Directory files) async {
    final keep = {for (final f in m.files) f.localName};
    await for (final e in files.list()) {
      if (e is File && !keep.contains(e.uri.pathSegments.last)) {
        await e.delete();
      }
    }
  }

  /// «حد للكاش»: how much space the curriculum takes.
  Future<int> usedBytes() async {
    var sum = 0;
    await for (final e in (await _dir('files')).list()) {
      if (e is File) sum += await e.length();
    }
    return sum;
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

/// Check and download, split out so screens and tests can use a fake.
abstract interface class ContentDownloader {
  Future<Result<ContentUpdate>> check();
  Future<Result<void>> download(
    ContentUpdate update, {
    required bool mobileDataOk,
    DownloadProgress? onProgress,
  });
}

/// No CDN configured yet (no backend deployed): nothing to download.
class NoContent implements ContentFiles, ContentDownloader {
  const new();
  @override
  Future<ContentManifest?> installed() async => null;
  @override
  Future<String?> readText(String path) async => null;
  @override
  Future<String?> localPath(String path) async => null;
  @override
  Future<Result<ContentUpdate>> check() async => const Err(OfflineFailure());
  @override
  @override
  Future<Result<void>> download(
    ContentUpdate update, {
    required bool mobileDataOk,
    DownloadProgress? onProgress,
  }) async => const Err(OfflineFailure());
}

/// The assessment pack is missing until the first download (ADR-0012).
final class ContentMissingException implements Exception {
  const new(this.path);
  final String path;
}
