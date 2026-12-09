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
  });
  final String alias;
  final bool isTeacher;
  final bool micOn;
  final bool handUp;
  final bool isMe;
}

/// Connection to the class's audio/video stage. ZEGOCLOUD sits behind
/// this interface (ADR-0011); the app never sees provider keys — the
/// backend hands out a short-lived join token.
abstract interface class LiveRoomConnection {
  Stream<List<RoomSeat>> get seats;
  Future<Result<void>> setMic({required bool on});
  Future<Result<void>> raiseHand({required bool up});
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

/// What an approved teacher sees (P13). Mistake text only, never voice
/// («الصوت من غير بصمة»).
final class TeacherDashboard {
  const new({
    required this.nextClassTitleAr,
    required this.nextClassAt,
    required this.nextClassSeats,
    required this.suggestionAr,
    required this.recurringMistakes,
    required this.correctionsToReview,
  });
  final String nextClassTitleAr;
  final DateTime? nextClassAt;
  final int nextClassSeats;

  /// e.g. "3 من 4 بيغلطوا في مكان الفعل (V2). خليها أول 10 دقايق."
  final String suggestionAr;
  final List<(String, int)> recurringMistakes;

  /// Corrections learners disputed, for teacher review («مراجعة تانية للتصحيح»,
  /// «خبير يراجع شرح القواعد»).
  final int correctionsToReview;
}

abstract interface class LiveService {
  /// `Err` unless the signed-in user is an approved teacher.
  Future<Result<TeacherDashboard>> dashboard();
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

  @override
  Future<Result<TeacherDashboard>> dashboard() async => _off;
  @override
  Future<Result<List<LiveClass>>> classes() async => _off;
  @override
  Future<Result<void>> book(String classId) async => _off;
  @override
  Future<Result<void>> cancel(String classId) async => _off;
  @override
  Future<Result<List<TeacherNote>>> notesFromLastClass() async => _off;
  @override
  Future<Result<LiveRoomConnection>> join(String classId) async => _off;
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
  }) async => _off;
}
