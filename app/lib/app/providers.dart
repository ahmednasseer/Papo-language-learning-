import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/core/app_config.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/data/content/assessment_codec.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/outbox/outbox_syncer.dart';
import 'package:papo/data/repositories/assessment_repository.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/data/repositories/gem_shop_repository.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/data/repositories/lesson_repository.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/data/repositories/recordings_repository.dart';
import 'package:papo/data/repositories/settings_repository.dart';
import 'package:papo/data/repositories/stories_repository.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/data/services/audio_service.dart';
import 'package:papo/data/services/auth_service.dart';
import 'package:papo/data/services/admin_service.dart';
import 'package:papo/data/services/aws_live_service.dart';
import 'package:papo/data/services/aws_sync_service.dart';
import 'package:papo/data/services/billing_service.dart';
import 'package:papo/data/services/export_service.dart';
import 'package:papo/data/services/league_service.dart';
import 'package:papo/data/services/live_service.dart';
import 'package:papo/data/services/network_info.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/data/services/social_service.dart';
import 'package:papo/data/services/sync_service.dart';
import 'package:papo/data/services/zego/zego_engine.dart';
import 'package:papo/domain/models/assessment.dart';
import 'package:path_provider/path_provider.dart';

/// Composition root («الاعتماديات من الـ constructor»). Classes take their
/// dependencies in plain
/// constructors; this file is the only place that knows how they connect.
/// Tests override these providers with fakes from `testing/` («interface وfake لكل Repository»).

/// Set to true by `bootstrap` once Firebase initialised (ADR-0007).
final firebaseReadyProvider = Provider<bool>((ref) => false);

final loggerProvider = Provider<AppLogger>((ref) => AppLogger());

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final idGeneratorProvider = Provider<IdGenerator>(
  (ref) => const UuidGenerator(),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

final outboxStoreProvider = Provider<OutboxStore>(
  (ref) => OutboxStore(ref.watch(databaseProvider)),
);

final authServiceProvider = Provider<AuthService>((ref) {
  if (!ref.watch(firebaseReadyProvider)) return const OfflineAuthService();
  return FirebaseAuthService(logger: ref.watch(loggerProvider));
});

final syncServiceProvider = Provider<SyncService>((ref) {
  if (!AppConfig.hasBackend) return const NoBackendSyncService();
  return AwsSyncService(
    baseUrl: Uri.parse(AppConfig.apiBaseUrl),
    auth: ref.watch(authServiceProvider),
    logger: ref.watch(loggerProvider),
    appBuild: AppConfig.appBuild,
  );
});

final outboxSyncerProvider = Provider<OutboxSyncer>(
  (ref) => OutboxSyncer(
    store: ref.watch(outboxStoreProvider),
    service: ref.watch(syncServiceProvider),
    logger: ref.watch(loggerProvider),
  ),
);

/// Bumped after a new curriculum version is installed, so everything that
/// read content reads it again (ADR-0012).
class ContentVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final contentVersionProvider = NotifierProvider<ContentVersion, int>(
  ContentVersion.new,
);

/// The downloaded curriculum (ADR-0012, «الصوت من CDN», «باقات المحتوى بـ
/// hash»). Without a CDN
/// (backend not deployed yet) there is nothing to download.
final contentStoreProvider = Provider<ContentStore?>((ref) {
  if (AppConfig.cdnBaseUrl.isEmpty) return null;
  final base = AppConfig.cdnBaseUrl.endsWith('/')
      ? AppConfig.cdnBaseUrl
      : '${AppConfig.cdnBaseUrl}/';
  return ContentStore(
    root: () async =>
        Directory('${(await getApplicationSupportDirectory()).path}/content'),
    cdnBase: Uri.parse(base),
    network: const ConnectivityNetworkInfo(),
    logger: ref.watch(loggerProvider),
  );
});

final contentFilesProvider = Provider<ContentFiles>(
  (ref) => ref.watch(contentStoreProvider) ?? const NoContent(),
);

final contentDownloaderProvider = Provider<ContentDownloader>(
  (ref) => ref.watch(contentStoreProvider) ?? const NoContent(),
);

final packSourceProvider = Provider<PackSource>(
  (ref) => DownloadedPackSource(ref.watch(contentFilesProvider)),
);

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  ref.watch(contentVersionProvider);
  return PackLessonRepository(
    source: ref.watch(packSourceProvider),
    // «المحتوى المعتمد بس يوصل»: drafts only in debug builds (ADR-0033).
    showDrafts: kDebugMode,
    logger: ref.watch(loggerProvider),
  );
});

final learnerStoreProvider = Provider<LearnerStore>(
  (ref) => LearnerStore(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(loggerProvider),
  ),
);

