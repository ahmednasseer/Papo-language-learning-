import 'dart:developer' as developer;

/// Where scrubbed log lines go. Crashlytics plugs in here later («رفع الـ
/// symbols»).
abstract interface class LogSink {
  void write(String level, String message, Map<String, Object> fields);
}

class DeveloperLogSink implements LogSink {
  const new();

  @override
  void write(String level, String message, Map<String, Object> fields) {
    developer.log('$message $fields', name: 'papo.$level');
  }
}

/// The only logger in the app («لوج من غير بيانات شخصية»).
///
/// It drops free text and anything that looks personal before a line leaves
/// the process: learners type answers, names and sometimes phone numbers, and
/// none of that may reach a log or a crash report («أقل بيانات شخصية», SAF).
class AppLogger {
  new({this._sink = const DeveloperLogSink()});

  final LogSink _sink;

  /// Field keys allowed through untouched. Everything else is redacted.
  static const Set<String> allowedKeys = {
    'event',
    'lessonId',
    'exerciseId',
    'failure',
    'count',
    'durationMs',
    'flavor',
    'schemaVersion',
  };

  static final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
  static final RegExp _digits = RegExp(r'\d{6,}');

  void info(String message, [Map<String, Object> fields = const {}]) =>
      _sink.write('info', scrub(message), scrubFields(fields));

  void warn(String message, [Map<String, Object> fields = const {}]) =>
      _sink.write('warn', scrub(message), scrubFields(fields));

  void error(String message, [Map<String, Object> fields = const {}]) =>
      _sink.write('error', scrub(message), scrubFields(fields));

  static String scrub(String text) =>
      text.replaceAll(_email, '<email>').replaceAll(_digits, '<number>');

  static Map<String, Object> scrubFields(Map<String, Object> fields) => {
    for (final entry in fields.entries)
      entry.key: allowedKeys.contains(entry.key)
          ? (entry.value is String ? scrub(entry.value as String) : entry.value)
          : '<redacted>',
  };
}
