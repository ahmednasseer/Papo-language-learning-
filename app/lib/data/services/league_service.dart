import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';

final class LeagueEntry {
  const new({required this.alias, required this.xp, required this.isMe});

  /// Under-18s and anyone who prefers it appear with an alias («دوري آمن»).
  final String alias;
  final int xp;
  final bool isMe;
}

final class LeagueStanding {
  const new({
    required this.tierAr,
    required this.daysLeft,
    required this.entries,
    required this.promotionSpots,
  });
  final String tierAr;
  final int daysLeft;
  final List<LeagueEntry> entries;

  /// Top N move up. There is no relegation zone («دوري آمن»).
  final int promotionSpots;
}

/// Weekly groups of about 30 learners at the same level («الدوري اختياري»,
/// «دوري آمن»).
/// Served by the backend; XP from repeats counts up to 30% and boosts never
/// count («XP عادل», «مفيش boosts في الدوري») — the server applies that.
abstract interface class LeagueService {
  Future<Result<LeagueStanding>> standing();
  Future<Result<void>> join();
  Future<Result<void>> leave();
}

class NoBackendLeagueService implements LeagueService {
  const new();

  @override
  Future<Result<LeagueStanding>> standing() async =>
      const Err(OfflineFailure());
  @override
  Future<Result<void>> join() async => const Err(OfflineFailure());
  @override
  Future<Result<void>> leave() async => const Ok(null);
}
