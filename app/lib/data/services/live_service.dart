import 'package:flutter/widgets.dart' show Widget;
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';

/// What kind of live class it is (P10 filter «دواير كلام»).
enum LiveKind {
  group,
  talk,
  course;

  static LiveKind fromServer(Object? raw) => switch (raw) {
    'talk' => talk,
    'course' => course,
    _ => group,
  };
}

/// A live class with a real teacher, 6 learners at most («اللايف 6 بالكتير»).
final class LiveClass {
  const new({
    required this.id,
    required this.titleAr,
    required this.titleDe,
    required this.level,
    required this.teacherName,
    required this.teacherRating,
    required this.startsAt,
    required this.seatsTaken,
    required this.priceGems,
    required this.booked,
    this.seatsMax = 6,
    this.kind = LiveKind.group,
    this.teacherBio = '',
    this.teacherStudents = 0,
  });

  /// P10: a group class, a talk circle, or a full course.
  final LiveKind kind;

  /// One line about the teacher, for the teacher sheet (P10).
  final String teacherBio;
  final int teacherStudents;

  final String id;
  final String titleAr;
  final String titleDe;
  final String level;
  final String teacherName;
  final double teacherRating;
  final DateTime startsAt;
  final int seatsTaken;
  final int seatsMax;

  /// 0 = free. Booking with gems is the one allowed exception (ADR-0004);
  /// free classes always exist («الجواهر للحاجات الاختيارية»).
  final int priceGems;
  final bool booked;

  bool isLive(DateTime now) =>
      !now.isBefore(startsAt) &&
      now.isBefore(startsAt.add(const Duration(minutes: 45)));
}

/// What the teacher marked after a class, for practice with Papo AI
/// («Papo AI مساحة آمنة»). Text only; no voice is kept for teachers («الصوت من
/// غير بصمة»).
final class TeacherNote {
  const new({
    required this.original,
    required this.fixed,
    required this.classTitleAr,
  });
  final String original;
  final String fixed;
  final String classTitleAr;
}

/// A seat in the live room.
final class RoomSeat {
  const new({
    required this.alias,
    required this.isTeacher,
    required this.micOn,
    required this.handUp,
    required this.isMe,
    this.level,
  });
  final String alias;
  final bool isTeacher;
  final bool micOn;
  final bool handUp;
  final bool isMe;

  /// The learner's level when the room knows it (P11 seat badge).
  final String? level;
}

/// The room's header (P11): class title, level and id, and how many seats
/// the teacher opened (6 at most, «اللايف 6 بالكتير»).
final class RoomInfo {
  const new({
    required this.classId,
    required this.titleAr,
    required this.level,
    required this.seatsMax,
    required this.isTeacher,
  });
  final String classId;
  final String titleAr;
  final String level;
  final int seatsMax;

  /// True when the signed-in user is this class's teacher.
  final bool isTeacher;
}

/// What can be said in the room chat: fixed phrases and reactions only, for
/// every age («أمان الرسايل»: no free-text chat under 18, and the room
/// mixes ages). The UI turns [id] into text.
enum RoomMessageKind { phrase, reaction }

final class RoomMessage {
  const new({
    required this.from,
    required this.kind,
    required this.id,
    required this.isMe,
    required this.isTeacher,
  });

  /// The sender's room alias, never the real name («أقل بيانات شخصية»).
  final String from;
  final RoomMessageKind kind;
  final String id;
  final bool isMe;
  final bool isTeacher;
}

/// Connection to the class's audio/video stage. ZEGOCLOUD sits behind
/// this interface (ADR-0011); the app never sees provider keys — the
/// backend hands out a short-lived join token.
abstract interface class LiveRoomConnection {
  RoomInfo get info;
  Stream<List<RoomSeat>> get seats;
  Stream<RoomMessage> get messages;

  /// Completes when the teacher ends the class for everyone.
  Future<void> get ended;
  Future<Result<void>> setMic({required bool on});
  Future<Result<void>> raiseHand({required bool up});
  Future<Result<void>> say(String phraseId);
  Future<Result<void>> react(String reactionId);

  /// Teacher only: tells every learner the class is over.
  Future<Result<void>> announceEnd();
  Future<void> leave();
}

/// Only the teacher is on camera; learners are audio only («أقل بيانات شخصية»).
abstract interface class LiveVideoSurface {
  /// The teacher's video, or null while the teacher's camera is off.
  Stream<Widget?> get teacherVideo;
}

