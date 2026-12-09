import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';

/// A friend as other friends see them. Streak and XP are visible to
/// friends only («السلسلة للأصحاب بس»).
final class Friend {
  const new({
    required this.id,
    required this.alias,
    required this.streak,
    required this.weekXp,
  });
  final String id;
  final String alias;
  final int streak;
  final int weekXp;
}

final class ChatMessage {
  const new({
    required this.id,
    required this.fromMe,
    required this.text,
    required this.sentAt,
    this.correction,
  });
  final String id;
  final bool fromMe;
  final String text;
  final DateTime sentAt;

  /// Papo's calm correction of the German, if any.
  final String? correction;
}

/// Friends and messages (P7), served by the backend.
/// - Adding is by invite link or QR only, never by phone number («إضافة الأصحاب
/// بلينك»).
/// - Cooperation first: cheers and shared goals («التعاون أساس»).
/// - Free-text chat is adults-only, filtered in Arabic and German, with
///   report and block on every conversation («أمان الرسايل»).
abstract interface class SocialService {
  Future<Result<Uri>> inviteLink();
  Future<Result<List<Friend>>> friends();
  Future<Result<void>> cheer(String friendId);
  Future<Result<List<ChatMessage>>> messages(String friendId);
  Future<Result<ChatMessage>> send(String friendId, String text);
  Future<Result<void>> report(String friendId, {String? messageId});
  Future<Result<void>> block(String friendId);
}

class NoBackendSocialService implements SocialService {
  const new();

  static const Err<Never> _off = Err(OfflineFailure());

  @override
  Future<Result<Uri>> inviteLink() async => _off;
  @override
  Future<Result<List<Friend>>> friends() async => _off;
  @override
  Future<Result<void>> cheer(String friendId) async => _off;
  @override
  Future<Result<List<ChatMessage>>> messages(String friendId) async => _off;
  @override
  Future<Result<ChatMessage>> send(String friendId, String text) async => _off;
  @override
  Future<Result<void>> report(String friendId, {String? messageId}) async =>
      _off;
  @override
  Future<Result<void>> block(String friendId) async => _off;
}
