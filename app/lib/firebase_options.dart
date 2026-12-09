// Firebase project papo-7acc7 (ADR-0007): sign-in and crash reports.
// These are client identifiers, not secrets: every Android app ships them,
// and access is guarded by Firebase rules and the SHA fingerprints
// («إعدادات مش سرية بس»). One Android app, app.papo (ADR-0033).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

abstract final class DefaultFirebaseOptions {
  static const String _apiKey = 'AIzaSyAVXRJaB0QsgVn4RB1EktLkBotDoYeDFMs';
  static const String _projectId = 'papo-7acc7';
  static const String _senderId = '954258836680';
  static const String _bucket = 'papo-7acc7.firebasestorage.app';

  /// The Web OAuth client: Google sign-in on Android asks for an ID token
  /// for this audience, which Firebase Auth then accepts.
  static const String googleWebClientId =
      // ignore: lines_longer_than_80_chars, an ID cannot wrap.
      '954258836680-c4bl644idh9p2p7kef4arhq2v67juqrk.apps.googleusercontent.com';

  static const String _androidAppId =
      '1:954258836680:android:c939a88201fa7ccd97e9fd';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      // iOS is not registered yet (no Apple developer account).
      throw UnsupportedError('Firebase is set up for Android only so far.');
    }
    return const FirebaseOptions(
      apiKey: _apiKey,
      appId: _androidAppId,
      messagingSenderId: _senderId,
      projectId: _projectId,
      storageBucket: _bucket,
    );
  }
}
