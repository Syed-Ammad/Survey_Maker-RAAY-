import 'package:flutter_test/flutter_test.dart';
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/security/csv_safe.dart';
import 'package:raay/core/security/device_id.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/utils/quality_checker.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';

void main() {
  group('Economy & Reputation rules', () {
    test('rewardCredits matches brief formula (6 min -> 8)', () {
      expect(rewardCredits(6), 8);
      expect(rewardCredits(1), 2);
      expect(rewardCredits(40), 40);
    });

    test('publishCostExchange and earlyCloseRefundCredits', () {
      expect(publishCostExchange(150), 150);
      expect(
        earlyCloseRefundCredits(targetResponses: 150, acceptedResponses: 87),
        63,
      );
      expect(
        earlyCloseRefundCredits(targetResponses: 100, acceptedResponses: 120),
        0,
      );
    });

    test('reputation clamp and levels', () {
      expect(clampReputation(5.5), 5.0);
      expect(clampReputation(0.2), 1.0);
      expect(
        computeReputationLevel(acceptedCount: 5, reputation: 4.9),
        ReputationLevel.newcomer,
      );
      expect(
        computeReputationLevel(acceptedCount: 15, reputation: 4.3),
        ReputationLevel.regular,
      );
      expect(
        computeReputationLevel(acceptedCount: 30, reputation: 4.5),
        ReputationLevel.trusted,
      );
    });
  });

  group('Paid pricing quote calculator', () {
    test('calculates deterministic quote rounded up to nearest 10 PKR', () {
      final quote = calculatePaidQuote(
        estimatedMinutes: 5,
        targetResponses: 100,
        audience: AudienceGroup.universityStudents,
        deadlineDays: 10,
      );
      // perResponse = 12 * 5 * 1.0 * 1.0 * 1.0 = 60; subtotal = 6000; *1.10 = 6600
      expect(quote.perResponsePkr, 60);
      expect(quote.totalPkr, 6600);
      expect(quote.totalPkr % 10, 0);
    });

    test('applies urgency, audience, and strict quality multipliers', () {
      final urgent = calculatePaidQuote(
        estimatedMinutes: 4,
        targetResponses: 50,
        audience: AudienceGroup.workingProfessionals,
        deadlineDays: 2,
        quality: QualityLevel.strict,
      );
      expect(urgent.urgencyMultiplier, 1.35);
      expect(urgent.audienceMultiplier, 1.6);
      expect(urgent.qualityMultiplier, 1.2);
      expect(urgent.totalPkr % 10, 0);
    });
  });

  group('InputValidators & CSV formula safety', () {
    test('validates and masks Pakistani mobile numbers and IBAN', () {
      expect(InputValidators.isValidPkPhone('3001234567'), isTrue);
      expect(InputValidators.isValidPkPhone('0300-1234567'), isTrue);
      expect(InputValidators.isValidPkPhone('+92 300 1234567'), isTrue);
      expect(InputValidators.isValidPkPhone('2001234567'), isFalse);
      expect(InputValidators.maskPhone('3001234567'), '+92 3** ***4567');
      expect(
        InputValidators.isValidPkIban('PK36SCBL0000001123456702'),
        isTrue,
      );
      expect(InputValidators.isValidPkIban('INVALID'), isFalse);
    });

    test('neutralizes CSV formula injection and escapes quotes/commas', () {
      expect(CsvSafe.sanitizeCell('=SUM(A1:A5)'), "'=SUM(A1:A5)");
      expect(CsvSafe.sanitizeCell('+cmd'), "'+cmd");
      expect(CsvSafe.sanitizeCell('-2+3'), "'-2+3");
      expect(CsvSafe.sanitizeCell('@HYPERLINK'), "'@HYPERLINK");
      expect(CsvSafe.sanitizeCell('Hello, "world"'), '"Hello, ""world"""');
      final csv = CsvSafe.buildCsv(
        headers: ['ID', 'Answer'],
        rows: [
          ['#0001', '=1+1'],
        ],
      );
      expect(csv, contains("'=1+1"));
    });

    test('share token and passcode hashing work deterministically', () {
      final token = SecurityCrypto.generateShareToken();
      expect(InputValidators.isValidShareToken(token), isTrue);
      final hash = SecurityCrypto.hashPasscode('Raay2026!', salt: 'salt1');
      expect(
        SecurityCrypto.verifyPasscode(
          passcode: 'Raay2026!',
          salt: 'salt1',
          expectedHash: hash,
        ),
        isTrue,
      );
      expect(
        SecurityCrypto.verifyPasscode(
          passcode: 'WrongPass',
          salt: 'salt1',
          expectedHash: hash,
        ),
        isFalse,
      );
    });
  });

  group('QualityChecker rules (Section 7.4)', () {
    final survey = MockSeedData.buildSurveys().first;

    test('flags TOO_FAST and ATTENTION_FAIL but never auto-rejects', () {
      final result = QualityChecker.evaluate(
        survey: survey,
        answers: const [
          AnswerItem(questionId: 'ol_q1', value: 'First', answeredAtMs: 1),
          AnswerItem(questionId: 'ol_q7', value: 'Disagree', answeredAtMs: 2),
          AnswerItem(
            questionId: 'ol_q8',
            value: 'Better internet stability for evening classes.',
            answeredAtMs: 3,
          ),
        ],
        durationMs: 15000,
        respondentId: 'u_new',
        deviceHash: 'dev_unique',
        ipHash: 'ip_unique',
        existingResponses: const [],
      );

      expect(result.status, ResponseStatus.flagged);
      expect(
        result.flags.map((f) => f.code),
        containsAll([FlagCode.tooFast, FlagCode.attentionFail]),
      );
    });

    test('flags STRAIGHT_LINING on 5+ consecutive identical choices', () {
      final likertSurvey = SurveyModel(
        id: 's_sl',
        ownerId: 'owner',
        ownerShortName: 'O',
        ownerReputation: 4.5,
        ownerStudiesCount: 1,
        title: 'Likert Test',
        description: '',
        audience: const SurveyAudience(group: AudienceGroup.generalPublic),
        targetResponses: 50,
        estimatedMinutes: 3,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        anonymous: true,
        access: SurveyAccess.community,
        createdAt: DateTime.now(),
        questions: List.generate(
          5,
          (i) => QuestionModel(
            id: 'lq_$i',
            type: QuestionType.likert,
            text: 'Statement $i',
            order: i,
          ),
        ),
      );

      final result = QualityChecker.evaluate(
        survey: likertSurvey,
        answers: List.generate(
          5,
          (i) => AnswerItem(questionId: 'lq_$i', value: '3', answeredAtMs: i),
        ),
        durationMs: 120000,
        respondentId: 'u1',
        deviceHash: 'd1',
        ipHash: 'ip1',
        existingResponses: const [],
      );

      expect(result.status, ResponseStatus.flagged);
      expect(result.flags.any((f) => f.code == FlagCode.straightLining), isTrue);
    });

    test('NETWORK_SIGNAL alone does not flag a genuine response', () {
      final now = DateTime.now();
      final existing = List.generate(
        11,
        (i) => SurveyResponse(
          id: 'r_$i',
          displayCode: '#000$i',
          surveyId: 'other_survey',
          respondentId: 'u_$i',
          answers: const [],
          durationMs: 200000,
          deviceHash: 'dev_$i',
          ipHash: 'shared_campus_ip',
          status: ResponseStatus.accepted,
          flags: const [],
          createdAt: now.subtract(const Duration(minutes: 10)),
        ),
      );

      final result = QualityChecker.evaluate(
        survey: survey,
        answers: const [
          AnswerItem(questionId: 'ol_q1', value: 'Second', answeredAtMs: 1),
          AnswerItem(questionId: 'ol_q7', value: 'Agree', answeredAtMs: 2),
          AnswerItem(
            questionId: 'ol_q8',
            value: 'Upload recorded lectures for revision.',
            answeredAtMs: 3,
          ),
        ],
        durationMs: 240000,
        respondentId: 'u_clean',
        deviceHash: 'dev_clean',
        ipHash: 'shared_campus_ip',
        existingResponses: existing,
        now: now,
      );

      expect(result.status, ResponseStatus.accepted);
      expect(result.flags.any((f) => f.code == FlagCode.networkSignal), isTrue);
    });
  });
}
