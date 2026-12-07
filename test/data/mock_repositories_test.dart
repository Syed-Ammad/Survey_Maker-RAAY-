import 'package:flutter_test/flutter_test.dart';
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/mock/mock_repositories.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';
import 'package:raay/data/repositories/repositories.dart';

void main() {
  late MockStore store;
  late MockAuthRepository authRepo;
  late MockSurveyRepository surveyRepo;
  late MockResponseRepository responseRepo;
  late MockWalletRepository walletRepo;
  late MockShareRepository shareRepo;
  late MockAiRepository aiRepo;

  setUp(() {
    store = MockStore()..ensureInitialized();
    authRepo = MockAuthRepository(store);
    surveyRepo = MockSurveyRepository(store);
    responseRepo = MockResponseRepository(store);
    walletRepo = MockWalletRepository(store);
    shareRepo = MockShareRepository(store);
    aiRepo = MockAiRepository();
  });

  tearDown(() => store.dispose());

  test('new phone OTP sign-up grants welcome bonus once and rejects wrong OTP', () async {
    await expectLater(
      authRepo.verifyOtp(phoneE164: '+923111234567', code: '000000'),
      throwsA(isA<RepositoryException>()),
    );

    final res = await authRepo.verifyOtp(
      phoneE164: '+923111234567',
      code: AppLimits.mockOtpCode,
    );
    expect(res.isNewAccount, isTrue);
    final wallet = await walletRepo.getWallet(res.user.uid);
    expect(wallet.credits, welcomeBonusDemoCredits);
  });

  test('AI generator always includes an attention check and respects count', () async {
    final questions = await aiRepo.generateSurveyDraft(
      studyDescription: 'Evaluating university cafeteria food quality and pricing',
      audience: AudienceGroup.universityStudents,
      ageRange: '18-25',
      questionCount: 8,
    );
    expect(questions.length, 8);
    expect(questions.any((q) => q.isAttentionCheck), isTrue);
  });

  test('publish, share with passcode, submit fast -> flagged -> approve updates ledger', () async {
    await authRepo.switchAccountForTesting(MockSeedData.ayeshaUid);
    final initialWallet = await walletRepo.getWallet(MockSeedData.ayeshaUid);

    final draft = SurveyModel(
      id: 'srv_test_1',
      ownerId: MockSeedData.ayeshaUid,
      ownerShortName: 'Ayesha R.',
      ownerReputation: 4.6,
      ownerStudiesCount: 2,
      title: 'Library study spaces',
      description: 'Quick check on quiet study tables.',
      audience: const SurveyAudience(group: AudienceGroup.universityStudents),
      targetResponses: 20,
      estimatedMinutes: 4,
      mode: CollectionMode.exchange,
      status: SurveyStatus.draft,
      closeRule: CloseRule.target,
      anonymous: true,
      access: SurveyAccess.community,
      questions: MockSeedData.onlineLearningQuestions().take(4).toList(),
      createdAt: DateTime.now(),
    );

    final live = await surveyRepo.publishSurvey(
      draft: draft,
      mode: CollectionMode.exchange,
      closeRule: CloseRule.target,
      closesAt: null,
      anonymous: true,
      deadlineDays: 7,
    );
    expect(live.status, SurveyStatus.live);
    final afterPublish = await walletRepo.getWallet(MockSeedData.ayeshaUid);
    expect(afterPublish.credits, initialWallet.credits - 20);

    // Share invite-only with passcode
    final share = await shareRepo.updateShareSettings(
      surveyId: live.id,
      access: SurveyAccess.invite,
      rawPasscode: 'Study2026',
    );
    await expectLater(
      shareRepo.resolveShareToken(token: share.token, rawPasscode: 'Wrong1'),
      throwsA(isA<RepositoryException>()),
    );
    final resolved = await shareRepo.resolveShareToken(
      token: share.token,
      rawPasscode: 'Study2026',
    );
    expect(resolved.id, live.id);

    // Switch to Bilal and submit too fast -> flagged
    await authRepo.switchAccountForTesting(MockSeedData.bilalUid);
    final resp = await responseRepo.submitResponse(
      surveyId: live.id,
      answers: const [
        AnswerItem(questionId: 'ol_q1', value: 'Third', answeredAtMs: 1000),
      ],
      durationMs: 10000,
    );
    expect(resp.status, ResponseStatus.flagged);

    // Switch back to Ayesha and approve -> respondent earns credits
    await authRepo.switchAccountForTesting(MockSeedData.ayeshaUid);
    final bilalBefore = await walletRepo.getWallet(MockSeedData.bilalUid);
    final reviewed = await responseRepo.reviewResponse(
      responseId: resp.id,
      approve: true,
    );
    expect(reviewed.status, ResponseStatus.accepted);
    final bilalAfter = await walletRepo.getWallet(MockSeedData.bilalUid);
    expect(bilalAfter.credits, greaterThan(bilalBefore.credits));
  });
}
