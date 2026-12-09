import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/engine/challenges.dart';
import 'package:papo/domain/engine/exam_scoring.dart';
import 'package:papo/domain/engine/feature_schedule.dart';
import 'package:papo/domain/engine/fsrs.dart';
import 'package:papo/domain/engine/performance.dart';
import 'package:papo/domain/engine/reminder_planner.dart';
import 'package:papo/domain/engine/review_builder.dart';
import 'package:papo/domain/engine/study_plan.dart';
import 'package:papo/domain/models/assessment.dart';
import 'package:papo/domain/models/exercise.dart';

import '../../testing/fakes.dart';

void main() {
  group('FSRS («نموذج الذاكرة FSRS», «إعدادات FSRS '
      'الافتراضية», «بعد الغلط نسأل تاني»)', () {
    const fsrs = Fsrs();
    final t0 = DateTime(2026, 11, 1, 10);

    test('recall is 90% after exactly S days, by definition', () {
      expect(Fsrs.retrievability(5, 5), closeTo(0.9, 0.001));
    });

    test('good answers grow stability; due date moves out', () {
      var s = fsrs.first(ReviewGrade.good, t0);
      final firstDue = fsrs.dueAt(s);
      s = fsrs.review(s, ReviewGrade.good, firstDue);
      expect(
        s.stability,
        greaterThan(fsrs.first(ReviewGrade.good, t0).stability),
      );
      expect(
        fsrs.dueAt(s).isAfter(firstDue.add(const Duration(days: 1))),
        isTrue,
      );
    });

    test('a lapse lowers stability but never back to day one', () {
      var s = fsrs.first(ReviewGrade.good, t0);
      for (var i = 0; i < 4; i++) {
        s = fsrs.review(s, ReviewGrade.good, fsrs.dueAt(s));
      }
      final before = s.stability;
      final lapsed = fsrs.review(s, ReviewGrade.again, fsrs.dueAt(s));
      expect(lapsed.stability, lessThan(before));
      expect(
        lapsed.stability,
        greaterThan(fsrs.first(ReviewGrade.again, t0).stability),
      );
      expect(lapsed.lapses, 1);
    });

    test('difficulty stays in 1..10', () {
      var s = fsrs.first(ReviewGrade.again, t0);
      for (var i = 0; i < 10; i++) {
        s = fsrs.review(s, ReviewGrade.again, t0.add(Duration(days: i + 1)));
      }
      expect(s.difficulty, inInclusiveRange(1, 10));
    });

    test('mastery needs 2 production days and 48 h '
        '(«إمتى المهارة تبقى متقنة»)', () {
      final s = MemoryState(
        difficulty: 3,
        stability: 200,
        lastReview: t0,
        reps: 6,
        lapses: 0,
      );
      bool m(Set<DateTime> days, DateTime last) => Mastery.isMastered(
        fsrs: fsrs,
        state: s,
        firstLearned: t0,
        lastCorrect: last,
        productionCorrectDays: days,
        now: t0,
      );
      final later = t0.add(const Duration(days: 3));
      expect(m({t0, later}, later), isTrue);
      expect(m({t0}, later), isFalse);
      expect(m({t0, later}, t0.add(const Duration(hours: 5))), isFalse);
    });
  });

  test('Elo: right answer raises ability, priors are '
      'feature-based («توقّع صعوبات العربي»)', () {
    const elo = EloModel();
    final up = elo.update(theta: 0, b: 0, correct: true);
    expect(up.theta, greaterThan(0));
    expect(up.b, lessThan(0));
    expect(
      EloModel.priorDifficulty(['Kaffee.N.M.ACC']),
      greaterThan(EloModel.priorDifficulty(['hallo'])),
    );
    expect(Difficulty.adjustTarget(List.filled(10, true)), Difficulty.low);
  });

  group('review builder («شكل درس الكلمات», «جنس الكلمة مهارة»)', () {
    final pack = loadUnit1();
    final kaffee = pack.words.firstWhere((w) => w.id == 'w-kaffee');
    final hallo = pack.words.firstWhere((w) => w.id == 'w-hallo');

    test('nouns get a gender item, others a production item', () {
      final l = const ReviewBuilder().build(
        sessionId: 'r',
        due: [
          DueWord(word: kaffee, recall: 0.5),
          DueWord(word: hallo, recall: 0.7),
        ],
        pool: pack.words,
      );
      final ex = l.exercises;
      expect(
        ex.whereType<ChoiceExercise>().any(
          (e) =>
              e.options.contains('der') && e.options[e.correctIndex] == 'der',
        ),
        isTrue,
      );
      expect(
        ex.whereType<TypeAnswerExercise>().any(
          (e) => e.accepted.contains('Hallo'),
        ),
        isTrue,
      );
      expect(ex.every((e) => e.kcIds.length == 1), isTrue);
    });

    test('the most faded word comes first; meaning options are distinct', () {
      final l = const ReviewBuilder().build(
        sessionId: 'r',
        due: [
          DueWord(word: hallo, recall: 0.8),
          DueWord(word: kaffee, recall: 0.2),
        ],
        pool: pack.words,
      );
      final first = l.exercises.first as ChoiceExercise;
      expect(first.questionDe, 'der Kaffee');
      expect(first.options.toSet().length, first.options.length);
      expect(first.options[first.correctIndex], 'قهوة');
    });

    test('listening session types each known word', () {
      final l = const ReviewBuilder().buildListening(
        sessionId: 'l',
        known: [kaffee, hallo],
      );
      expect(
        l.exercises.whereType<ListenTypeExercise>().map((e) => e.expected),
        ['der Kaffee', 'Hallo'],
      );
    });
  });

  group('reminder planner («تذكير واحد في اليوم», «الإشعار في وقت '
      'المذاكرة», «تقليل الإشعارات المتجاهلة», «سكوت بعد 30 يوم»)', () {
    const planner = ReminderPlanner();
    final now = DateTime(2026, 11, 26, 8);

    test('one a day at most, never at night', () {
      final plan = planner.plan(
        now: now,
        minutesAfterMidnight: 23 * 60,
        firstOpen: now.subtract(const Duration(days: 30)),
        lastActive: now,
        ignoredInARow: 0,
        dueWords: 3,
        examDate: null,
        mutedUntil: null,
      );
      final days = plan
          .map((r) => DateTime(r.at.year, r.at.month, r.at.day))
          .toList();
      expect(days.toSet().length, days.length);
      expect(plan.every((r) => r.at.hour < 22 && r.at.hour >= 9), isTrue);
    });

    test('first 14 days: at most 5 a week', () {
      final plan = planner.plan(
        now: now,
        minutesAfterMidnight: 18 * 60,
        firstOpen: now,
        lastActive: now,
        ignoredInARow: 0,
        dueWords: 0,
        examDate: null,
        mutedUntil: null,
      );
      final perWeek = <DateTime, int>{};
      for (final r in plan) {
        final d = DateTime(r.at.year, r.at.month, r.at.day);
        final start = d.subtract(Duration(days: d.weekday % 7));
        perWeek[start] = (perWeek[start] ?? 0) + 1;
      }
      expect(perWeek.values.every((n) => n <= 5), isTrue);
    });

    test('30 quiet days: silence, except the exam reminder', () {
      final plan = planner.plan(
        now: now,
        minutesAfterMidnight: 18 * 60,
        firstOpen: now.subtract(const Duration(days: 90)),
        lastActive: now.subtract(const Duration(days: 40)),
        ignoredInARow: 5,
        dueWords: 10,
        examDate: now.add(const Duration(days: 7)),
        mutedUntil: null,
      );
      expect(plan, isNotEmpty);
      expect(plan.every((r) => r.kind == ReminderKind.examSoon), isTrue);
    });

    test('muted week: nothing inside it', () {
      final plan = planner.plan(
        now: now,
        minutesAfterMidnight: 18 * 60,
        firstOpen: now.subtract(const Duration(days: 30)),
        lastActive: now,
        ignoredInARow: 0,
        dueWords: 0,
        examDate: null,
        mutedUntil: now.add(const Duration(days: 7)),
      );
      expect(
        plan.every((r) => r.at.isAfter(now.add(const Duration(days: 7)))),
        isTrue,
      );
    });
  });

  test('daily challenges are real learning («تحديات بتعلّم»)', () {
    final c = DailyChallenges.forToday(
      const DailyActivity(lessons: 1, reviewed: 4, spoken: 5),
    );
    expect(c.map((x) => x.done), [true, false, true]);
  });

  group('«الميزات بالجواهر مش بالأيام» (ADR-0020)', () {
    test('Papo AI access from the server: trial, plus, paid, or a price', () {
      expect(FeatureAccess.fromServer(null).open, isTrue);
      expect(
        FeatureAccess.fromServer({'reason': 'trial'}).reason,
        AccessReason.trial,
      );
      expect(FeatureAccess.fromServer({'reason': 'plus'}).open, isTrue);
      expect(FeatureAccess.fromServer({'reason': 'pass'}).open, isTrue);
      final locked = FeatureAccess.fromServer({
        'reason': 'locked',
        'price': 15,
        'gems': 7,
      });
      expect(locked.open, isFalse);
      expect(locked.reason, AccessReason.notEnough);
      expect(locked.missing, 8);
      // Learning is the first way out: 8 gems = 2 new lessons.
      expect(locked.lessonsToEarn, 2);
      final canPay = FeatureAccess.fromServer({
        'reason': 'locked',
        'price': 15,
        'gems': 40,
      });
      expect(canPay.reason, AccessReason.canPay);
      expect(canPay.missing, 0);
    });

    test('a story opens free with its unit, or early for a fixed price', () {
      expect(
        FeatureAccess.story(reached: true, ownedEarly: false, gems: 0).open,
        isTrue,
      );
      expect(
        FeatureAccess.story(reached: false, ownedEarly: true, gems: 0).open,
        isTrue,
      );
      final early = FeatureAccess.story(
        reached: false,
        ownedEarly: false,
        gems: 100,
      );
      expect(early.open, isFalse);
      expect(early.price, FeaturePrices.earlyStory);
      expect(early.reason, AccessReason.canPay);
    });
  });

  test('honest time to a level («وقت كل مستوى بصراحة»)', () {
    expect(StudyPlan.monthsTo('A1', 20), 11);
    expect(
      StudyPlan.monthsTo('A1', 10),
      greaterThan(StudyPlan.monthsTo('A1', 20)),
    );
  });

  group('exam scoring («مؤشر الجاهزية», «اعرف مستواك مش اختبار»)', () {
    const items = [
      PlacementItem(
        id: 'a',
        level: 'A1',
        questionAr: '',
        options: ['x', 'y'],
        correct: 0,
      ),
      PlacementItem(
        id: 'b',
        level: 'A2',
        questionAr: '',
        options: ['x', 'y'],
        correct: 1,
      ),
    ];
    test('placement: highest level fully right; "مش عارف" is no penalty', () {
      expect(Placement.level(items, {'a': 0, 'b': 1}), 'A2');
      expect(Placement.level(items, {'a': 0, 'b': -1}), 'A1');
      expect(Placement.level(items, {'a': -1, 'b': 1}), 'Pre-A1');
    });
    test('A1 passes on the total; B1 needs every module', () {
      const parts = [
        PartScore(skill: ExamSkill.hoeren, points: 9, max: 10),
        PartScore(skill: ExamSkill.lesen, points: 5, max: 10),
      ];
      expect(
        const MockResult(parts: parts, passPercent: 60, exam: 'A1').passes,
        isTrue,
      );
      expect(
        const MockResult(parts: parts, passPercent: 60, exam: 'B1').passes,
        isFalse,
      );
      expect(
        const MockResult(
          parts: parts,
          passPercent: 60,
          exam: 'B1',
        ).weakest.skill,
        ExamSkill.lesen,
      );
    });
  });
}
