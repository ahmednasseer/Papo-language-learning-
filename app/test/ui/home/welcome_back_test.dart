import 'package:flutter_test/flutter_test.dart';
import 'package:papo/ui/home/home_view_model.dart';

// «رجوع اللي غاب»: Papo greets with the hug only after quiet days.
void main() {
  final now = DateTime(2026, 12, 9, 10);

  test('back after 3 quiet days shows the welcome-back', () {
    expect(
      HomeUiState.isWelcomeBack(
        now: now,
        lastLessonAt: DateTime(2026, 12, 6, 9),
        todayMinutes: 0,
      ),
      isTrue,
    );
  });

  test('yesterday is not a return', () {
    expect(
      HomeUiState.isWelcomeBack(
        now: now,
        lastLessonAt: DateTime(2026, 12, 8, 20),
        todayMinutes: 0,
      ),
      isFalse,
    );
  });

  test('a brand-new learner or one who studied today is not greeted', () {
    expect(
      HomeUiState.isWelcomeBack(now: now, lastLessonAt: null, todayMinutes: 0),
      isFalse,
    );
    expect(
      HomeUiState.isWelcomeBack(
        now: now,
        lastLessonAt: DateTime(2026, 11, 2),
        todayMinutes: 5,
      ),
      isFalse,
    );
  });
}
