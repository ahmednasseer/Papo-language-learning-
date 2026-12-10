import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart' show Matcher, isA, isTrue;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_codec.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/repositories/gem_shop_repository.dart';
import 'package:papo/data/repositories/lesson_repository.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/data/services/audio_service.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/data/services/league_service.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/notification_service.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/data/services/sync_service.dart';
import 'package:papo/data/services/zego/zego_engine.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// Fakes for tests («interface وfake لكل Repository», «الوقت والنت fake»). No
/// mocks: each fake is a small,
/// honest implementation of the interface.

/// The curriculum source folder at the project root (ADR-0012): the same
/// files `tools/content/publish_content.py` uploads.
const String contentRoot = '../content';

/// The real unit 1 pack, read from the content folder (content is data).
ContentPack loadUnit1() => ContentCodec.decode(
  (jsonDecode(File('$contentRoot/packs/a1_u1.json').readAsStringSync()) as Map)
      .cast<String, Object?>(),
);

Lesson lessonById(String id) => loadUnit1().lessons[id]!;

/// Feeds pack JSON from disk, so widget tests need no asset bundle tricks.
class FilePackSource implements PackSource {
  const new({this.paths = const ['$contentRoot/packs/a1_u1.json']});
  final List<String> paths;

  @override
  Future<List<String>> readAll() async => [
    for (final p in paths) File(p).readAsStringSync(),
  ];
}

