import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/data/services/ai_service.dart';
import 'package:papo/data/services/recorder_service.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/domain/models/scenario.dart';
import 'package:papo/ui/core/settings_controller.dart';
import 'package:papo/ui/core/widgets/papo_mascot.dart';

final class ChatEntry {
  const new({
    required this.fromLearner,
    required this.textDe,
    this.textAr = '',
    this.corrections = const [],
    this.failed = false,
    this.audioUrl,
    this.mood,
  });
  final String? audioUrl;

  /// Papo's face for this line (P9-AiVoice, «Papo صاحبك مش أداة»).
  final PapoMood? mood;
  final bool fromLearner;
  final String textDe;
  final String textAr;
  final List<AiCorrection> corrections;
  final bool failed;
}

final class AiChatState {
  const new({
    required this.availability,
    required this.level,
    required this.memoryMistakes,
    this.providerName = '',
    this.turnsLeft = 0,
    this.access = const FeatureAccess(reason: AccessReason.trial),
    this.unlocking = false,
    this.scenario,
    this.entries = const [],
    this.sending = false,
    this.review,
    this.failure,
  });

  final AiAvailability availability;
  final String level;

  /// «موافقة قبل الـ AI»: named on the consent screen.
  final String providerName;

  /// ADR-0010: free turns left today, shown honestly.
  final int turnsLeft;

  /// ADR-0020: today's access and its price, from the server.
  final FeatureAccess access;

  /// Waiting for the server to take today's gems.
  final bool unlocking;

  /// «Papo AI بيفتكرك»: what Papo remembers, shown openly — from «أخطائي».
  final List<MistakeEntry> memoryMistakes;
  final Scenario? scenario;
  final List<ChatEntry> entries;
  final bool sending;

  /// «Papo AI ما بيقاطعش»: top 3 mistakes after the session.
  final List<AiCorrection>? review;
  final AppFailure? failure;

  AiChatState copyWith({
    AiAvailability? availability,
    int? turnsLeft,
    bool? unlocking,
    Scenario? scenario,
    List<ChatEntry>? entries,
    bool? sending,
    List<AiCorrection>? review,
    AppFailure? failure,
    bool clearFailure = false,
  }) => AiChatState(
    availability: availability ?? this.availability,
    level: level,
    providerName: providerName,
    turnsLeft: turnsLeft ?? this.turnsLeft,
    access: access,
    unlocking: unlocking ?? this.unlocking,
    memoryMistakes: memoryMistakes,
    scenario: scenario ?? this.scenario,
    entries: entries ?? this.entries,
    sending: sending ?? this.sending,
    review: review ?? this.review,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}

/// Tab 3, Papo AI (P9).
class AiChatViewModel extends AsyncNotifier<AiChatState> {
  @override
  Future<AiChatState> build() async {
    final profile = await ref.watch(profileControllerProvider.future);
    final mistakes = switch (await ref
        .watch(learnerRepositoryProvider)
        .openMistakes()) {
      Ok(:final value) => value.take(3).toList(),
      Err() => const <MistakeEntry>[],
    };
    final status = await ref.watch(aiServiceProvider).status();
    return AiChatState(
      availability: status.availability,
      providerName: status.providerName,
      turnsLeft: status.turnsLeft,
      access: status.access,
      level: profile.goalLevel == 'A1' ? 'A1' : profile.goalLevel,
      memoryMistakes: mistakes,
    );
  }

  AiChatState get _s => state.requireValue;
  void _emit(AiChatState s) => state = AsyncData(s);

  void pickScenario(Scenario s) =>
      _emit(_s.copyWith(scenario: s, entries: const []));

  /// Pays today's «يوم كلام» after the learner confirmed the price
  /// (ADR-0020). Returns the failure to show, if any.
  Future<AppFailure?> unlockToday() async {
    _emit(_s.copyWith(unlocking: true));
    final r = await ref.read(aiServiceProvider).unlockToday();
    switch (r) {
      case Ok():
        ref.invalidateSelf();
        return null;
      case Err(:final failure):
        _emit(_s.copyWith(unlocking: false));
        return failure;
    }
  }

