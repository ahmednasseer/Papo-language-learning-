/// Audio ids come from the German text itself, so the same sentence is
/// recorded once and reused everywhere. `tools/tts/generate_audio.py` uses
/// the exact same rule; change both together.
abstract final class AudioId {
  static String forGerman(String text, {bool slow = false}) {
    final slug = text
        .toLowerCase()
        .replaceAll('ä', 'ae')
        .replaceAll('ö', 'oe')
        .replaceAll('ü', 'ue')
        .replaceAll('ß', 'ss')
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'de_$slug${slow ? '__slow' : ''}';
  }
}
