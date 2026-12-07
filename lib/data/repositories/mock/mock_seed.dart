import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/security/device_id.dart';
import 'package:raay/data/models/models.dart';

/// Deterministic seed data matching Appendix B of RAAY_AGENT_BRIEF.md.
abstract final class MockSeedData {
  static const String ayeshaUid = 'user_ayesha';
  static const String bilalUid = 'user_bilal';
  static const String sanaUid = 'user_sana';
  static const String hamzaUid = 'user_hamza';
  static const String demoUid = 'user_demo';

  static const String onlineLearningSurveyId = 'srv_online_learning';
  static const String sleepAndStudyOwnedId = 'srv_sleep_owned';
  static const String onlineShoppingOwnedId = 'srv_shopping_owned';
  static const String campusFoodId = 'srv_campus_food';
  static const String shoppingPkId = 'srv_shopping_pk';
  static const String sleepCommunityId = 'srv_sleep_community';
  static const String ayeshaRejectedResponseId = 'resp_ayesha_rejected';

  static Map<String, AppUser> buildUsers() {
    final now = DateTime.now();
    return {
      ayeshaUid: AppUser(
        uid: ayeshaUid,
        displayName: 'Ayesha Raza',
        maskedPhone: '+92 3** ***4512',
        language: 'en',
        phoneVerified: true,
        isDemo: false,
        createdAt: now.subtract(const Duration(days: 45)),
        reputation: 4.6,
        answeredCount: 14,
        createdCount: 2,
        acceptedCount: 34,
        rejectedCount: 1,
        age: 22,
        audienceGroup: AudienceGroup.universityStudents.name,
      ),
      bilalUid: AppUser(
        uid: bilalUid,
        displayName: 'Bilal Ahmed',
        maskedPhone: '+92 3** ***8821',
        language: 'en',
        phoneVerified: true,
        isDemo: false,
        createdAt: now.subtract(const Duration(days: 60)),
        reputation: 4.5,
        answeredCount: 22,
        createdCount: 12,
        acceptedCount: 21,
        rejectedCount: 1,
        age: 23,
        audienceGroup: AudienceGroup.universityStudents.name,
      ),
      sanaUid: AppUser(
        uid: sanaUid,
        displayName: 'Sana Khan',
        maskedPhone: '+92 3** ***1920',
        language: 'en',
        phoneVerified: true,
        isDemo: false,
        createdAt: now.subtract(const Duration(days: 90)),
        reputation: 4.8,
        answeredCount: 35,
        createdCount: 8,
        acceptedCount: 35,
        rejectedCount: 0,
        age: 26,
        audienceGroup: AudienceGroup.workingProfessionals.name,
      ),
      hamzaUid: AppUser(
        uid: hamzaUid,
        displayName: 'Hamza Tariq',
        maskedPhone: '+92 3** ***7740',
        language: 'en',
        phoneVerified: true,
        isDemo: false,
        createdAt: now.subtract(const Duration(days: 20)),
        reputation: 4.2,
        answeredCount: 9,
        createdCount: 3,
        acceptedCount: 9,
        rejectedCount: 0,
        age: 21,
        audienceGroup: AudienceGroup.universityStudents.name,
      ),
    };
  }

  static Map<String, Wallet> buildWallets() => {
    ayeshaUid: const Wallet(
      uid: ayeshaUid,
      credits: 120,
      creditsPending: 8,
      walletPkr: 0,
    ),
    bilalUid: const Wallet(
      uid: bilalUid,
      credits: 240,
      creditsPending: 0,
      walletPkr: 600,
    ),
    sanaUid: const Wallet(
      uid: sanaUid,
      credits: 180,
      creditsPending: 0,
      walletPkr: 1200,
    ),
    hamzaUid: const Wallet(
      uid: hamzaUid,
      credits: 95,
      creditsPending: 5,
      walletPkr: 0,
    ),
  };

