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
import 'package:papo/data/services/admin_service.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/data/services/audio_service.dart';
import 'package:papo/data/services/billing_service.dart';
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

/// Live classes with gifts, all in memory; also the teacher's side
/// (apply, wait, create, enter as teacher, end) so every live journey runs
/// without a backend («مفيش مسار مقطوع»).
class FakeLiveService extends NoBackendLiveService {
  new({
    this.room,
    this.list = const [],
    this.teacher = const TeacherState(status: TeacherStatus.none),
    this.joinFailure = const OfflineFailure(),
    this.now,
  });
  final LiveRoomConnection? room;

  /// What `join` fails with when there is no room (default: no network).
  final AppFailure joinFailure;

  /// The teacher side of this signed-in user.
  TeacherState teacher;
  final List<String> ended = [];
  DateTime Function()? now;
  int _ids = 0;

  /// The room the teacher entered, so a test can look inside.
  FakeLiveRoom? teacherRoom;

  @override
  Future<Result<TeacherState>> teacherState() async => Ok(teacher);

  @override
  Future<Result<void>> applyAsTeacher({
    required String name,
    required String levels,
    required String kinds,
    required String certificate,
  }) async {
    teacher = TeacherState(status: TeacherStatus.pending, name: name);
    return const Ok(null);
  }

  @override
  Future<Result<LiveClass>> createClass(NewClass c) async {
    if (teacher.status != TeacherStatus.approved) {
      return const Err(PermissionDeniedFailure());
    }
    if (c.seatsMax < 1 || c.seatsMax > 6) {
      return const Err(CreateClassFailure(CreateClassRefusal.seats));
    }
    if (teacher.classes.any(
      (x) => x.startsAt.difference(c.startsAt).inMinutes.abs() < 45,
    )) {
      return const Err(CreateClassFailure(CreateClassRefusal.overlap));
    }
    final made = LiveClass(
      id: 'new${++_ids}',
      titleAr: c.titleAr,
      titleDe: c.titleDe,
      level: c.level,
      teacherName: teacher.name,
      teacherRating: 0,
      startsAt: c.startsAt,
      seatsTaken: 0,
      seatsMax: c.seatsMax,
      priceGems: c.priceGems,
      booked: false,
      kind: c.kind,
    );
    teacher = TeacherState(
      status: teacher.status,
      name: teacher.name,
      classes: [...teacher.classes, made]
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
    );
    return Ok(made);
  }

  @override
  Future<Result<void>> endClass(String classId) async {
    ended.add(classId);
    teacher = TeacherState(
      status: teacher.status,
      name: teacher.name,
      classes: [
        for (final c in teacher.classes)
          if (c.id != classId) c,
      ],
    );
    return const Ok(null);
  }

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
  Future<Result<LiveRoomConnection>> join(String classId) async {
    final mine = teacher.classes.where((c) => c.id == classId).firstOrNull;
    if (mine != null) {
      return Ok(
        teacherRoom = FakeLiveRoom.teaching(
          RoomInfo(
            classId: mine.id,
            titleAr: mine.titleAr,
            level: mine.level,
            seatsMax: mine.seatsMax,
            isTeacher: true,
          ),
          teacherName: teacher.name,
        ),
      );
    }
    final r = room;
    return r == null ? Err(joinFailure) : Ok(r);
  }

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

/// A live room in memory: seats, the fixed-phrase chat and reactions, and
/// the teacher ending the class.
class FakeLiveRoom implements LiveRoomConnection {
  new({
    this.info = const RoomInfo(
      classId: 'c1',
      titleAr: 'اطلب أكلك في مطعم',
      level: 'A1',
      seatsMax: 6,
      isTeacher: false,
    ),
    List<RoomSeat>? seats,
    List<RoomMessage> history = const [],
  }) : _seats = seats ?? lookSeats,
       _history = history;

  /// The teacher's own room: only the teacher is there at first.
  factory teaching(RoomInfo info, {required String teacherName}) =>
      FakeLiveRoom(
        info: info,
        seats: [
          RoomSeat(
            alias: teacherName,
            isTeacher: true,
            micOn: false,
            handUp: false,
            isMe: true,
          ),
        ],
      );

