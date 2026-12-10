import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:papo/app/providers.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/services/auth_service.dart';

import '../../testing/pump_app.dart';

/// Shows the sign-in page as a learner sees it: Google and Facebook buttons.
class _SignedOutAuth implements AuthService {
  @override
  bool get available => true;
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

Future<void> _fonts() async {
  final l = FontLoader('Rubik');
  for (final f in ['Regular', 'Bold', 'ExtraBold']) {
    l.addFont(rootBundle.load('assets/fonts/Rubik-$f.ttf'));
  }
  await l.load();
  final ar = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(r'C:\Windows\Fonts\segoeui.ttf').readAsBytesSync(),
        ),
      ),
    );
  await ar.load();
}

const routes = {
  'onboarding': '/onboarding',
  'sign_in': '/sign-in',
  'welcome_back': '/welcome-back',
  'home': '/learn',
  'practice': '/practice',
  'ai': '/ai',
  'live': '/live',
  'me': '/me',
  'lesson': '/lesson/a1-u1-l1',
  'lesson_done': '/lesson/a1-u1-l1/done',
  'grammar_lesson': '/lesson/a1-u1-g1',
  'review': '/lesson/review',
  'guide': '/guide/a1-u1',
  'grammar': '/grammar',
  'mistakes': '/mistakes',
  'dictionary': '/dictionary',
  'challenges': '/challenges',
  'streak': '/streak',
  'shop': '/shop',
  'plus': '/plus',
  'settings': '/settings',
  'recordings': '/recordings',
  'social': '/social',
  'chat': '/chat/demo',
  'notifications': '/notifications',
  'goethe': '/goethe',
  'placement': '/goethe/placement',
  'mock': '/goethe/mock',
  'stories': '/stories',
  'story': '/stories/st-a1-cafe',
  'teacher': '/teacher',
  'room': '/live/room/x',
};

void main() {
  for (final e in routes.entries) {
    testWidgets('atlas ${e.key}', (tester) async {
      await _fonts();
      await pumpPapo(
        tester,
        location: e.value,
        textScale: 1,
        signedIn: e.key != 'sign_in',
        overrides: [
          if (e.key == 'sign_in')
            authServiceProvider.overrideWithValue(_SignedOutAuth()),
        ],
      );
      tester.view.devicePixelRatio = 1.5;
      tester.view.physicalSize = const Size(390 * 1.5, 844 * 1.5);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('atlas/${e.key}.png'),
      );
    });
  }
}