final learnerRepositoryProvider = Provider<LearnerRepository>(
  (ref) => ref.watch(learnerStoreProvider),
);

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => LocalProgressRepository(
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxStoreProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    logger: ref.watch(loggerProvider),
    learner: ref.watch(learnerStoreProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(
    db: ref.watch(databaseProvider),
    logger: ref.watch(loggerProvider),
  ),
);

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = JustAudioService(
    locator: ContentAudioLocator(files: ref.watch(contentFilesProvider)),
    logger: ref.watch(loggerProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final recorderServiceProvider = Provider<RecorderService>(
  (ref) => DeviceRecorderService(logger: ref.watch(loggerProvider)),
);

final recordingsRepositoryProvider = Provider<RecordingsRepository>(
  (ref) => LocalRecordingsRepository(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(loggerProvider),
  ),
);

final economyRepositoryProvider = Provider<EconomyRepository>(
  (ref) => LocalEconomyRepository(
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxStoreProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    logger: ref.watch(loggerProvider),
    hasBackend: AppConfig.hasBackend,
  ),
);

final billingServiceProvider = Provider<BillingService>(
  (ref) => StoreBillingService(logger: ref.watch(loggerProvider)),
);

/// Gem packs through store billing, credited by the server (ADR-0009).
final gemShopRepositoryProvider = Provider<GemShopRepository>((ref) {
  final repo = GemShopRepository(
    billing: ref.watch(billingServiceProvider),
    api: AppConfig.hasBackend
        ? AwsGemApi(
            baseUrl: Uri.parse(AppConfig.apiBaseUrl),
            auth: ref.watch(authServiceProvider),
            logger: ref.watch(loggerProvider),
          )
        : const NoBackendGemApi(),
    logger: ref.watch(loggerProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final gemCreditedProvider = StreamProvider<int>(
  (ref) => ref.watch(gemShopRepositoryProvider).credited,
);

final assessmentRepositoryProvider = Provider<AssessmentRepository>(
  (ref) => LocalAssessmentRepository(
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxStoreProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    logger: ref.watch(loggerProvider),
  ),
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => DeviceExportService(logger: ref.watch(loggerProvider)),
);

/// Held-out items for «اعرف مستواك» and the practice exam («بطاقة بيانات
/// السؤال»).
final assessmentContentProvider = FutureProvider<AssessmentContent>((
  ref,
) async {
  ref.watch(contentVersionProvider);
  const path = 'packs/assessment_a1.json';
  final raw = await ref.watch(contentFilesProvider).readText(path);
  if (raw == null) throw const ContentMissingException(path);
  return AssessmentCodec.decode(
    (jsonDecode(raw) as Map).cast<String, Object?>(),
  );
});

final storiesRepositoryProvider = Provider<StoriesRepository>(
  (ref) => LocalStoriesRepository(
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxStoreProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    logger: ref.watch(loggerProvider),
    learner: ref.watch(learnerStoreProvider),
    files: ref.watch(contentFilesProvider),
  ),
);

/// League, friends, live classes and Papo AI need the backend; until it is
/// deployed they answer "offline" and the screens say so honestly.
final leagueServiceProvider = Provider<LeagueService>(
  (ref) => const NoBackendLeagueService(),
);

final socialServiceProvider = Provider<SocialService>(
  (ref) => const NoBackendSocialService(),
);

final aiServiceProvider = Provider<AiService>((ref) {
  if (!AppConfig.hasBackend) return const NoBackendAiService();
  return AwsAiService(
    baseUrl: Uri.parse(AppConfig.apiBaseUrl),
    auth: ref.watch(authServiceProvider),
    logger: ref.watch(loggerProvider),
  );
});

/// ZEGOCLOUD behind `LiveRoomConnection` (ADR-0011).
final zegoEngineFactoryProvider = Provider<ZegoEngine Function()>(
  (ref) => ExpressZegoEngine.new,
);

final liveServiceProvider = Provider<LiveService>((ref) {
  if (!AppConfig.hasBackend) return const NoBackendLiveService();
  return AwsLiveService(
    baseUrl: Uri.parse(AppConfig.apiBaseUrl),
    auth: ref.watch(authServiceProvider),
    logger: ref.watch(loggerProvider),
    engineFactory: ref.watch(zegoEngineFactoryProvider),
  );
});

/// Teacher applications for the Papo team (ADR-0035). The server decides
/// who is an admin.
final adminServiceProvider = Provider<AdminService>((ref) {
  if (!AppConfig.hasBackend) return const NoBackendAdminService();
  return AwsAdminService(
    baseUrl: Uri.parse(AppConfig.apiBaseUrl),
    auth: ref.watch(authServiceProvider),
    logger: ref.watch(loggerProvider),
  );
});

/// Riverpod 3 retries failing providers by default. Papo turns that off:
/// a failure shows its kind message and the learner decides («مفيش إعادة
/// تلقائية للكتابة», «كل حالة مكتوبة»).
Duration? noAutomaticRetry(int retryCount, Object error) => null;