  static List<LedgerEntry> buildLedger() {
    final now = DateTime.now();
    return [
      LedgerEntry(
        id: 'led_1',
        uid: ayeshaUid,
        type: LedgerEntryType.bonus,
        amount: 100,
        refId: 'welcome',
        note: 'Welcome bonus (demo)',
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      LedgerEntry(
        id: 'led_2',
        uid: ayeshaUid,
        type: LedgerEntryType.earn,
        amount: 8,
        refId: campusFoodId,
        note: 'Answered Campus dining survey',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      LedgerEntry(
        id: 'led_3',
        uid: ayeshaUid,
        type: LedgerEntryType.spend,
        amount: -150,
        refId: onlineLearningSurveyId,
        note: 'Published Online learning survey',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      LedgerEntry(
        id: 'led_4',
        uid: ayeshaUid,
        type: LedgerEntryType.pending,
        amount: 8,
        refId: 'resp_pending_demo',
        note: 'Pending quality check',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ];
  }

  static List<QuestionModel> onlineLearningQuestions() => const [
    QuestionModel(
      id: 'ol_q1',
      type: QuestionType.dropdown,
      text: 'Which year are you in?',
      options: ['First', 'Second', 'Third', 'Fourth', 'Postgraduate'],
      order: 0,
    ),
    QuestionModel(
      id: 'ol_q2',
      type: QuestionType.singleChoice,
      text: 'How often do you join online classes?',
      options: ['Daily', 'Weekly', 'Rarely', 'Never'],
      order: 1,
    ),
    QuestionModel(
      id: 'ol_q3',
      type: QuestionType.likert,
      text: 'Online classes are easy to follow.',
      order: 2,
    ),
    QuestionModel(
      id: 'ol_q4',
      type: QuestionType.likert,
      text: 'I can ask questions when I need to.',
      order: 3,
    ),
    QuestionModel(
      id: 'ol_q5',
      type: QuestionType.singleChoice,
      text: 'Which device do you mostly use?',
      options: ['Phone', 'Laptop', 'Tablet'],
      order: 4,
    ),
    QuestionModel(
      id: 'ol_q6',
      type: QuestionType.multiChoice,
      text: 'Which problems do you face?',
      options: ['Internet', 'Audio', 'Platform', 'Time', 'None'],
      order: 5,
    ),
    QuestionModel(
      id: 'ol_q7',
      type: QuestionType.singleChoice,
      text: 'Select "Agree" to show you are reading.',
      options: ['Agree', 'Disagree'],
      isAttentionCheck: true,
      correctAnswer: 'Agree',
      order: 6,
    ),
    QuestionModel(
      id: 'ol_q8',
      type: QuestionType.openText,
      text: 'What one change would improve your online learning?',
      order: 7,
    ),
  ];

  static List<SurveyModel> buildSurveys() {
    final now = DateTime.now();
    return [
      // Ayesha's primary live survey (150 target, 87 accepted, 20 pending, 6 flagged)
      SurveyModel(
        id: onlineLearningSurveyId,
        ownerId: ayeshaUid,
        ownerShortName: 'Ayesha R.',
        ownerReputation: 4.6,
        ownerStudiesCount: 2,
        title: 'Online learning survey',
        description:
            'Understanding student experiences with online classes, connectivity, and classroom interaction across Pakistani universities.',
        audience: const SurveyAudience(
          group: AudienceGroup.universityStudents,
          ageMin: 18,
          ageMax: 25,
        ),
        targetResponses: 150,
        estimatedMinutes: 5,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        closesAt: now.add(const Duration(days: 6)),
        anonymous: true,
        access: SurveyAccess.community,
        questions: onlineLearningQuestions(),
        createdAt: now.subtract(const Duration(days: 5)),
        publishedAt: now.subtract(const Duration(days: 4)),
      ),
      // Ayesha's second live survey (3 flagged of 80)
      SurveyModel(
        id: sleepAndStudyOwnedId,
        ownerId: ayeshaUid,
        ownerShortName: 'Ayesha R.',
        ownerReputation: 4.6,
        ownerStudiesCount: 2,
        title: 'Sleep and study',
        description:
            'Exploring how exam-week sleep schedules affect concentration and study output.',
        audience: const SurveyAudience(
          group: AudienceGroup.universityStudents,
          ageMin: 18,
          ageMax: 26,
        ),
        targetResponses: 80,
        estimatedMinutes: 4,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        closesAt: now.add(const Duration(days: 9)),
        anonymous: true,
        access: SurveyAccess.community,
        questions: const [
          QuestionModel(
            id: 'ss_q1',
            type: QuestionType.dropdown,
            text: 'How many hours do you sleep on weeknights?',
            options: ['Under 5', '5-6', '7-8', '8+'],
            order: 0,
          ),
          QuestionModel(
            id: 'ss_q2',
            type: QuestionType.likert,
            text: 'I feel rested during morning lectures.',
            order: 1,
          ),
          QuestionModel(
            id: 'ss_q3',
            type: QuestionType.singleChoice,
            text: 'Select "Agree" to confirm you are reading.',
            options: ['Agree', 'Disagree'],
            isAttentionCheck: true,
            correctAnswer: 'Agree',
            order: 2,
          ),
          QuestionModel(
            id: 'ss_q4',
            type: QuestionType.openText,
            text: 'What keeps you awake late on study nights?',
            order: 3,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 10)),
        publishedAt: now.subtract(const Duration(days: 9)),
      ),
      // Ayesha's third survey (0 flagged of 40)
      SurveyModel(
        id: onlineShoppingOwnedId,
        ownerId: ayeshaUid,
        ownerShortName: 'Ayesha R.',
        ownerReputation: 4.6,
        ownerStudiesCount: 2,
        title: 'Online shopping',
        description:
            'Quick study on cash-on-delivery preferences and return trust.',
        audience: const SurveyAudience(
          group: AudienceGroup.generalPublic,
          ageMin: 18,
          ageMax: 45,
        ),
        targetResponses: 40,
        estimatedMinutes: 3,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        closesAt: now.add(const Duration(days: 12)),
        anonymous: true,
        access: SurveyAccess.community,
        questions: const [
          QuestionModel(
            id: 'os_q1',
            type: QuestionType.singleChoice,
            text: 'How do you usually pay for online orders?',
            options: ['Cash on delivery', 'Debit/Credit card', 'Mobile wallet'],
            order: 0,
          ),
          QuestionModel(
            id: 'os_q2',
            type: QuestionType.likert,
            text: 'Product reviews strongly affect my buying decision.',
            order: 1,
          ),
          QuestionModel(
            id: 'os_q3',
            type: QuestionType.singleChoice,
            text: 'To show you are reading, select "Agree".',
            options: ['Agree', 'Disagree'],
            isAttentionCheck: true,
            correctAnswer: 'Agree',
            order: 2,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 14)),
        publishedAt: now.subtract(const Duration(days: 13)),
      ),
      // Community survey 1: Campus food habits (Bilal A., 4.5, 6 min, 8 credits, Exchange, 12 questions)
      SurveyModel(
        id: campusFoodId,
        ownerId: bilalUid,
        ownerShortName: 'Bilal A.',
        ownerReputation: 4.5,
        ownerStudiesCount: 12,
        title: 'Campus food habits',
        description:
            'Studying lunch budgets, cafeteria hygiene perceptions, and healthy meal demand on university campuses.',
        audience: const SurveyAudience(
          group: AudienceGroup.universityStudents,
          ageMin: 18,
          ageMax: 25,
        ),
        targetResponses: 120,
        estimatedMinutes: 6,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        closesAt: now.add(const Duration(days: 7)),
        anonymous: true,
        access: SurveyAccess.community,
        questions: [
          const QuestionModel(
            id: 'cf_q1',
            type: QuestionType.singleChoice,
            text: 'How often do you eat at the campus cafeteria?',
            options: ['Daily', '3-4 times a week', 'Once a week', 'Rarely'],
            order: 0,
          ),
          const QuestionModel(
            id: 'cf_q2',
            type: QuestionType.dropdown,
            text: 'What is your typical daily lunch budget on campus?',
            options: ['Under PKR 200', 'PKR 200-400', 'PKR 400-600', 'Over PKR 600'],
            order: 1,
          ),
          const QuestionModel(
            id: 'cf_q3',
            type: QuestionType.likert,
            text: 'The campus cafeteria offers good value for money.',
            order: 2,
          ),
          const QuestionModel(
            id: 'cf_q4',
            type: QuestionType.likert,
            text: 'Healthy meal options are easy to find on campus.',
            order: 3,
          ),
          const QuestionModel(
            id: 'cf_q5',
            type: QuestionType.likert,
            text: 'Food hygiene standards on campus meet my expectations.',
            order: 4,
          ),
          const QuestionModel(
            id: 'cf_q6',
            type: QuestionType.singleChoice,
            text: 'To show you are reading, select "Agree".',
            options: ['Agree', 'Disagree'],
            isAttentionCheck: true,
            correctAnswer: 'Agree',
            order: 5,
          ),
          const QuestionModel(
            id: 'cf_q7',
            type: QuestionType.multiChoice,
            text: 'What influences your lunch choice most?',
            options: ['Price', 'Taste', 'Queue time', 'Nutrition', 'Friends'],
            order: 6,
          ),
          const QuestionModel(
            id: 'cf_q8',
            type: QuestionType.yesNo,
            text: 'Do you bring homemade lunch to campus at least twice a week?',
            options: ['Yes', 'No'],
            order: 7,
          ),
          const QuestionModel(
            id: 'cf_q9',
            type: QuestionType.rating,
            text: 'Rate the seating comfort of your main cafeteria.',
            order: 8,
          ),
          const QuestionModel(
            id: 'cf_q10',
            type: QuestionType.singleChoice,
            text: 'Which meal time is busiest at your campus?',
            options: ['Breakfast', 'Mid-morning', 'Lunch', 'Evening tea'],
            order: 9,
          ),
          const QuestionModel(
            id: 'cf_q11',
            type: QuestionType.likert,
            text: 'I would use a pre-order mobile queue for campus meals.',
            order: 10,
          ),
          const QuestionModel(
            id: 'cf_q12',
            type: QuestionType.openText,
            text: 'What single dish or improvement would make campus dining better?',
            order: 11,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 3)),
        publishedAt: now.subtract(const Duration(days: 2)),
      ),
      // Community survey 2: Online shopping in Pakistan (Sana K., 4.8, 8 min, PKR 120, Paid)
      SurveyModel(
        id: shoppingPkId,
        ownerId: sanaUid,
        ownerShortName: 'Sana K.',
        ownerReputation: 4.8,
        ownerStudiesCount: 8,
        title: 'Online shopping in Pakistan',
        description:
            'Market research on e-commerce delivery reliability, payment trust, and mobile shopping behavior across Pakistan.',
        audience: const SurveyAudience(
          group: AudienceGroup.generalPublic,
          ageMin: 18,
          ageMax: 45,
        ),
        targetResponses: 100,
        estimatedMinutes: 8,
        mode: CollectionMode.paid,
        paidRewardPkr: 120,
        quote: calculatePaidQuote(
          estimatedMinutes: 8,
          targetResponses: 100,
          audience: AudienceGroup.generalPublic,
          deadlineDays: 7,
        ),
        status: SurveyStatus.live,
        closeRule: CloseRule.date,
        closesAt: now.add(const Duration(days: 5)),
        anonymous: false,
        access: SurveyAccess.community,
        questions: const [
          QuestionModel(
            id: 'sp_q1',
            type: QuestionType.singleChoice,
            text: 'How often do you shop online?',
            options: ['Weekly', 'Monthly', 'Every few months', 'Rarely'],
            order: 0,
          ),
          QuestionModel(
            id: 'sp_q2',
            type: QuestionType.multiChoice,
            text: 'Which categories do you buy online most?',
            options: ['Clothing', 'Electronics', 'Groceries', 'Books', 'Beauty'],
            order: 1,
          ),
          QuestionModel(
            id: 'sp_q3',
            type: QuestionType.likert,
            text: 'Delivery timelines are usually accurate.',
            order: 2,
          ),
          QuestionModel(
            id: 'sp_q4',
            type: QuestionType.singleChoice,
            text: 'Select "Agree" to show you are reading.',
            options: ['Agree', 'Disagree'],
            isAttentionCheck: true,
            correctAnswer: 'Agree',
            order: 3,
          ),
          QuestionModel(
            id: 'sp_q5',
            type: QuestionType.openText,
            text: 'What would make you trust digital prepayment more?',
            order: 4,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 2)),
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
      // Community survey 3: Sleep and study (Hamza R., 4.2, 4 min, 5 credits, Exchange)
      SurveyModel(
        id: sleepCommunityId,
        ownerId: hamzaUid,
        ownerShortName: 'Hamza R.',
        ownerReputation: 4.2,
        ownerStudiesCount: 3,
        title: 'Sleep and study habits',
        description:
            'Short study on late-night screen time, caffeine intake, and morning focus among university students.',
        audience: const SurveyAudience(
          group: AudienceGroup.universityStudents,
          ageMin: 18,
          ageMax: 25,
        ),
        targetResponses: 60,
        estimatedMinutes: 4,
        mode: CollectionMode.exchange,
        status: SurveyStatus.live,
        closeRule: CloseRule.target,
        closesAt: now.add(const Duration(days: 10)),
        anonymous: true,
        access: SurveyAccess.community,
        questions: const [
          QuestionModel(
            id: 'sc_q1',
            type: QuestionType.dropdown,
            text: 'Average hours of sleep per night?',
            options: ['Less than 5', '5 to 6', '7 to 8', 'More than 8'],
            order: 0,
          ),
          QuestionModel(
            id: 'sc_q2',
            type: QuestionType.likert,
            text: 'I use my phone in bed right before sleeping.',
            order: 1,
          ),
          QuestionModel(
            id: 'sc_q3',
            type: QuestionType.singleChoice,
            text: 'To show you are reading, select "Agree".',
            options: ['Agree', 'Disagree'],
            isAttentionCheck: true,
            correctAnswer: 'Agree',
            order: 2,
          ),
          QuestionModel(
            id: 'sc_q4',
            type: QuestionType.openText,
            text: 'What helps you sleep better during exams?',
            order: 3,
          ),
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        publishedAt: now.subtract(const Duration(hours: 20)),
      ),
    ];
  }

  /// Generates 150 realistic responses for Online learning survey (87 accepted, 20 pending,
  /// 6 flagged, 37 more accepted/varied? Wait: keep exact Appendix B counts visible:
  /// 87 accepted, 20 pending, 6 flagged, plus 37 rejected/archived or wait: let's match
  /// 87 accepted, 20 pending, 6 flagged on Online learning survey + 30 open-text answers,
  /// 3 flagged on Sleep and study, and 1 rejected response for Ayesha!).
  static List<SurveyResponse> buildResponses() {
    final now = DateTime.now();
    final list = <SurveyResponse>[];
    final years = ['First', 'Second', 'Third', 'Fourth', 'Postgraduate'];
    final freq = ['Daily', 'Weekly', 'Rarely', 'Never'];
    final devices = ['Phone', 'Laptop', 'Tablet'];
    final problems = ['Internet', 'Audio', 'Platform', 'Time', 'None'];
    final openSamples = [
      'Better internet stability and recorded lectures for revision.',
      'Shorter interactive sessions with clear slides before class.',
      'Upload lecture recordings right after class ends.',
      'Provide downloadable PDFs for low-bandwidth students.',
      'More Q&A time at the end of each online session.',
      'Use lighter video platforms that work well on mobile data.',
      'Share weekly schedules and assignment deadlines in one place.',
      'Encourage live polls so students stay engaged.',
      'Clear audio microphones for instructors would help a lot.',
      'Break 2-hour classes into two focused 45-minute blocks.',
    ];

    List<AnswerItem> makeAnswers(int i, {bool failAttention = false}) {
      final year = years[i % years.length];
      final f = freq[(i * 3) % freq.length];
      final l1 = ((i % 5) + 1).toString();
      final l2 = (((i + 2) % 5) + 1).toString();
      final dev = devices[(i + 1) % devices.length];
      final prob = [problems[i % problems.length], problems[(i + 2) % problems.length]];
      final att = failAttention ? 'Disagree' : 'Agree';
      final open = i < 30
          ? '${openSamples[i % openSamples.length]} (Response #${i + 1})'
          : openSamples[i % openSamples.length];
      final t = now.millisecondsSinceEpoch;
      return [
        AnswerItem(questionId: 'ol_q1', value: year, answeredAtMs: t - 240000),
        AnswerItem(questionId: 'ol_q2', value: f, answeredAtMs: t - 210000),
        AnswerItem(questionId: 'ol_q3', value: l1, answeredAtMs: t - 180000),
        AnswerItem(questionId: 'ol_q4', value: l2, answeredAtMs: t - 150000),
        AnswerItem(questionId: 'ol_q5', value: dev, answeredAtMs: t - 120000),
        AnswerItem(questionId: 'ol_q6', value: prob, answeredAtMs: t - 90000),
        AnswerItem(questionId: 'ol_q7', value: att, answeredAtMs: t - 60000),
        AnswerItem(questionId: 'ol_q8', value: open, answeredAtMs: t - 10000),
      ];
    }

    // 87 accepted responses for Online learning survey
    for (var i = 0; i < 87; i++) {
      final numCode = (i + 1).toString().padLeft(4, '0');
      list.add(
        SurveyResponse(
          id: 'resp_ol_acc_$i',
          displayCode: '#$numCode',
          surveyId: onlineLearningSurveyId,
          respondentId: 'resp_user_$i',
          answers: makeAnswers(i),
          durationMs: 220000 + (i % 5) * 30000,
          deviceHash: SecurityCrypto.hmacSha256Hex('dev_acc_$i', pepper: 'mock'),
          ipHash: SecurityCrypto.hmacSha256Hex('ip_${i % 20}', pepper: 'mock'),
          status: ResponseStatus.accepted,
          flags: const [],
          createdAt: now.subtract(Duration(hours: 96 - (i % 72))),
        ),
      );
    }

    // 20 pending responses for Online learning survey
    for (var i = 0; i < 20; i++) {
      final numCode = (100 + i).toString().padLeft(4, '0');
      list.add(
        SurveyResponse(
          id: 'resp_ol_pen_$i',
          displayCode: '#$numCode',
          surveyId: onlineLearningSurveyId,
          respondentId: 'resp_pen_$i',
          answers: makeAnswers(i + 10),
          durationMs: 250000,
          deviceHash: SecurityCrypto.hmacSha256Hex('dev_pen_$i', pepper: 'mock'),
          ipHash: SecurityCrypto.hmacSha256Hex('ip_p_$i', pepper: 'mock'),
          status: ResponseStatus.pending,
          flags: const [],
          createdAt: now.subtract(Duration(hours: i + 1)),
        ),
      );
    }

    // 6 flagged responses for Online learning survey (including #0151, #0158, #0163)
    final flaggedSpecs = [
      (
        id: 'resp_ol_flg_1',
        code: '#0151',
        durationMs: 40000,
        failAtt: false,
        flags: const [ResponseFlag(code: FlagCode.tooFast, detail: 'Too fast (40 s)')],
      ),
      (
        id: 'resp_ol_flg_2',
        code: '#0158',
        durationMs: 210000,
        failAtt: true,
        flags: const [
          ResponseFlag(code: FlagCode.attentionFail, detail: 'Failed attention check'),
        ],
      ),
      (
        id: 'resp_ol_flg_3',
        code: '#0163',
        durationMs: 195000,
        failAtt: false,
        flags: const [
          ResponseFlag(code: FlagCode.duplicateDevice, detail: 'Same device as #0158'),
        ],
      ),
      (
        id: 'resp_ol_flg_4',
        code: '#0165',
        durationMs: 32000,
        failAtt: false,
        flags: const [ResponseFlag(code: FlagCode.tooFast, detail: 'Too fast (32 s)')],
      ),
      (
        id: 'resp_ol_flg_5',
        code: '#0169',
        durationMs: 38000,
        failAtt: false,
        flags: const [ResponseFlag(code: FlagCode.tooFast, detail: 'Too fast (38 s)')],
      ),
      (
        id: 'resp_ol_flg_6',
        code: '#0172',
        durationMs: 180000,
        failAtt: false,
        flags: const [
          ResponseFlag(code: FlagCode.duplicateDevice, detail: 'Same device as #0165'),
        ],
      ),
    ];

    for (var i = 0; i < flaggedSpecs.length; i++) {
      final spec = flaggedSpecs[i];
      list.add(
        SurveyResponse(
          id: spec.id,
          displayCode: spec.code,
          surveyId: onlineLearningSurveyId,
          respondentId: 'resp_flg_$i',
          answers: makeAnswers(i + 40, failAttention: spec.failAtt),
          durationMs: spec.durationMs,
          deviceHash: SecurityCrypto.hmacSha256Hex('dev_flg_$i', pepper: 'mock'),
          ipHash: SecurityCrypto.hmacSha256Hex('ip_flg_$i', pepper: 'mock'),
          status: ResponseStatus.flagged,
          flags: spec.flags,
          createdAt: now.subtract(Duration(hours: 12 - i)),
        ),
      );
    }

    // 3 flagged responses on Ayesha's "Sleep and study" survey
    for (var i = 0; i < 3; i++) {
      list.add(
        SurveyResponse(
          id: 'resp_ss_flg_$i',
          displayCode: '#020${i + 1}',
          surveyId: sleepAndStudyOwnedId,
          respondentId: 'resp_ss_u_$i',
          answers: const [
            AnswerItem(questionId: 'ss_q1', value: '5-6', answeredAtMs: 1000),
            AnswerItem(questionId: 'ss_q2', value: '3', answeredAtMs: 2000),
            AnswerItem(questionId: 'ss_q3', value: 'Disagree', answeredAtMs: 3000),
            AnswerItem(questionId: 'ss_q4', value: 'Late assignments', answeredAtMs: 4000),
          ],
          durationMs: 28000,
          deviceHash: SecurityCrypto.hmacSha256Hex('dev_ss_$i', pepper: 'mock'),
          ipHash: SecurityCrypto.hmacSha256Hex('ip_ss_$i', pepper: 'mock'),
          status: ResponseStatus.flagged,
          flags: const [
            ResponseFlag(code: FlagCode.tooFast, detail: 'Too fast (28 s)'),
            ResponseFlag(code: FlagCode.attentionFail, detail: 'Failed attention check'),
          ],
          createdAt: now.subtract(Duration(hours: 6 + i)),
        ),
      );
    }

    // 1 rejected response for Ayesha to drive Screen 13 (Rejected response)
    list.add(
      SurveyResponse(
        id: ayeshaRejectedResponseId,
        displayCode: '#0312',
        surveyId: 'srv_external_study',
        respondentId: ayeshaUid,
        answers: const [
          AnswerItem(questionId: 'ext_q1', value: 'Disagree', answeredAtMs: 1000),
        ],
        durationMs: 120000,
        deviceHash: SecurityCrypto.hmacSha256Hex('dev_ayesha', pepper: 'mock'),
        ipHash: SecurityCrypto.hmacSha256Hex('ip_ayesha', pepper: 'mock'),
        status: ResponseStatus.rejected,
        flags: const [
          ResponseFlag(
            code: FlagCode.attentionFail,
            detail: 'Attention check failed',
          ),
        ],
        decision: ReviewDecision(
          by: bilalUid,
          at: now.subtract(const Duration(hours: 4)),
          approved: false,
          note: 'Attention check failed',
        ),
        createdAt: now.subtract(const Duration(hours: 18)),
      ),
    );

    return list;
  }

  static Map<String, ShareLinkModel> buildShareLinks() => {
    onlineLearningSurveyId: const ShareLinkModel(
      shareId: 'sh_online_learning',
      surveyId: onlineLearningSurveyId,
      token: 'raayOnlineLearningDemoToken01',
      access: SurveyAccess.community,
    ),
  };
}