  Future<void> consent() async {
    final r = await ref.read(aiServiceProvider).giveConsent(aiConsentVersion);
    if (r is Ok<void>) ref.invalidateSelf();
  }

  Future<void> send(String text, {File? image}) async {
    final s = _s;
    // «Papo صاحبك مش أداة»: free talk unless the learner picked a situation.
    final scenarioId = s.scenario?.id ?? 'free';
    final trimmed = text.trim();
    if (trimmed.isEmpty && image == null) return;
    final entries = [
      ...s.entries,
      ChatEntry(fromLearner: true, textDe: trimmed),
    ];
    _emit(s.copyWith(entries: entries, sending: true, clearFailure: true));
    final history = [
      for (final e in entries)
        AiTurn(fromLearner: e.fromLearner, text: e.textDe),
    ];
    final r = await ref
        .read(aiServiceProvider)
        .send(
          scenario: scenarioId,
          level: s.level,
          history: history,
          imageBase64: image == null
              ? null
              : base64Encode(await image.readAsBytes()),
        );
    final now = _s;
    switch (r) {
      case Ok(:final value):
        _emit(
          now.copyWith(
            sending: false,
            turnsLeft: now.turnsLeft > 0 ? now.turnsLeft - 1 : 0,
            entries: [
              ...now.entries,
              ChatEntry(
                fromLearner: false,
                textDe: value.textDe,
                textAr: value.textAr,
                corrections: value.corrections,
                audioUrl: value.audioUrl,
                mood: PapoMood.fromServer(value.mood),
              ),
            ],
          ),
        );
      case Err(failure: DailyLimitFailure()):
        // ADR-0010: today's free turns are used; calm, back tomorrow.
        _emit(
          now.copyWith(
            sending: false,
            turnsLeft: 0,
            availability: AiAvailability.dailyLimit,
          ),
        );
      case Err(:final failure):
        _emit(now.copyWith(sending: false, failure: failure));
    }
  }

  bool _recording = false;
  bool get recording => _recording;

  /// Tap to talk: records, transcribes on the server, sends the text.
  Future<void> toggleVoice() async {
    final recorder = ref.read(recorderServiceProvider);
    if (!_recording) {
      if (!await recorder.hasPermission() &&
          await recorder.requestPermission() != MicPermission.granted) {
        _emit(_s.copyWith(failure: const PermissionDeniedFailure()));
        return;
      }
      final stamp = ref.read(clockProvider).now().millisecondsSinceEpoch;
      final started = await recorder.start('ai-$stamp');
      _recording = started is Ok<void>;
      _emit(_s.copyWith(clearFailure: true));
      return;
    }
    _recording = false;
    final stopped = await recorder.stop();
    if (stopped case Ok(value: final path)) {
      final file = File(path);
      final text = await ref
          .read(aiServiceProvider)
          .transcribe(base64Encode(await file.readAsBytes()));
      // The voice note leaves the device only to be transcribed («الصوت من غير
      // بصمة»).
      if (file.existsSync()) file.deleteSync();
      switch (text) {
        case Ok(:final value) when value.trim().isNotEmpty:
          await send(value);
        case Ok():
          // «الصوت نصيحة مش حكم»: not sure what was said: ask again, never
          // correct it.
          _emit(_s.copyWith(failure: const AudioUnavailableFailure()));
        case Err(:final failure):
          _emit(_s.copyWith(failure: failure));
      }
    }
  }

  Future<void> endSession() async {
    final s = _s;
    final r = await ref.read(aiServiceProvider).sessionReview([
      for (final e in s.entries)
        AiTurn(fromLearner: e.fromLearner, text: e.textDe),
    ]);
    if (r case Ok(:final value)) {
      _emit(_s.copyWith(review: value.take(3).toList()));
    }
  }

  Future<void> report(ChatEntry e, {required bool wrongCorrection}) => ref
      .read(aiServiceProvider)
      .reportReply(e.textDe, wrongCorrection: wrongCorrection);
}

/// Bumped whenever the consent text changes («موافقة قبل الـ AI»).
const int aiConsentVersion = 1;

final aiChatViewModelProvider =
    AsyncNotifierProvider<AiChatViewModel, AiChatState>(AiChatViewModel.new);
