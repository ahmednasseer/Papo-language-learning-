import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/repositories/lesson_repository.dart';

import '../../testing/fakes.dart';

/// Curriculum from the backend (ADR-0012, «الصوت من CDN», «باقات المحتوى بـ
/// hash», «شريط تنزيل حقيقي», «التعلم أوفلاين»).
void main() {
  late Directory tmp;
  late FakeCdn cdn;
  late FixedNetwork network;
  late List<String> requested;
  var corrupt = <String>{};

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('papo-content-');
    cdn = FakeCdn();
    network = FixedNetwork(NetworkKind.wifi);
    requested = [];
    corrupt = {};
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  ContentStore store() => ContentStore(
    root: () async => tmp,
    cdnBase: Uri.parse('https://cdn.example/'),
    network: network,
    logger: AppLogger(sink: RecordingLogSink()),
    client: MockClient((req) async {
      requested.add(req.url.path);
      if (req.url.path == '/content/manifest.json') {
        return http.Response(cdn.manifestJson(), 200);
      }
      final key = req.url.path.substring(1);
      final bytes = cdn.files[key];
      if (bytes == null) return http.Response('', 404);
      return http.Response.bytes(
        corrupt.contains(key) ? [...bytes.reversed] : bytes,
        200,
      );
    }),
  );

  List<int> pack(String id) => utf8.encode(jsonEncode({'packId': id}));

  test(
    'downloads, checks every hash, swaps once, works offline after',
    () async {
      cdn
        ..put('packs/a1_u1.json', pack('a1-u1'))
        ..put('audio/de_hallo.m4a', List.filled(5000, 7), kind: 'audio')
        ..put('images/kaffee.svg', utf8.encode('<svg/>'), kind: 'image');
      final s = store();
      expect(await s.installed(), isNull);

      final check = await s.check();
      final update = (check as Ok<ContentUpdate>).value;
      expect(update.missing, hasLength(3));
      final progress = <double>[];
      final r = await s.download(
        update,
        mobileDataOk: false,
        onProgress: (d, t) => progress.add(d / t),
      );
      expect(r, isA<Ok<void>>());
      // «شريط تنزيل حقيقي»: a real, growing fraction that ends at 100%.
      expect(progress.first, 0);
      expect(progress.last, 1);
      for (var i = 1; i < progress.length; i++) {
        expect(progress[i], greaterThanOrEqualTo(progress[i - 1]));
      }

      // A fresh store (app restarted, no network) reads from disk.
      network.kind = NetworkKind.none;
      final again = store();
      expect((await again.installed())!.version, 1);
      expect(await again.readText('packs/a1_u1.json'), contains('a1-u1'));
      expect(await again.localPath('audio/de_hallo.m4a'), isNotNull);
      final packs = await DownloadedPackSource(again).readAll();
      expect(packs, hasLength(1));
      expect(await again.check(), isA<Err<ContentUpdate>>());
    },
  );

  test(
    'a file with the wrong hash is not kept, and the old version stays',
    () async {
      cdn.put('packs/a1_u1.json', pack('v1'));
      final s = store();
      await s.download(
        (await s.check() as Ok<ContentUpdate>).value,
        mobileDataOk: true,
      );

      cdn
        ..version = 2
        ..put('packs/a1_u1.json', pack('v2-is-longer'));
      corrupt.add(cdn.entries.single.remoteKey);
      final r = await s.download(
        (await s.check() as Ok<ContentUpdate>).value,
        mobileDataOk: true,
      );
      expect(r, isErr<ContentCorruptFailure>());
      expect((await s.installed())!.version, 1);
      expect(await s.readText('packs/a1_u1.json'), contains('v1'));
      expect(Directory('${tmp.path}/staging').listSync(), isEmpty);
    },
  );

  test('on mobile data the learner must say yes '
      'first («التعلم أوفلاين»)', () async {
    cdn.put('packs/a1_u1.json', pack('a1-u1'));
    network.kind = NetworkKind.mobile;
    final s = store();
    final update = (await s.check() as Ok<ContentUpdate>).value;
    expect(update.needsMobileDataOk, isTrue);
    expect(update.bytes, greaterThan(0));
    expect(
      await s.download(update, mobileDataOk: false),
      isErr<PermissionDeniedFailure>(),
    );
    expect(await s.installed(), isNull);
    expect(await s.download(update, mobileDataOk: true), isA<Ok<void>>());
  });

  test(
    'unchanged files are not downloaded again; unused ones are removed',
    () async {
      cdn
        ..put('packs/a1_u1.json', pack('a1-u1'))
        ..put('audio/old.m4a', [1, 2, 3], kind: 'audio');
      final s = store();
      await s.download(
        (await s.check() as Ok<ContentUpdate>).value,
        mobileDataOk: true,
      );

      cdn
        ..version = 2
        ..entries.removeWhere((e) => e.path == 'audio/old.m4a')
        ..put('audio/new.m4a', [4, 5, 6], kind: 'audio');
      requested.clear();
      final update = (await s.check() as Ok<ContentUpdate>).value;
      expect(update.missing.map((f) => f.path), ['audio/new.m4a']);
      await s.download(update, mobileDataOk: true);
      expect(requested.where((p) => p.contains('/files/')), hasLength(1));
      expect(await s.localPath('audio/old.m4a'), isNull);
      expect(Directory('${tmp.path}/files').listSync(), hasLength(2));
    },
  );

  test('a manifest with unsafe paths is refused as corrupt', () async {
    cdn.entries.add(
      ContentFile(
        path: '../evil.json',
        sha256: 'a' * 64,
        bytes: 1,
        kind: 'pack',
      ),
    );
    expect(await store().check(), isErr<ContentCorruptFailure>());
  });
}
