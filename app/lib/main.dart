import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papo/app/papo_app.dart';
import 'package:papo/app/providers.dart';
import 'package:papo/firebase_options.dart';
import 'package:rive/rive.dart' as rive;

/// One app, one entry point (ADR-0033): `flutter run
/// --dart-define-from-file=config/app.json` («إعدادات مش سرية بس»).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ADR-0007: Firebase for sign-in and crash reports. Until
  // `flutterfire configure` has run, the app works fully offline.
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
    // «رفع الـ symbols»: crashes go to Crashlytics; symbols are uploaded by CI.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
  } on Object {
    firebaseReady = false;
  }

  // «Rive للشخصية وSVGA للأيقونات»: Rive draws the mascot (icons loop
  // with the in-app SVGA reader). If it cannot start, Papo shows as a
  // still picture.
  try {
    await rive.RiveNative.init();
  } on Object {
    // The mascot falls back to its still image.
  }

  runApp(
    ProviderScope(
      retry: noAutomaticRetry,
      overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
      child: const PapoApp(),
    ),
  );
}
