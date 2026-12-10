import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/firebase_options.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// The signed-in learner. Only a pseudonymous id is needed («أقل بيانات
/// شخصية»); the
/// email is kept by Firebase, never copied into Papo's own tables.
final class AuthUser {
  const new({required this.uid, this.email, this.displayName});
  final String uid;
  final String? email;

  /// The name Google or Facebook gave, read from Firebase on the device only
  /// for Papo's greeting; never copied into Papo's tables or sent anywhere.
  final String? displayName;

  /// The first word of [displayName], or null when there is none.
  String? get firstName {
    final parts = (displayName ?? '').trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? null : parts.first;
  }
}

/// Sign-in with Firebase Auth (ADR-0007, ADR-0032). No passwords to remember
/// («دخول من غير باسورد»): Google or Facebook on Android. Apple stays for the
/// iOS build, which the App Store requires next to Google and Facebook.
/// No guest mode and no email link (ADR-0032).
abstract interface class AuthService {
  bool get available;
  AuthUser? get currentUser;
  Stream<AuthUser?> get changes;
  Future<Result<AuthUser>> signInWithGoogle();
  Future<Result<AuthUser>> signInWithFacebook();
  Future<Result<AuthUser>> signInWithApple();

  /// Fresh ID token for API Gateway's JWT authorizer («user ID من التوكن»).
  Future<String?> idToken();
  Future<void> signOut();

  /// Deletes the Firebase account. Server data is deleted by the backend.
  Future<Result<void>> deleteAccount();
}

/// Used while Firebase is not configured: everything stays on the device.
class OfflineAuthService implements AuthService {
  const new();

  @override
  bool get available => false;
  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get changes => const Stream.empty();
  @override
  Future<Result<AuthUser>> signInWithGoogle() async =>
      const Err(OfflineFailure());
  @override
  Future<Result<AuthUser>> signInWithFacebook() async =>
      const Err(OfflineFailure());
  @override
  Future<Result<AuthUser>> signInWithApple() async =>
      const Err(OfflineFailure());
  @override
  Future<String?> idToken() async => null;
  @override
  Future<void> signOut() async {}
  @override
  Future<Result<void>> deleteAccount() async => const Err(OfflineFailure());
}

class FirebaseAuthService implements AuthService {
  new({required this._logger});

  final AppLogger _logger;
  bool _googleReady = false;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  static AuthUser? _map(fb.User? u) => u == null
      ? null
      : AuthUser(uid: u.uid, email: u.email, displayName: u.displayName);

  @override
  bool get available => true;

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthUser?> get changes => _auth.authStateChanges().map(_map);

  Future<Result<AuthUser>> _finish(
    Future<fb.UserCredential> Function() signIn,
  ) async {
    try {
      final cred = await signIn();
      final user = _map(cred.user);
      return user == null ? const Err(SignInFailure()) : Ok(user);
    } on fb.FirebaseAuthException catch (e) {
      _logger.warn('sign-in failed', {'failure': e.code});
      return const Err(SignInFailure());
    } on Object catch (e) {
      _logger.warn('sign-in failed', {'failure': '${e.runtimeType}'});
      return const Err(SignInFailure());
    }
  }

  @override
  Future<Result<AuthUser>> signInWithGoogle() async {
    try {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize(
          serverClientId: DefaultFirebaseOptions.googleWebClientId,
        );
        _googleReady = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) return const Err(SignInFailure());
      return await _finish(
        () => _auth.signInWithCredential(
          fb.GoogleAuthProvider.credential(idToken: token),
        ),
      );
    } on GoogleSignInException catch (e) {
      final cancelled = e.code == GoogleSignInExceptionCode.canceled;
      return Err(SignInFailure(cancelled: cancelled));
    }
  }

  @override
  Future<Result<AuthUser>> signInWithFacebook() async {
    // Email only: the least data that still identifies the learner
    // («أقل بيانات شخصية»). Free: Facebook Login has no per-user cost.
    final r = await FacebookAuth.instance.login(permissions: const ['email']);
    switch (r.status) {
      case LoginStatus.success:
        final token = r.accessToken?.tokenString;
        if (token == null) return const Err(SignInFailure());
        return await _finish(
          () => _auth.signInWithCredential(
            fb.FacebookAuthProvider.credential(token),
          ),
        );
      case LoginStatus.cancelled:
        return const Err(SignInFailure(cancelled: true));
      case LoginStatus.failed:
      case LoginStatus.operationInProgress:
        _logger.warn('sign-in failed', {
          'failure': 'facebook ${r.status.name}',
        });
        return const Err(SignInFailure());
    }
  }

  @override
  Future<Result<AuthUser>> signInWithApple() async {
    final rawNonce = _nonce();
    try {
      final apple = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
      final token = apple.identityToken;
      if (token == null) return const Err(SignInFailure());
      return await _finish(
        () => _auth.signInWithCredential(
          fb.OAuthProvider('apple.com')
              .credential(idToken: token, rawNonce: rawNonce),
        ),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      return Err(
        SignInFailure(cancelled: e.code == AuthorizationErrorCode.canceled),
      );
    }
  }

  @override
  Future<String?> idToken() async => await _auth.currentUser?.getIdToken();

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleReady) await GoogleSignIn.instance.signOut();
    await FacebookAuth.instance.logOut();
  }

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return const Ok(null);
    } on fb.FirebaseAuthException catch (e) {
      _logger.warn('delete account failed', {'failure': e.code});
      return const Err(SignInFailure());
    }
  }

  static String _nonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