class FakeClock implements Clock {
  new(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

class SequentialIds implements IdGenerator {
  int _next = 0;

  @override
  String newId() => 'id-${_next++}';
}

/// Always returns the same id, to force a unique-constraint failure.
class RepeatingIds implements IdGenerator {
  @override
  String newId() => 'same-id';
}

class RecordingLogSink implements LogSink {
  final List<(String, String, Map<String, Object>)> lines = [];

  @override
  void write(String level, String message, Map<String, Object> fields) =>
      lines.add((level, message, fields));
}

/// Server stand-in. Remembers every event id it has stored, so a resent
/// event is acked again without being stored twice («UUID لكل حدث»).
class FakeSyncService implements SyncService {
  final Set<String> stored = {};
  final List<List<String>> batches = [];
  final Set<String> rejectIds = {};
  AppFailure? failWith;
  int? serverXp;
  bool deleted = false;

  @override
  Future<Result<SyncAck>> push(List<OutboxEvent> batch) async {
    batches.add([for (final e in batch) e.eventId]);
    final failure = failWith;
    if (failure != null) return Err(failure);
    final accepted = <String>[];
    final rejected = <String, String>{};
    for (final e in batch) {
      if (rejectIds.contains(e.eventId)) {
        rejected[e.eventId] = 'invalid';
      } else {
        stored.add(e.eventId);
        accepted.add(e.eventId);
      }
    }
    return Ok(
      SyncAck(acceptedIds: accepted, rejected: rejected, serverXp: serverXp),
    );
  }

  @override
  Future<Result<void>> deleteMyData() async {
    deleted = true;
    return const Ok(null);
  }
}

class FakeAudioService implements AudioService {
  new({this.available = true});
  final bool available;
  final List<String> played = [];
  final List<FeedbackSound> feedback = [];
  @override
  bool muted = false;

  @override
  Future<Result<void>> play(String audioId, {bool slow = false}) async {
    if (!available) return const Err(AudioUnavailableFailure());
    played.add(slow ? '$audioId@slow' : audioId);
    return const Ok(null);
  }

  @override
  Future<void> prepare(String audioId) async {}

  @override
  Future<void> playFeedback(FeedbackSound sound) async {
    if (!muted) feedback.add(sound);
  }

  @override
  Future<Result<void>> playFile(String path) async => const Ok(null);

  @override
  Future<Result<void>> playUrl(String url, {bool slow = false}) async =>
      const Ok(null);

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

class FakeRecorderService implements RecorderService {
  new({this.granted = false, this.grantOnRequest = true});
  bool granted;
  final bool grantOnRequest;
  int requests = 0;
  bool recording = false;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<MicPermission> requestPermission() async {
    requests++;
    granted = grantOnRequest;
    return granted ? MicPermission.granted : MicPermission.denied;
  }

  @override
  Future<Result<void>> start(String name) async {
    recording = true;
    return const Ok(null);
  }

  @override
  Future<Result<String>> stop() async {
    recording = false;
    return const Ok('/tmp/fake-recording.m4a');
  }

  @override
  Future<void> cancel() async => recording = false;

  @override
  Future<void> openSettings() async {}
}

class FakeNotificationService implements NotificationService {
  final List<LocalNotice> scheduled = [];
  int permissionAsks = 0;

  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return true;
  }

  @override
  Future<void> replaceAll(List<LocalNotice> notices) async {
    scheduled
      ..clear()
      ..addAll(notices);
  }

  @override
  Future<void> cancelAll() async => scheduled.clear();
}

/// Progress repository that always fails, for error-state tests.
class FailingProgressRepository implements ProgressRepository {
  new([this.failure = const StorageFailure()]);
  final AppFailure failure;

  @override
  Future<Result<ProgressSnapshot>> snapshot() async => Err(failure);

  @override
  Future<Result<LessonResult>> recordLessonFinished(
    LessonSession session,
  ) async => Err(failure);

  @override
  Future<Result<LessonResult>> lastResult(String lessonId) async =>
      Err(failure);

  @override
  Future<Result<LessonResult>> lastResultLike(String prefix) async =>
      Err(failure);
}

/// The content folder as if it were downloaded: every file listed, so
/// screens see an installed curriculum (ADR-0012).
class FolderContentFiles implements ContentFiles {
  const new([this.root = contentRoot]);
  final String root;

  @override
  Future<ContentManifest?> installed() async => ContentManifest(
    version: 1,
    files: [
      for (final f in Directory('$root/packs').listSync().whereType<File>())
        ContentFile(
          path: 'packs/${f.uri.pathSegments.last}',
          sha256: '0' * 64,
          bytes: f.lengthSync(),
          kind: f.path.contains('stories')
              ? 'stories'
              : f.path.contains('assessment')
              ? 'assessment'
              : 'pack',
        ),
    ],
  );

  @override
  Future<String?> readText(String path) async {
    final f = File('$root/$path');
    return f.existsSync() ? f.readAsStringSync() : null;
  }

  @override
  Future<String?> localPath(String path) async {
    final f = File('$root/$path');
    return f.existsSync() ? f.path : null;
  }
}

/// A CDN in memory: a manifest plus files by key («باقات المحتوى بـ hash»
/// tests).
final class FakeCdn {
  final Map<String, List<int>> files = {};
  int version = 1;
  final List<ContentFile> entries = [];

  void put(String path, List<int> bytes, {String kind = 'pack'}) {
    final sha = crypto.sha256.convert(bytes).toString();
    final entry = ContentFile(
      path: path,
      sha256: sha,
      bytes: bytes.length,
      kind: kind,
    );
    entries
      ..removeWhere((e) => e.path == path)
      ..add(entry);
    files[entry.remoteKey] = bytes;
  }

  String manifestJson() =>
      jsonEncode(ContentManifest(version: version, files: entries).toJson());
}

class FixedNetwork implements NetworkInfo {
  new(this.kind);
  NetworkKind kind;

  @override
  Future<NetworkKind> current() async => kind;
}

class FakeContentDownloader implements ContentDownloader {
  new({this.network = NetworkKind.wifi, this.bytes = 3000000});
  NetworkKind network;
  final int bytes;
  int downloads = 0;
  final List<int> progress = [];

  ContentUpdate _update() => ContentUpdate(
    manifest: const ContentManifest(version: 2, files: []),
    missing: [
      ContentFile(
        path: 'packs/a1_u1.json',
        sha256: 'a' * 64,
        bytes: bytes,
        kind: 'pack',
      ),
    ],
    network: network,
  );

  @override
  Future<Result<ContentUpdate>> check() async =>
      network == NetworkKind.none ? const Err(OfflineFailure()) : Ok(_update());

  @override
  Future<Result<void>> download(
    ContentUpdate update, {
    required bool mobileDataOk,
    DownloadProgress? onProgress,
  }) async {
    if (update.needsMobileDataOk && !mobileDataOk) {
      return const Err(PermissionDeniedFailure());
    }
    downloads++;
    for (final done in [0, bytes ~/ 2, bytes]) {
      progress.add(done);
      onProgress?.call(done, bytes);
    }
    return const Ok(null);
  }
}

/// Store billing stand-in: fixed offers, purchases pushed by the test.
class FakeBillingService implements BillingService {
  final StreamController<StorePurchase> _purchases =
      StreamController.broadcast();
  final List<String> bought = [];
  final List<String> finished = [];

  static const List<GemOffer> packs = [
    GemOffer(productId: 'papo_gems_100', gems: 100, price: 'EGP 49.99'),
    GemOffer(productId: 'papo_gems_500', gems: 500, price: 'EGP 199.99'),
  ];

  /// The store reports a payment (as Google Play would).
  void pay(String productId) => _purchases.add(
    StorePurchase(
      productId: productId,
      token: 'tok-$productId',
      platform: 'android',
    ),
  );

  @override
  Future<Result<List<PlanOffer>>> offers() async => const Ok([]);
  @override
  Future<Result<void>> buy(PlanOffer offer) async => const Ok(null);
  @override
  Future<void> manageSubscription() async {}
  @override
  Stream<String> get purchasedProductIds => const Stream.empty();
  @override
  Future<Result<List<GemOffer>>> gemOffers() async => const Ok(packs);
  @override
  Future<Result<void>> buyGems(GemOffer offer) async {
    bought.add(offer.productId);
    return const Ok(null);
  }

  @override
  Stream<StorePurchase> get gemPurchases => _purchases.stream;
  @override
  Future<void> finish(StorePurchase purchase) async =>
      finished.add(purchase.productId);
}

class FakeGemApi implements GemApi {
  new({this.parentConsent = false, this.creditOk = true});
  bool parentConsent;
  bool creditOk;
  int packsThisMonth = 0;
  int gems = 0;
  final List<String> verified = [];

  GemStatus _status(bool adult) => GemStatus(
    gems: gems,
    parentConsent: parentConsent,
    packsThisMonth: packsThisMonth,
    monthlyCap: adult ? null : 1,
  );

  @override
  Future<Result<GemStatus>> status({required bool adult}) async =>
      Ok(_status(adult));

  @override
  Future<Result<GemStatus>> giveParentConsent({required bool adult}) async {
    parentConsent = true;
    return Ok(_status(adult));
  }

  @override
  Future<Result<bool>> verify(StorePurchase p, {required bool adult}) async {
    verified.add(p.productId);
    if (creditOk) {
      packsThisMonth++;
      gems += p.productId == 'papo_gems_500' ? 500 : 100;
    }
    return Ok(creditOk);
  }
}

/// Live classes with gifts, all in memory.
class FakeLiveService extends NoBackendLiveService {
  new({this.room, this.list = const []});
  final LiveRoomConnection? room;

  /// Classes for the P10 list; empty = the offline state.
  List<LiveClass> list;
  final List<String> booked = [];
  final List<String> cancelled = [];

  @override
  Future<Result<List<LiveClass>>> classes() async =>
      list.isEmpty ? const Err(OfflineFailure()) : Ok(list);

  @override
  Future<Result<void>> book(String classId) async {
    booked.add(classId);
    return const Ok(null);
  }

  @override
  Future<Result<void>> cancel(String classId) async {
    cancelled.add(classId);
    return const Ok(null);
  }

  @override
  Future<Result<List<TeacherNote>>> notesFromLastClass() async => const Ok([
    TeacherNote(
      original: 'in Montag',
      fixed: 'am Montag',
      classTitleAr: 'التحيات',
    ),
  ]);
  int balance = 40;
  final List<String> giftsSent = [];

  static const List<LiveGift> giftList = [
    LiveGift(id: 'gift-tea', nameAr: 'كوباية شاي', priceGems: 10, icon: 'tea'),
    LiveGift(id: 'gift-book', nameAr: 'كتاب', priceGems: 100, icon: 'book'),
  ];

  @override
  Future<Result<LiveRoomConnection>> join(String classId) async =>
      room == null ? const Err(OfflineFailure()) : Ok(room!);

  @override
  Future<Result<List<LiveGift>>> gifts() async => const Ok(giftList);

  @override
  Future<Result<int>> sendGift(
    String classId,
    String giftId, {
    required String requestId,
  }) async {
    final g = giftList.firstWhere((x) => x.id == giftId);
    if (balance < g.priceGems) return const Err(NotEnoughGemsFailure());
    balance -= g.priceGems;
    giftsSent.add(giftId);
    return Ok(balance);
  }

  @override
  Future<Result<void>> reportContent(String classId, String reason) async =>
      const Ok(null);
}

/// ZEGO engine stand-in: records calls; the test pushes room events.
class FakeZegoEngine implements ZegoEngine {
  final StreamController<ZegoRoomEvent> _events = StreamController.broadcast();
  final List<String> calls = [];
  int loginCode = 0;
  String? lastToken;
  bool destroyed = false;

  void push(ZegoRoomEvent e) => _events.add(e);

  @override
  Stream<ZegoRoomEvent> get events => _events.stream;
  @override
  Future<void> create(int appId) async => calls.add('create:$appId');
  @override
  Future<int> login({
    required String roomId,
    required String userId,
    required String userName,
    required String token,
    required int maxMembers,
  }) async {
    calls.add('login:$roomId:$userName:$maxMembers');
    lastToken = token;
    return loginCode;
  }

  @override
  Future<void> logout(String roomId) async => calls.add('logout');
  @override
  Future<void> renewToken(String roomId, String token) async {
    calls.add('renew');
    lastToken = token;
  }

  @override
  Future<void> startPublishing(String streamId, {required bool camera}) async =>
      calls.add('publish:$streamId:camera=$camera');
  @override
  Future<void> stopPublishing() async => calls.add('stopPublish');
  @override
  Future<void> muteMic({required bool mute}) async => calls.add('mute:$mute');
  @override
  Future<void> startPlaying(String streamId, {int? viewId}) async =>
      calls.add('play:$streamId:${viewId ?? '-'}');
  @override
  Future<void> stopPlaying(String streamId) async =>
      calls.add('stopPlay:$streamId');
  @override
  Future<int> sendCommand(String roomId, String command) async {
    calls.add('cmd:$command');
    return 0;
  }

  @override
  Future<Widget?> createView(void Function(int viewId) onViewId) async {
    onViewId(7);
    return null;
  }

  @override
  Future<void> destroy() async {
    destroyed = true;
    await _events.close();
  }
}

/// `Err` whose failure is an [F] (Result has no value equality).
Matcher isErr<F extends AppFailure>([bool Function(F f)? where]) =>
    isA<Err<Object?>>().having(
      (e) => e.failure is F && (where == null || where(e.failure as F)),
      'failure is $F',
      isTrue,
    );

/// Papo AI with a scripted friend reply («Papo صاحبك مش أداة»). [access] is
/// what the server says about today (ADR-0020).
class FakeAiService implements AiService {
  new({
    this.access = const FeatureAccess(reason: AccessReason.trial),
    this.consented = true,
    this.reply = const AiReply(
      textDe: 'Oh nein, du bist müde! Hast du viel gearbeitet?',
      textAr: 'لا! إنت تعبان؟ اشتغلت كتير؟',
      mood: 'sad',
      corrections: [
        AiCorrection(
          original: 'in Montag',
          fixed: 'am Montag',
          ruleAr: 'مع أيام الأسبوع بنقول am.',
        ),
      ],
    ),
  });

  FeatureAccess access;
  bool consented;
  final AiReply reply;
  final List<String> sent = [];
  int unlocks = 0;
  int reports = 0;

  @override
  Future<AiStatus> status() async => AiStatus(
    availability: !consented
        ? AiAvailability.needsConsent
        : access.open
        ? AiAvailability.available
        : AiAvailability.needsGems,
    providerName: 'Fake AI GmbH',
    turnsLeft: 20,
    access: access,
  );

  @override
  Future<Result<AiReply>> send({
    required String scenario,
    required String level,
    required List<AiTurn> history,
    String? imageBase64,
  }) async {
    sent.add('$scenario:${history.last.text}');
    return Ok(reply);
  }

  @override
  Future<Result<String>> transcribe(String audioBase64) async =>
      const Ok('Ich bin müde.');

  @override
  Future<Result<List<AiCorrection>>> sessionReview(
    List<AiTurn> history,
  ) async => Ok(reply.corrections);

  @override
  Future<Result<void>> reportReply(
    String replyText, {
    required bool wrongCorrection,
  }) async {
    reports++;
    return const Ok(null);
  }

  @override
  Future<Result<void>> unlockToday() async {
    unlocks++;
    access = const FeatureAccess(reason: AccessReason.paid);
    return const Ok(null);
  }

  @override
  Future<Result<void>> giveConsent(int version) async {
    consented = true;
    return const Ok(null);
  }

  @override
  Future<Result<void>> withdrawConsent() async => const Ok(null);
}

/// One lesson of unit 1 cut down to the given items, keeping its id, so a
/// test reaches one exercise without walking the whole lesson.
class OnlyItemsLessons implements LessonRepository {
  new(this.from, this.ids);

  final String from;
  final List<String> ids;
  final _real = PackLessonRepository(
    source: const FilePackSource(),
    showDrafts: true,
    logger: AppLogger(),
    decodeOffMainIsolate: false,
  );

  @override
  Future<Result<List<ContentPack>>> packs() => _real.packs();

  @override
  Future<Result<Lesson>> lesson(String lessonId) async {
    final r = await _real.lesson(from);
    if (r case Ok(:final value)) {
      return Ok(
        Lesson(
          id: lessonId,
          kind: value.kind,
          titleAr: value.titleAr,
          titleDe: value.titleDe,
          minutes: value.minutes,
          canDoAr: value.canDoAr,
          canDoDe: value.canDoDe,
          tomorrowAr: value.tomorrowAr,
          newWords: value.newWords,
          items: [
            for (final id in ids) value.items.firstWhere((i) => i.id == id),
          ],
        ),
      );
    }
    return r;
  }
}

/// A league the learner joined, with them in [rank].
class FakeLeagueService implements LeagueService {
  new({this.rank = 4});

  final int rank;

  @override
  Future<Result<LeagueStanding>> standing() async => Ok(
    LeagueStanding(
      tierAr: 'دوري الفضة',
      daysLeft: 3,
      promotionSpots: 7,
      entries: [
        for (var i = 1; i <= 10; i++)
          LeagueEntry(alias: 'م$i', xp: 300 - i * 10, isMe: i == rank),
      ],
    ),
  );

  @override
  Future<Result<void>> join() async => const Ok(null);

  @override
  Future<Result<void>> leave() async => const Ok(null);
}

/// Sign-in can run here, but nobody is signed in: the sign-in buttons show.
class SignedOutAuth implements AuthService {
  @override
  bool get available => true;
  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get changes => const Stream.empty();
  @override
  Future<Result<AuthUser>> signInWithGoogle() async =>
      const Err(OfflineFailure());
  @override
  Future<Result<AuthUser>> signInWithFacebook() async =>
      const Err(OfflineFailure());
  @override
  Future<Result<AuthUser>> signInWithApple() async =>
      const Err(OfflineFailure());
  @override
  Future<String?> idToken() async => null;
  @override
  Future<void> signOut() async {}
  @override
  Future<Result<void>> deleteAccount() async => const Err(OfflineFailure());
}
