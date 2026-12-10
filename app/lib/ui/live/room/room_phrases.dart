import 'package:papo/l10n/gen/app_localizations.dart';

/// The room chat says fixed phrases only («أمان الرسايل»: no free text under
/// 18, and a class mixes ages). Each is real German a learner needs in class,
/// with its Arabic meaning.
final class RoomPhrase {
  const new(this.id, this.german);
  final String id;
  final String german;

  String arabic(AppLocalizations l) => switch (id) {
    'hello' => l.livePhraseHello,
    'repeat' => l.livePhraseRepeat,
    'slower' => l.livePhraseSlower,
    'question' => l.livePhraseQuestion,
    'understood' => l.livePhraseUnderstood,
    _ => l.livePhraseThanks,
  };
}

const List<RoomPhrase> roomPhrases = [
  RoomPhrase('hello', 'Hallo zusammen!'),
  RoomPhrase('repeat', 'Können Sie das bitte wiederholen?'),
  RoomPhrase('slower', 'Langsamer, bitte.'),
  RoomPhrase('question', 'Ich habe eine Frage.'),
  RoomPhrase('understood', 'Ich habe es verstanden.'),
  RoomPhrase('thanks', 'Danke schön!'),
];

RoomPhrase? phraseById(String id) =>
    roomPhrases.where((p) => p.id == id).firstOrNull;

/// Four fixed reactions; nothing grows with use («ممنوع العشوائية»).
final class RoomReaction {
  const new(this.id, this.emoji);
  final String id;
  final String emoji;

  String label(AppLocalizations l) => switch (id) {
    'clap' => l.liveReactClap,
    'heart' => l.liveReactHeart,
    'laugh' => l.liveReactLaugh,
    _ => l.liveReactThumb,
  };
}

const List<RoomReaction> roomReactions = [
  RoomReaction('clap', '👏'),
  RoomReaction('heart', '❤️'),
  RoomReaction('laugh', '😂'),
  RoomReaction('thumb', '👍'),
];

RoomReaction? reactionById(String id) =>
    roomReactions.where((r) => r.id == id).firstOrNull;
