import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papo/l10n/gen/app_localizations.dart';
import 'package:papo/ui/account/account_screen.dart';
import 'package:papo/ui/account/recordings_screen.dart';
import 'package:papo/ui/ai/ai_chat_screen.dart';
import 'package:papo/ui/core/widgets/papo_kit.dart';
import 'package:papo/ui/goethe/goethe_screen.dart';
import 'package:papo/ui/goethe/mock_exam_screen.dart';
import 'package:papo/ui/goethe/placement_screen.dart';
import 'package:papo/ui/grammar/my_grammar_screen.dart';
import 'package:papo/ui/grammar/unit_guide_screen.dart';
import 'package:papo/ui/home/home_screen.dart';
import 'package:papo/ui/lesson/lesson_screen.dart';
import 'package:papo/ui/lesson_end/lesson_end_screen.dart';
import 'package:papo/ui/live/live_room_screen.dart';
import 'package:papo/ui/live/live_screen.dart';
import 'package:papo/ui/live/teacher_screen.dart';
import 'package:papo/ui/live/teacher/new_class_screen.dart';
import 'package:papo/ui/live/live_end_screen.dart';
import 'package:papo/ui/admin/admin_screen.dart';
import 'package:papo/ui/onboarding/onboarding_screen.dart';
import 'package:papo/ui/onboarding/sign_in_sheet.dart';
import 'package:papo/ui/practice/challenges_screen.dart';
import 'package:papo/ui/practice/dictionary_screen.dart';
import 'package:papo/ui/practice/mistakes_screen.dart';
import 'package:papo/ui/practice/practice_screen.dart';
import 'package:papo/ui/return_journey/return_journey_screen.dart';
import 'package:papo/ui/settings/plus_screen.dart';
import 'package:papo/ui/settings/settings_screen.dart';
import 'package:papo/ui/shell/app_shell.dart';
import 'package:papo/ui/shop/shop_screen.dart';
import 'package:papo/ui/shop/streak_screen.dart';
import 'package:papo/ui/social/chat_screen.dart';
import 'package:papo/ui/social/social_screen.dart';
import 'package:papo/ui/stories/stories_screen.dart';
import 'package:papo/ui/stories/story_player_screen.dart';

/// Every route in the app (A-Map). The five tabs share the bar; everything
/// else is a full page with a back button. Routes carry ids only, never
/// personal data («التنقل بـ go_router»). Each page has one door in the
/// app («باب واحد لكل صفحة», checked by test/ui/one_door_test.dart).
///
/// [onboardingDone] decides the first screen: onboarding, then the path.
/// [signedIn]: after onboarding nothing opens without a Google or Facebook
/// account; there is no guest mode (ADR-0032).
GoRouter buildRouter({
  String? initialLocation,
  bool Function()? onboardingDone,
  bool Function()? signedIn,
}) => GoRouter(
  initialLocation: initialLocation ?? '/learn',
  redirect: (context, state) {
    final done = onboardingDone?.call() ?? true;
    final loc = state.matchedLocation;
    if (!done) return loc == '/onboarding' ? null : '/onboarding';
    final hasAccount = signedIn?.call() ?? true;
    if (!hasAccount) return loc == '/sign-in' ? null : '/sign-in';
    if (loc == '/sign-in') return '/learn';
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/learn'),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    GoRoute(
      path: '/welcome-back',
      builder: (_, _) => const ReturnJourneyScreen(),
    ),
    GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/learn', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/practice',
              builder: (_, _) => const PracticeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/ai', builder: (_, _) => const AiChatScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/live', builder: (_, _) => const LiveScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/me', builder: (_, _) => const AccountScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/lesson/:lessonId',
      builder: (_, state) =>
          LessonScreen(lessonId: state.pathParameters['lessonId']!),
      routes: [
        GoRoute(
          path: 'done',
          builder: (_, state) =>
              LessonEndScreen(lessonId: state.pathParameters['lessonId']!),
        ),
      ],
    ),
    GoRoute(
      path: '/guide/:packId',
      builder: (_, state) =>
          UnitGuideScreen(packId: state.pathParameters['packId']!),
    ),
    GoRoute(path: '/grammar', builder: (_, _) => const MyGrammarScreen()),
    GoRoute(path: '/mistakes', builder: (_, _) => const MistakesScreen()),
    GoRoute(path: '/dictionary', builder: (_, _) => const DictionaryScreen()),
    GoRoute(path: '/challenges', builder: (_, _) => const ChallengesScreen()),
    GoRoute(path: '/shop', builder: (_, _) => const ShopScreen()),
    GoRoute(path: '/streak', builder: (_, _) => const StreakScreen()),
    GoRoute(path: '/plus', builder: (_, _) => const PlusScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/recordings', builder: (_, _) => const RecordingsScreen()),
    GoRoute(path: '/social', builder: (_, _) => const SocialScreen()),
    GoRoute(
      path: '/chat/:friendId',
      builder: (_, state) =>
          ChatScreen(friendId: state.pathParameters['friendId']!),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, _) => Scaffold(
        appBar: PapoTopBar(
          title: AppLocalizations.of(context).notificationsTitle,
          onBack: () => context.pop(),
        ),
        body: const NoticesList(),
      ),
    ),
    GoRoute(
      path: '/goethe',
      builder: (_, _) => const GoetheScreen(),
      routes: [
        GoRoute(path: 'placement', builder: (_, _) => const PlacementScreen()),
        GoRoute(path: 'mock', builder: (_, _) => const MockExamScreen()),
      ],
    ),
    GoRoute(path: '/stories', builder: (_, _) => const StoriesScreen()),
    GoRoute(
      path: '/stories/:storyId',
      builder: (_, state) =>
          StoryPlayerScreen(storyId: state.pathParameters['storyId']!),
    ),
    GoRoute(
      path: '/live/room/:classId',
      builder: (_, state) =>
          LiveRoomScreen(classId: state.pathParameters['classId']!),
    ),
    GoRoute(
      path: '/live/ended/:classId',
      builder: (_, state) => LiveEndScreen(
        classId: state.pathParameters['classId']!,
        asTeacher: state.uri.queryParameters['role'] == 'teacher',
      ),
    ),
    GoRoute(
      path: '/teacher',
      builder: (_, _) => const TeacherScreen(),
      routes: [GoRoute(path: 'new', builder: (_, _) => const NewClassScreen())],
    ),
    GoRoute(path: '/admin', builder: (_, _) => const AdminScreen()),
  ],
);