/// A gift for the teacher («هدايا اللايف»): fixed price shown before sending,
/// no
/// randomness, no ranking, no advantage in class.
final class LiveGift {
  const new({
    required this.id,
    required this.nameAr,
    required this.priceGems,
    required this.icon,
  });
  final String id;
  final String nameAr;
  final int priceGems;

  /// `tea`, `flower` or `book`.
  final String icon;
}

/// Where a teacher's application stands (P13, ADR-0035).
enum TeacherStatus {
  none,
  pending,
  approved,
  rejected;

  static TeacherStatus fromServer(Object? raw) => switch (raw) {
    'pending' => pending,
    'approved' => approved,
    'rejected' => rejected,
    _ => none,
  };
}

/// What the teacher screen shows: the application, and for an approved
/// teacher their own upcoming classes.
final class TeacherState {
  const new({
    required this.status,
    this.name = '',
    this.note = '',
    this.classes = const [],
  });
  final TeacherStatus status;
  final String name;

  /// The Papo team's reason, on a rejection.
  final String note;
  final List<LiveClass> classes;
}

/// «السعر ظاهر وثابت»: a teacher picks one of these; free classes stay
/// (ADR-0004).
const List<int> classPrices = [0, 50, 100, 150, 200];
const List<String> classLevels = ['A1', 'A2', 'B1', 'B2'];

/// A class an approved teacher makes. [seatsMax] is 1–6
/// («اللايف 6 بالكتير»).
final class NewClass {
  const new({
    required this.titleAr,
    required this.level,
    required this.startsAt,
    required this.seatsMax,
    required this.priceGems,
    this.titleDe = '',
    this.kind = LiveKind.group,
  });
  final String titleAr;
  final String titleDe;
  final String level;
  final DateTime startsAt;
  final int seatsMax;
  final int priceGems;
  final LiveKind kind;
}

abstract interface class LiveService {
  /// The application and, once approved, the teacher's classes.
  Future<Result<TeacherState>> teacherState();

  /// Approved teachers only. `Err(CreateClassFailure)` names the bad field.
  Future<Result<LiveClass>> createClass(NewClass c);

  /// The class's own teacher only; the room closes for everyone.
  Future<Result<void>> endClass(String classId);
  Future<Result<List<LiveClass>>> classes();
  Future<Result<void>> book(String classId);
  Future<Result<void>> cancel(String classId);
  Future<Result<List<TeacherNote>>> notesFromLastClass();
  Future<Result<LiveRoomConnection>> join(String classId);
  Future<Result<void>> reportContent(String classId, String reason);

  /// «هدايا اللايف»: the fixed gift list, from the server.
  Future<Result<List<LiveGift>>> gifts();

  /// Sends a gift; the server takes the gems and records `gift_sent` only.
  /// [requestId] makes a retried tap count once.
  Future<Result<int>> sendGift(
    String classId,
    String giftId, {
    required String requestId,
  });

  /// P13: teacher application.
  Future<Result<void>> applyAsTeacher({
    required String name,
    required String levels,
    required String kinds,
    required String certificate,
  });
}

class NoBackendLiveService implements LiveService {
  const new();

  static const Err<Never> _off = Err(OfflineFailure());

  /// Live and teacher tools need the backend and ZEGOCLOUD; this build has
  /// neither, and the screens say so plainly.
  static const Err<Never> _notSetUp = Err(NotSetUpFailure());

  @override
  Future<Result<TeacherState>> teacherState() async => _notSetUp;
  @override
  Future<Result<LiveClass>> createClass(NewClass c) async => _notSetUp;
  @override
  Future<Result<void>> endClass(String classId) async => _notSetUp;
  @override
  Future<Result<List<LiveClass>>> classes() async => _off;
  @override
  Future<Result<void>> book(String classId) async => _off;
  @override
  Future<Result<void>> cancel(String classId) async => _off;
  @override
  Future<Result<List<TeacherNote>>> notesFromLastClass() async => _off;
  @override
  Future<Result<LiveRoomConnection>> join(String classId) async => _notSetUp;
  @override
  Future<Result<void>> reportContent(String classId, String reason) async =>
      _off;
  @override
  Future<Result<List<LiveGift>>> gifts() async => _off;
  @override
  Future<Result<int>> sendGift(
    String classId,
    String giftId, {
    required String requestId,
  }) async => _off;
  @override
  Future<Result<void>> applyAsTeacher({
    required String name,
    required String levels,
    required String kinds,
    required String certificate,
  }) async => _notSetUp;
}
