import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the welcome-back journey («رحلة الالتزام») was already opened in
/// this app run, so it is offered once.
final welcomeBackShownProvider = NotifierProvider<WelcomeBackShown, bool>(
  WelcomeBackShown.new,
);

class WelcomeBackShown extends Notifier<bool> {
  @override
  bool build() => false;

  void markShown() => state = true;
}
