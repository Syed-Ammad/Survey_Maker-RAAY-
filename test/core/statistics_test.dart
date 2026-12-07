import 'package:flutter_test/flutter_test.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/utils/statistics_helper.dart';
import 'package:raay/data/repositories/mock/mock_repositories.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';

void main() {
  group('StatisticsHelper', () {
    test('computes mean, median, mode, stdDev, min, max accurately', () {
      final stats = StatisticsHelper.computeDescriptive([1, 2, 2, 3, 5]);
      expect(stats, isNotNull);
      expect(stats!.count, 5);
      expect(stats.mean, closeTo(2.6, 0.01));
      expect(stats.median, 2.0);
      expect(stats.mode, 2.0);
      expect(stats.min, 1.0);
      expect(stats.max, 5.0);
      expect(stats.stdDev, greaterThan(1.0));
    });

    test('computes daily response trend and sentiment summary', () {
      final responses = MockSeedData.buildResponses();
      final trend = StatisticsHelper.computeDailyTrend(responses);
      expect(trend, isNotEmpty);

      final sentiment = StatisticsHelper.analyzeSentiment([
        'Great clear lectures and easy to follow.',
        'Internet issue is a slow problem to fix.',
        'Normal class schedule.',
      ]);
      expect(sentiment.positive, 1);
      expect(sentiment.constructive, 1);
      expect(sentiment.neutral, 1);
    });
  });

  group('New signup profile flow, bookmarks, duplicate & pause', () {
    test('new OTP signup starts with empty displayName and profileCompleted=false', () async {
      final store = MockStore()..ensureInitialized();
      final auth = MockAuthRepository(store);
      final res = await auth.verifyOtp(
        phoneE164: '+923451234567',
        code: AppLimits.mockOtpCode,
      );
      expect(res.isNewAccount, isTrue);
      expect(res.user.displayName, isEmpty);
      expect(res.user.profileCompleted, isFalse);

      final updated = await auth.updateProfile(
        displayName: 'Syed Ammad',
        profileCompleted: true,
      );
      expect(updated.displayName, 'Syed Ammad');
      expect(updated.profileCompleted, isTrue);
      store.dispose();
    });

    test('duplicateSurvey, togglePauseSurvey, and toggleBookmark work', () async {
      final store = MockStore()..ensureInitialized();
      final auth = MockAuthRepository(store);
      final surveys = MockSurveyRepository(store);
      await auth.switchAccountForTesting(MockSeedData.ayeshaUid);

      final dup = await surveys.duplicateSurvey(MockSeedData.onlineLearningSurveyId);
      expect(dup.title, contains('(Copy)'));

      final paused = await surveys.togglePauseSurvey(MockSeedData.onlineLearningSurveyId);
      expect(paused.status.name, 'paused');

      final u = await auth.toggleBookmark(MockSeedData.campusFoodId);
      expect(u.bookmarkedSurveyIds, contains(MockSeedData.campusFoodId));
      store.dispose();
    });
  });
}