  /// A teacher, four learners and me, as in the P11 design.
  static const List<RoomSeat> lookSeats = [
    RoomSeat(
      alias: 'م. سارة',
      isTeacher: true,
      micOn: true,
      handUp: false,
      isMe: false,
    ),
    RoomSeat(
      alias: 'نور',
      isTeacher: false,
      micOn: false,
      handUp: true,
      isMe: false,
      level: 'A1',
    ),
    RoomSeat(
      alias: 'Ahmed',
      isTeacher: false,
      micOn: true,
      handUp: false,
      isMe: false,
      level: 'A2',
    ),
    RoomSeat(
      alias: 'رنا',
      isTeacher: false,
      micOn: false,
      handUp: false,
      isMe: false,
      level: 'A1',
    ),
    RoomSeat(
      alias: 'learner-5',
      isTeacher: false,
      micOn: false,
      handUp: false,
      isMe: true,
      level: 'A1',
    ),
  ];

  @override
  final RoomInfo info;
  List<RoomSeat> _seats;
  final List<RoomMessage> _history;
  final StreamController<List<RoomSeat>> _seatEvents =
      StreamController.broadcast();
  final StreamController<RoomMessage> _messages = StreamController.broadcast();
  final Completer<void> _ended = Completer<void>();
  final List<String> said = [];
  final List<String> reactions = [];
  bool left = false;
  bool announcedEnd = false;

  @override
  Stream<List<RoomSeat>> get seats async* {
    yield _seats;
    yield* _seatEvents.stream;
  }

  @override
  Stream<RoomMessage> get messages async* {
    for (final m in _history) {
      yield m;
    }
    yield* _messages.stream;
  }

  @override
  Future<void> get ended => _ended.future;

  /// The teacher ends the class (a test plays the teacher).
  void endByTeacher() {
    if (!_ended.isCompleted) _ended.complete();
  }

  void _me(RoomSeat Function(RoomSeat) change) {
    _seats = [for (final s in _seats) s.isMe ? change(s) : s];
    _seatEvents.add(_seats);
  }

  @override
  Future<Result<void>> setMic({required bool on}) async {
    _me(
      (s) => RoomSeat(
        alias: s.alias,
        isTeacher: s.isTeacher,
        micOn: on,
        handUp: s.handUp,
        isMe: true,
        level: s.level,
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> raiseHand({required bool up}) async {
    _me(
      (s) => RoomSeat(
        alias: s.alias,
        isTeacher: s.isTeacher,
        micOn: s.micOn,
        handUp: up,
        isMe: true,
        level: s.level,
      ),
    );
    return const Ok(null);
  }

  RoomMessage _mine(RoomMessageKind kind, String id) => RoomMessage(
    from: _seats.firstWhere((s) => s.isMe).alias,
    kind: kind,
    id: id,
    isMe: true,
    isTeacher: info.isTeacher,
  );

  @override
  Future<Result<void>> say(String phraseId) async {
    said.add(phraseId);
    _messages.add(_mine(RoomMessageKind.phrase, phraseId));
    return const Ok(null);
  }

  @override
  Future<Result<void>> react(String reactionId) async {
    reactions.add(reactionId);
    _messages.add(_mine(RoomMessageKind.reaction, reactionId));
    return const Ok(null);
  }

  @override
  Future<Result<void>> announceEnd() async {
    announcedEnd = true;
    endByTeacher();
    return const Ok(null);
  }

  @override
  Future<void> leave() async => left = true;
}

/// The Papo team's side: teacher applications in memory. Approving
/// changes [live]'s teacher state, so the whole journey runs in one test.
class FakeAdminService implements AdminService {
  new({this.admin = true, this.live, List<TeacherApplicationView>? list})
    : list = list ?? [];
  final bool admin;
  final FakeLiveService? live;
  final List<TeacherApplicationView> list;
  final List<(String, bool, String)> decisions = [];

  @override
  Future<bool> isAdmin() async => admin;

  @override
  Future<Result<List<TeacherApplicationView>>> applications() async =>
      admin ? Ok(List.of(list)) : const Err(PermissionDeniedFailure());

  @override
  Future<Result<void>> decide(
    String userId, {
    required bool approve,
    String note = '',
  }) async {
    if (!admin) return const Err(PermissionDeniedFailure());
    decisions.add((userId, approve, note));
    final i = list.indexWhere((a) => a.userId == userId);
    if (i >= 0) {
      final a = list[i];
      list[i] = TeacherApplicationView(
        userId: a.userId,
        name: a.name,
        levels: a.levels,
        kinds: a.kinds,
        certificate: a.certificate,
        status: approve ? TeacherStatus.approved : TeacherStatus.rejected,
        appliedAt: a.appliedAt,
      );
    }
    final l = live;
    if (l != null) {
      l.teacher = TeacherState(
        status: approve ? TeacherStatus.approved : TeacherStatus.rejected,
        name: l.teacher.name,
        note: note,
      );
    }
    return const Ok(null);
  }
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
