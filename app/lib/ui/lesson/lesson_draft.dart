/// Microphone state for speaking exercises («الصلاحية في وقتها»).
enum MicStep {
  /// Not asked yet: Papo explains why first («طمأنة قبل الكلام»).
  ask,

  /// Allowed: tap to record.
  ready,
  recording,

  /// "بعدين" or denied: the exercise becomes "say it silently, then tap".
  silent,
}

/// What the learner has entered for the current exercise, before "تحقق".
final class Draft {
  const new({
    this.optionId,
    this.choiceIndex,
    this.placed = const [],
    this.typed = '',
    this.showWritten = false,
    this.audioMissing = false,
    this.selectedAr,
    this.selectedDe,
    this.matched = const {},
    this.wrongPair,
    this.wrongTaps = 0,
    this.recordingPath,
  });

  final String? optionId;
  final int? choiceIndex;

  /// Indices into the word bank, in the order placed.
  final List<int> placed;
  final String typed;

  /// Listen exercise fallback: the sentence is shown written («المسموع يظهر
  /// مكتوب»).
  final bool showWritten;
  final bool audioMissing;

  /// Match exercise: selected row on each side, matched pair indices, and a
  /// short wrong flash.
  final int? selectedAr;
  final int? selectedDe;
  final Set<int> matched;
  final (int, int)? wrongPair;
  final int wrongTaps;

  /// Speaking: the learner's own recording, playable next to the model.
  final String? recordingPath;

  Draft copyWith({
    String? optionId,
    int? choiceIndex,
    List<int>? placed,
    String? typed,
    bool? showWritten,
    bool? audioMissing,
    int? selectedAr,
    int? selectedDe,
    bool clearSelection = false,
    Set<int>? matched,
    (int, int)? wrongPair,
    bool clearWrong = false,
    int? wrongTaps,
    String? recordingPath,
  }) => Draft(
    optionId: optionId ?? this.optionId,
    choiceIndex: choiceIndex ?? this.choiceIndex,
    placed: placed ?? this.placed,
    typed: typed ?? this.typed,
    showWritten: showWritten ?? this.showWritten,
    audioMissing: audioMissing ?? this.audioMissing,
    selectedAr: clearSelection ? null : (selectedAr ?? this.selectedAr),
    selectedDe: clearSelection ? null : (selectedDe ?? this.selectedDe),
    matched: matched ?? this.matched,
    wrongPair: clearWrong ? null : (wrongPair ?? this.wrongPair),
    wrongTaps: wrongTaps ?? this.wrongTaps,
    recordingPath: recordingPath ?? this.recordingPath,
  );
}
