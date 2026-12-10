import 'package:intl/intl.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/l10n/gen/app_localizations.dart';

/// Kind Arabic message for every failure («أخطاء AppFailure»). Exhaustive
/// switch, so a new
/// failure type does not compile until it has a message.
String failureMessage(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      StorageFailure() => l10n.failureStorage,
      ContentMissingFailure() => l10n.failureContent,
      ContentCorruptFailure() => l10n.failureContentCorrupt,
      PermissionDeniedFailure() => l10n.failurePermission,
      SignInFailure(cancelled: true) => l10n.failureSignInCancelled,
      SignInFailure() => l10n.failureSignIn,
      OfflineFailure() => l10n.failureOffline,
      AudioUnavailableFailure() => l10n.failureAudio,
      UnexpectedFailure() => l10n.failureUnexpected,
      DailyLimitFailure() => l10n.failureDailyLimit,
      PurchaseBlockedFailure(reason: PurchaseBlock.needsParentConsent) =>
        l10n.failureNeedsParent,
      PurchaseBlockedFailure(reason: PurchaseBlock.monthlyCap) =>
        l10n.failureMonthlyCap,
      NotEnoughGemsFailure() => l10n.failureNotEnoughGems,
      NotSetUpFailure() => l10n.failureNotSetUp,
      CreateClassFailure(:final reason) => switch (reason) {
        CreateClassRefusal.title => l10n.classRefusedTitle,
        CreateClassRefusal.level => l10n.classRefusedLevel,
        CreateClassRefusal.time => l10n.classRefusedTime,
        CreateClassRefusal.seats => l10n.classRefusedSeats,
        CreateClassRefusal.price => l10n.classRefusedPrice,
        CreateClassRefusal.overlap => l10n.classRefusedOverlap,
      },
    };

/// «شكل الأرقام متثبّت»: digits are pinned explicitly. Papo shows Western
/// digits in Egypt
/// and the Gulf, matching the designs (🔵, change per country with data).
abstract final class PapoNumbers {
  static final NumberFormat _grouped = NumberFormat('#,##0', 'en');

  static String format(int value) => _grouped.format(value);
}
