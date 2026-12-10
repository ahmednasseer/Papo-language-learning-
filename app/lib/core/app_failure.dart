/// Closed set of failures («أخطاء AppFailure»). Every case maps to a kind
/// Arabic message
/// in the UI layer (`failureMessage`), never blaming the learner («التعليق على
/// الشغل مش الشخص»).
sealed class AppFailure {
  const new();
}

/// Local database read or write failed.
final class StorageFailure extends AppFailure {
  const new();
}

/// The requested lesson or content pack is not on the device.
final class ContentMissingFailure extends AppFailure {
  const new(this.contentId);
  final String contentId;
}

/// A content pack failed its checks and was not used («باقات المحتوى بـ hash»).
final class ContentCorruptFailure extends AppFailure {
  const new();
}

/// The learner said no to a permission (microphone, notifications).
final class PermissionDeniedFailure extends AppFailure {
  const new();
}

/// Signing in did not finish: cancelled, or the provider said no.
final class SignInFailure extends AppFailure {
  const new({this.cancelled = false});
  final bool cancelled;
}

/// No network. Only sync and Papo AI ever need it («التعلم أوفلاين»).
final class OfflineFailure extends AppFailure {
  const new();
}

/// Audio for this item is not downloaded yet («الصوت من CDN»).
final class AudioUnavailableFailure extends AppFailure {
  const new();
}

/// Anything we did not foresee. Logged, shown as a calm generic message.
final class UnexpectedFailure extends AppFailure {
  const new();
}

/// Papo AI's free daily budget is used up; it comes back tomorrow
/// (ADR-0010). Never shown as the learner's fault.
final class DailyLimitFailure extends AppFailure {
  const new();
}

/// Why a gem pack cannot be bought right now («الفلوس والصغيرين», ADR-0009).
enum PurchaseBlock { needsParentConsent, monthlyCap }

final class PurchaseBlockedFailure extends AppFailure {
  const new(this.reason);
  final PurchaseBlock reason;
}

/// The server balance is too low for a gift or a booking.
final class NotEnoughGemsFailure extends AppFailure {
  const new();
}

/// A service this build was made without (no backend URL, no ZEGOCLOUD
/// app): the screen says what is missing and what to do instead
/// («مفيش مسار مقطوع»).
final class NotSetUpFailure extends AppFailure {
  const new();
}

/// Why the server refused a new live class; each has its own message.
enum CreateClassRefusal { title, level, time, seats, price, overlap }

final class CreateClassFailure extends AppFailure {
  const new(this.reason);
  final CreateClassRefusal reason;
}
