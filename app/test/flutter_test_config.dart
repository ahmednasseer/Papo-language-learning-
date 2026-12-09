import 'dart:async';

import 'package:papo/ui/core/widgets/svga/svga_view.dart';

/// Runs before every test file. Looping SVGA icons would keep
/// `pumpAndSettle` from settling, so tests see the still icons.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  SvgaIcon.enabled = false;
  await testMain();
}
