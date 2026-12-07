import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/security/device_id.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/utils/quality_checker.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';
import 'package:raay/data/repositories/repositories.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._store);

  final MockStore _store;
  final Map<String, int> _otpAttempts = {};
  final Map<String, DateTime> _otpLockUntil = {};

  @override
  AppUser? get currentUser {
    _store.ensureInitialized();
    return _store.currentUser;
  }

  @override
  Stream<AppUser?> watchUser() {
    _store.ensureInitialized();
    return _store.userStream;
  }

  @override
  Future<void> sendOtp(String phoneE164) async {
    _store.ensureInitialized();
    if (!InputValidators.isValidPkPhone(phoneE164)) {
      throw const RepositoryException(
        'Enter a valid Pakistani mobile number (3XX XXXXXXX).',
        code: 'invalid-phone',
      );
    }
    final locked = _otpLockUntil[phoneE164];
    if (locked != null && DateTime.now().isBefore(locked)) {
      throw const RepositoryException(
        'Too many attempts. Please wait before requesting another code.',
        code: 'otp-locked',
      );
    }
  }

  @override
  Future<({AppUser user, bool isNewAccount})> verifyOtp({
    required String phoneE164,
    required String code,
  }) async {
    _store.ensureInitialized();
    final normalized = InputValidators.formatE164PkPhone(phoneE164);
    final locked = _otpLockUntil[normalized];
    if (locked != null && DateTime.now().isBefore(locked)) {
      throw const RepositoryException(
        'Too many wrong attempts. Please wait a few minutes and try again.',
        code: 'otp-locked',
      );
    }

    if (code.trim() != AppLimits.mockOtpCode) {
      final attempts = (_otpAttempts[normalized] ?? 0) + 1;
      _otpAttempts[normalized] = attempts;
      if (attempts >= AppLimits.otpMaxAttempts) {
        _otpLockUntil[normalized] = DateTime.now().add(const Duration(minutes: 5));
        throw const RepositoryException(
          'Too many wrong attempts. Code entry is temporarily locked.',
          code: 'otp-locked',
        );
      }
      final left = AppLimits.otpMaxAttempts - attempts;
      throw RepositoryException(
        'Incorrect code. $left attempt${left == 1 ? '' : 's'} remaining. (Demo code: 123456)',
        code: 'wrong-otp',
      );
    }

    _otpAttempts.remove(normalized);
    _otpLockUntil.remove(normalized);

    final existingUid = _store.phoneToUid[normalized];
    if (existingUid != null && _store.users.containsKey(existingUid)) {
      _store.currentUid = existingUid;
      await _store.persist();
      _store.notifyUser();
      return (user: _store.users[existingUid]!, isNewAccount: false);
    }

    // Create a brand-new verified account with empty name so Profile Setup collects user details.
    final uid = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    final newUser = AppUser(
      uid: uid,
      displayName: '',
      maskedPhone: InputValidators.maskPhone(normalized),
      language: 'en',
      phoneVerified: true,
      isDemo: false,
      createdAt: now,
      profileCompleted: false,
      tutorialSeen: false,
    );
    _store.users[uid] = newUser;
    _store.phoneToUid[normalized] = uid;
    _store.wallets[uid] = Wallet(
      uid: uid,
      credits: welcomeBonusDemoCredits,
      creditsPending: 0,
      walletPkr: 0,
    );
    _store.ledger.insert(
      0,
      LedgerEntry(
        id: 'led_bonus_${now.millisecondsSinceEpoch}',
        uid: uid,
        type: LedgerEntryType.bonus,
        amount: welcomeBonusDemoCredits,
        refId: 'welcome_bonus',
        note: 'Rs 100 welcome bonus (demo)',
        createdAt: now,
      ),
    );
    _store.addNotification(
      uid: uid,
      title: 'Welcome to RAAY!',
      body: 'Your Rs 100 demo welcome credit has been added to your wallet.',
      route: '/profile',
    );
    _store.currentUid = uid;
    await _store.persist();
    _store.notifyUser();
    return (user: newUser, isNewAccount: true);
  }

  @override
  Future<AppUser> enterDemoMode() async {
    _store.ensureInitialized();
    final ayesha = _store.users[MockSeedData.ayeshaUid]!;
    final demoUser = ayesha.copyWith(isDemo: true);
    _store.users[MockSeedData.ayeshaUid] = demoUser;
    _store.currentUid = MockSeedData.ayeshaUid;
    await _store.persist();
    _store.notifyUser();
    return demoUser;
  }

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? language,
    bool? notificationsOn,
    PayoutMethodConfig? payoutMethod,
    int? age,
    String? audienceGroup,
    String? city,
    String? institution,
    bool? profileCompleted,
    bool? tutorialSeen,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    final updated = user.copyWith(
      displayName: displayName ?? user.displayName,
      language: language ?? user.language,
      notificationsOn: notificationsOn ?? user.notificationsOn,
      payoutMethod: payoutMethod ?? user.payoutMethod,
      age: age ?? user.age,
      audienceGroup: audienceGroup ?? user.audienceGroup,
      city: city ?? user.city,
      institution: institution ?? user.institution,
      profileCompleted: profileCompleted ?? user.profileCompleted,
      tutorialSeen: tutorialSeen ?? user.tutorialSeen,
    );
    _store.users[user.uid] = updated;
    await _store.persist();
    _store.notifyUser();
    return updated;
  }

  @override
  Future<AppUser> toggleBookmark(String surveyId) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    final list = List<String>.from(user.bookmarkedSurveyIds);
    if (list.contains(surveyId)) {
      list.remove(surveyId);
    } else {
      list.add(surveyId);
    }
    final updated = user.copyWith(bookmarkedSurveyIds: list);
    _store.users[user.uid] = updated;
    await _store.persist();
    _store.notifyUser();
    return updated;
  }

  @override
  Future<void> switchAccountForTesting(String uid) async {
    _store.ensureInitialized();
    if (!_store.users.containsKey(uid)) {
      throw const RepositoryException('Account not found.', code: 'not-found');
    }
    _store.currentUid = uid;
    await _store.persist();
    _store.notifyUser();
  }

  @override
  Future<void> logout() async {
    _store.ensureInitialized();
    _store.currentUid = null;
    await _store.persist();
    _store.notifyUser();
  }

  @override
  Future<void> deleteMyAccount() async {
    _store.ensureInitialized();
    final uid = _store.currentUid;
    if (uid == null) return;
    // Anonymise submitted responses per Section 9.
    for (var i = 0; i < _store.responses.length; i++) {
      if (_store.responses[i].respondentId == uid) {
        _store.responses[i] = _store.responses[i].copyWith(
          respondentId: 'deleted_user',
        );
      }
    }
    _store.users.remove(uid);
    _store.phoneToUid.removeWhere((_, v) => v == uid);
    _store.wallets.remove(uid);
    _store.ledger.removeWhere((e) => e.uid == uid);
    _store.answerDrafts.clear();
    _store.currentUid = null;
    await _store.persist();
    _store.notifyUser();
  }
}

class MockSurveyRepository implements SurveyRepository {
  MockSurveyRepository(this._store);

  final MockStore _store;

  @override
  Future<List<SurveyModel>> listMySurveys(String ownerId) async {
    _store.ensureInitialized();
    await runAutoCloseCheck();
    final list = _store.surveys.values
        .where((s) => s.ownerId == ownerId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<SurveyModel>> listCommunitySurveys({required String currentUid}) async {
    _store.ensureInitialized();
    await runAutoCloseCheck();
    final answeredSurveyIds = _store.responses
        .where((r) => r.respondentId == currentUid)
        .map((r) => r.surveyId)
        .toSet();

    final list = _store.surveys.values
        .where(
          (s) =>
              s.status == SurveyStatus.live &&
              s.access == SurveyAccess.community &&
              s.ownerId != currentUid &&
              !answeredSurveyIds.contains(s.id),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<SurveyModel?> getSurvey(String surveyId) async {
    _store.ensureInitialized();
    return _store.surveys[surveyId];
  }

  @override
  Future<SurveyModel> saveDraft(SurveyModel draft) async {
    _store.ensureInitialized();
    final saved = draft.copyWith(status: SurveyStatus.draft);
    _store.surveys[saved.id] = saved;
    await _store.persist();
    return saved;
  }

  @override
  Future<void> deleteDraft(String surveyId) async {
    _store.ensureInitialized();
    final survey = _store.surveys[surveyId];
    if (survey != null && survey.status == SurveyStatus.draft) {
      _store.surveys.remove(surveyId);
      await _store.persist();
    }
  }

  @override
  Future<SurveyModel> publishSurvey({
    required SurveyModel draft,
    required CollectionMode mode,
    required CloseRule closeRule,
    required DateTime? closesAt,
    required bool anonymous,
    required int deadlineDays,
    QualityLevel qualityLevel = QualityLevel.standard,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null || user.isDemo) {
      throw const RepositoryException(
        'Sign up to publish surveys.',
        code: 'demo-restricted',
      );
    }
    if (!InputValidators.isValidSurveyTitle(draft.title)) {
      throw const RepositoryException(
        'Survey title must be 3 to 120 characters.',
        code: 'invalid-title',
      );
    }
    if (draft.questions.length < AppLimits.minQuestionsToPublish) {
      throw const RepositoryException(
        'Add at least 3 questions before publishing.',
        code: 'too-few-questions',
      );
    }

    final wallet = _store.wallets[user.uid] ??
        Wallet(uid: user.uid, credits: 0, creditsPending: 0, walletPkr: 0);
    PriceQuote? quote;

    if (mode == CollectionMode.exchange) {
      final cost = publishCostExchange(draft.targetResponses);
      if (wallet.credits < cost) {
        final short = cost - wallet.credits;
        throw RepositoryException(
          'You need $short more credits to publish this survey.',
          code: 'insufficient-credits',
        );
      }
      _store.wallets[user.uid] = wallet.copyWith(credits: wallet.credits - cost);
      _store.ledger.insert(
        0,
        LedgerEntry(
          id: 'led_pub_${DateTime.now().millisecondsSinceEpoch}',
          uid: user.uid,
          type: LedgerEntryType.spend,
          amount: -cost,
          refId: draft.id,
          note: 'Published ${draft.title}',
          createdAt: DateTime.now(),
        ),
      );
    } else {
      quote = calculatePaidQuote(
        estimatedMinutes: draft.estimatedMinutes,
        targetResponses: draft.targetResponses,
        audience: draft.audience.group,
        deadlineDays: deadlineDays,
        quality: qualityLevel,
      );
      _store.ledger.insert(
        0,
        LedgerEntry(
          id: 'led_paid_${DateTime.now().millisecondsSinceEpoch}',
          uid: user.uid,
          type: LedgerEntryType.spend,
          amount: -quote.totalPkr,
          refId: draft.id,
          note: 'Published ${draft.title} (demo paid)',
          createdAt: DateTime.now(),
          isPkr: true,
        ),
      );
    }

    final live = draft.copyWith(
      mode: mode,
      quote: quote,
      status: SurveyStatus.live,
      closeRule: closeRule,
      closesAt: closesAt ?? DateTime.now().add(Duration(days: deadlineDays)),
      anonymous: anonymous,
      publishedAt: DateTime.now(),
      paidRewardPkr: mode == CollectionMode.paid
          ? ((quote?.perResponsePkr ?? 60) * 0.6).round()
          : 0,
    );
    _store.surveys[live.id] = live;
    _store.users[user.uid] = user.copyWith(createdCount: user.createdCount + 1);
    _store.shareLinks.putIfAbsent(
      live.id,
      () => ShareLinkModel(
        shareId: 'sh_${live.id}',
        surveyId: live.id,
        token: SecurityCrypto.generateShareToken(),
        access: live.access,
      ),
    );
    await _store.persist();
    _store.notifyUser();
    return live;
  }

  @override
  Future<SurveyModel> duplicateSurvey(String surveyId) async {
    _store.ensureInitialized();
    final orig = _store.surveys[surveyId];
    if (orig == null) {
      throw const RepositoryException('Survey not found.', code: 'not-found');
    }
    final now = DateTime.now();
    final clone = SurveyModel(
      id: 'srv_${now.millisecondsSinceEpoch}',
      ownerId: orig.ownerId,
      ownerShortName: orig.ownerShortName,
      ownerReputation: orig.ownerReputation,
      ownerStudiesCount: orig.ownerStudiesCount,
      title: '${orig.title} (Copy)',
      description: orig.description,
      audience: orig.audience,
      targetResponses: orig.targetResponses,
      estimatedMinutes: orig.estimatedMinutes,
      mode: orig.mode,
      status: SurveyStatus.draft,
      closeRule: orig.closeRule,
      anonymous: orig.anonymous,
      access: orig.access,
      questions: orig.questions,
      createdAt: now,
    );
    _store.surveys[clone.id] = clone;
    await _store.persist();
    return clone;
  }

  @override
  Future<SurveyModel> togglePauseSurvey(String surveyId) async {
    _store.ensureInitialized();
    final survey = _store.surveys[surveyId];
    if (survey == null) {
      throw const RepositoryException('Survey not found.', code: 'not-found');
    }
    final nextStatus = survey.status == SurveyStatus.paused
        ? SurveyStatus.live
        : SurveyStatus.paused;
    final updated = survey.copyWith(status: nextStatus);
    _store.surveys[surveyId] = updated;
    await _store.persist();
    return updated;
  }

  @override
  Future<SurveyModel> closeSurvey(String surveyId) async {
    _store.ensureInitialized();
    final survey = _store.surveys[surveyId];
    if (survey == null) {
      throw const RepositoryException('Survey not found.', code: 'not-found');
    }
    if (survey.status == SurveyStatus.closed) return survey;

    final closed = survey.copyWith(status: SurveyStatus.closed);
    _store.surveys[surveyId] = closed;

    // Refund unspent exchange credits proportionally for unmet accepted responses (Section 7.2).
    if (survey.mode == CollectionMode.exchange) {
      final acceptedCount = _store.responses
          .where((r) => r.surveyId == surveyId && r.status == ResponseStatus.accepted)
          .length;
      final refund = earlyCloseRefundCredits(
        targetResponses: survey.targetResponses,
        acceptedResponses: acceptedCount,
      );
      if (refund > 0) {
        final w = _store.wallets[survey.ownerId];
        if (w != null) {
          _store.wallets[survey.ownerId] = w.copyWith(credits: w.credits + refund);
          _store.ledger.insert(
            0,
            LedgerEntry(
              id: 'led_ref_${DateTime.now().millisecondsSinceEpoch}',
              uid: survey.ownerId,
              type: LedgerEntryType.release,
              amount: refund,
              refId: surveyId,
              note: 'Unspent credits refunded (${survey.title})',
              createdAt: DateTime.now(),
            ),
          );
        }
      }
    }

    await _store.persist();
    return closed;
  }

  @override
  Future<void> runAutoCloseCheck() async {
    _store.ensureInitialized();
    final now = DateTime.now();
    final toClose = <String>[];
    for (final s in _store.surveys.values) {
      if (s.status != SurveyStatus.live) continue;
      if (s.closeRule == CloseRule.target) {
        final accepted = _store.responses
            .where((r) => r.surveyId == s.id && r.status == ResponseStatus.accepted)
            .length;
        if (accepted >= s.targetResponses) {
          toClose.add(s.id);
        }
      } else if (s.closesAt != null && now.isAfter(s.closesAt!)) {
        toClose.add(s.id);
      }
    }
    for (final id in toClose) {
      await closeSurvey(id);
    }
  }
}

class MockResponseRepository implements ResponseRepository {
  MockResponseRepository(this._store);

  final MockStore _store;

  @override
  Future<List<SurveyResponse>> listResponsesForSurvey(String surveyId) async {
    _store.ensureInitialized();
    final list = _store.responses.where((r) => r.surveyId == surveyId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<SurveyResponse>> listMyResponses(String respondentId) async {
    _store.ensureInitialized();
    final list = _store.responses
        .where((r) => r.respondentId == respondentId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<SurveyResponse?> getResponse(String responseId) async {
    _store.ensureInitialized();
    return _store.responses.cast<SurveyResponse?>().firstWhere(
      (r) => r?.id == responseId,
      orElse: () => null,
    );
  }

  @override
  Future<SurveyResponse> submitResponse({
    required String surveyId,
    required List<AnswerItem> answers,
    required int durationMs,
    String? deviceFingerprintOverride,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null || user.isDemo) {
      throw const RepositoryException(
        'Sign up to submit survey responses.',
        code: 'demo-restricted',
      );
    }
    if (!user.phoneVerified) {
      throw const RepositoryException(
        'Phone verification is required before answering.',
        code: 'unverified',
      );
    }
    final survey = _store.surveys[surveyId];
    if (survey == null || survey.status != SurveyStatus.live) {
      throw const RepositoryException(
        'This survey is no longer accepting responses.',
        code: 'survey-closed',
      );
    }
    if (survey.ownerId == user.uid) {
      throw const RepositoryException(
        'You cannot answer your own survey.',
        code: 'owner-cannot-answer',
      );
    }
    final alreadyAnswered = _store.responses.any(
      (r) => r.surveyId == surveyId && r.respondentId == user.uid,
    );
    if (alreadyAnswered) {
      throw const RepositoryException(
        'You have already submitted a response to this survey.',
        code: 'duplicate-account',
      );
    }

    final deviceHash = SecurityCrypto.hmacSha256Hex(
      deviceFingerprintOverride ?? 'mock_device_${user.uid}',
      pepper: 'mock_pepper',
    );
    final ipHash = SecurityCrypto.hmacSha256Hex(
      'mock_ip_${user.uid}',
      pepper: 'mock_pepper',
    );

    final result = QualityChecker.evaluate(
      survey: survey,
      answers: answers,
      durationMs: durationMs,
      respondentId: user.uid,
      deviceHash: deviceHash,
      ipHash: ipHash,
      existingResponses: _store.responses,
    );

    final response = SurveyResponse(
      id: 'resp_${DateTime.now().millisecondsSinceEpoch}',
      displayCode: _store.nextDisplayCode(),
      surveyId: surveyId,
      respondentId: user.uid,
      answers: answers,
      durationMs: durationMs,
      deviceHash: deviceHash,
      ipHash: ipHash,
      status: result.status,
      flags: result.flags,
      createdAt: DateTime.now(),
    );
    _store.responses.insert(0, response);

    // Clear draft answers after submit (Section 8.3).
    _store.answerDrafts.remove(surveyId);

    // Update wallet & ledger server-side.
    final reward = survey.exchangeReward;
    final wallet = _store.wallets[user.uid] ??
        Wallet(uid: user.uid, credits: 0, creditsPending: 0, walletPkr: 0);

    if (result.status == ResponseStatus.accepted) {
      _store.wallets[user.uid] = wallet.copyWith(
        credits: wallet.credits + reward,
      );
      _store.ledger.insert(
        0,
        LedgerEntry(
          id: 'led_earn_${DateTime.now().millisecondsSinceEpoch}',
          uid: user.uid,
          type: LedgerEntryType.earn,
          amount: reward,
          refId: response.id,
          note: 'Accepted response (${survey.title})',
          createdAt: DateTime.now(),
        ),
      );
      _store.users[user.uid] = user.copyWith(
        answeredCount: user.answeredCount + 1,
        acceptedCount: user.acceptedCount + 1,
        honestStreak: user.honestStreak + 1,
        reputation: clampReputation(user.reputation + acceptedReputationDelta),
      );
    } else {
      _store.wallets[user.uid] = wallet.copyWith(
        creditsPending: wallet.creditsPending + reward,
      );
      _store.ledger.insert(
        0,
        LedgerEntry(
          id: 'led_pend_${DateTime.now().millisecondsSinceEpoch}',
          uid: user.uid,
          type: LedgerEntryType.pending,
          amount: reward,
          refId: response.id,
          note: 'Pending review (${survey.title})',
          createdAt: DateTime.now(),
        ),
      );
      _store.users[user.uid] = user.copyWith(
        answeredCount: user.answeredCount + 1,
      );
    }

    // Notify researcher with direct link to statistical report / review screen.
    _store.addNotification(
      uid: survey.ownerId,
      title: result.status == ResponseStatus.accepted
          ? 'New response received (${survey.title})'
          : 'Response flagged for review (${survey.title})',
      body: result.status == ResponseStatus.accepted
          ? 'Respondent ${response.displayCode} completed your survey. View updated charts & CSV report.'
          : 'Respondent ${response.displayCode} was flagged and is waiting for your review.',
      route: result.status == ResponseStatus.accepted
          ? '/surveys/${survey.id}/results'
          : '/surveys/${survey.id}/responses?filter=flagged',
    );

    await _store.persist();
    _store.notifyUser();
    return response;
  }

  @override
  Future<SurveyResponse> reviewResponse({
    required String responseId,
    required bool approve,
    String note = '',
  }) async {
    _store.ensureInitialized();
    final reviewer = _store.currentUser;
    if (reviewer == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    final index = _store.responses.indexWhere((r) => r.id == responseId);
    if (index < 0) {
      throw const RepositoryException('Response not found.', code: 'not-found');
    }
    final existing = _store.responses[index];
    final survey = _store.surveys[existing.surveyId];
    if (survey != null && survey.ownerId != reviewer.uid) {
      throw const RepositoryException(
        'Only the survey owner can review responses.',
        code: 'forbidden',
      );
    }

    final wasAppealed = existing.status == ResponseStatus.appealed;
    final updated = existing.copyWith(
      status: approve ? ResponseStatus.accepted : ResponseStatus.rejected,
      decision: ReviewDecision(
        by: reviewer.uid,
        at: DateTime.now(),
        approved: approve,
        note: note,
      ),
    );
    _store.responses[index] = updated;

    // Update respondent credits & reputation atomically.
    final respondent = _store.users[existing.respondentId];
    final reward = survey?.exchangeReward ?? 8;
    final wallet = _store.wallets[existing.respondentId];

    if (approve) {
      if (wallet != null) {
        final newPending = (wallet.creditsPending - reward).clamp(0, 100000);
        _store.wallets[existing.respondentId] = wallet.copyWith(
          credits: wallet.credits + reward,
          creditsPending: newPending,
        );
        _store.ledger.insert(
          0,
          LedgerEntry(
            id: 'led_app_${DateTime.now().millisecondsSinceEpoch}',
            uid: existing.respondentId,
            type: LedgerEntryType.earn,
            amount: reward,
            refId: existing.id,
            note: 'Approved after review',
            createdAt: DateTime.now(),
          ),
        );
      }
      if (respondent != null) {
        final delta = wasAppealed
            ? (-rejectedReputationDelta + acceptedReputationDelta)
            : acceptedReputationDelta;
        _store.users[respondent.uid] = respondent.copyWith(
          acceptedCount: respondent.acceptedCount + 1,
          reputation: clampReputation(respondent.reputation + delta),
        );
      }
    } else {
      if (wallet != null) {
        final newPending = (wallet.creditsPending - reward).clamp(0, 100000);
        _store.wallets[existing.respondentId] = wallet.copyWith(
          creditsPending: newPending,
        );
      }
      if (respondent != null) {
        _store.users[respondent.uid] = respondent.copyWith(
          rejectedCount: respondent.rejectedCount + 1,
          reputation: clampReputation(
            respondent.reputation + rejectedReputationDelta,
          ),
        );
      }
    }

    await _store.persist();
    _store.notifyUser();
    return updated;
  }

  @override
  Future<SurveyResponse> appealResponse({
    required String responseId,
    required String reason,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null) {
      throw const RepositoryException('Please sign in first.', code: 'unauthenticated');
    }
    if (!InputValidators.isValidAppealReason(reason)) {
      throw const RepositoryException(
        'Please write an appeal reason (5 to 280 characters).',
        code: 'invalid-appeal',
      );
    }
    final index = _store.responses.indexWhere((r) => r.id == responseId);
    if (index < 0) {
      throw const RepositoryException('Response not found.', code: 'not-found');
    }
    final existing = _store.responses[index];
    if (existing.respondentId != user.uid) {
      throw const RepositoryException('You can only appeal your own response.', code: 'forbidden');
    }
    final updated = existing.copyWith(
      status: ResponseStatus.appealed,
      appeal: ResponseAppeal(reason: reason.trim(), at: DateTime.now()),
    );
    _store.responses[index] = updated;
    await _store.persist();
    return updated;
  }

  @override
  Future<Map<String, Object>> loadDraftAnswers(String surveyId) async {
    _store.ensureInitialized();
    return Map<String, Object>.from(_store.answerDrafts[surveyId] ?? const {});
  }

  @override
  Future<void> saveDraftAnswers(String surveyId, Map<String, Object> answers) async {
    _store.ensureInitialized();
    _store.answerDrafts[surveyId] = Map<String, Object>.from(answers);
    await _store.persist();
  }

  @override
  Future<void> clearDraftAnswers(String surveyId) async {
    _store.ensureInitialized();
    _store.answerDrafts.remove(surveyId);
    await _store.persist();
  }
}

class MockWalletRepository implements WalletRepository {
  MockWalletRepository(this._store);

  final MockStore _store;

  @override
  Future<Wallet> getWallet(String uid) async {
    _store.ensureInitialized();
    return _store.wallets[uid] ??
        Wallet(uid: uid, credits: 0, creditsPending: 0, walletPkr: 0);
  }

  @override
  Future<List<LedgerEntry>> getLedger(String uid) async {
    _store.ensureInitialized();
    final list = _store.ledger.where((e) => e.uid == uid).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<LedgerEntry> requestDemoPayout({
    required String uid,
    required int amountPkr,
    required String method,
  }) async {
    _store.ensureInitialized();
    final user = _store.currentUser;
    if (user == null || user.isDemo) {
      throw const RepositoryException('Sign up to request a payout.', code: 'demo-restricted');
    }
    if (amountPkr < minWithdrawPkr) {
      throw const RepositoryException(
        'Minimum withdrawal is PKR 500 (demo).',
        code: 'below-minimum',
      );
    }
    final entry = LedgerEntry(
      id: 'led_pay_${DateTime.now().millisecondsSinceEpoch}',
      uid: uid,
      type: LedgerEntryType.payout,
      amount: -amountPkr,
      refId: method,
      note: 'Demo payout requested ($method)',
      createdAt: DateTime.now(),
      isPkr: true,
    );
    _store.ledger.insert(0, entry);
    await _store.persist();
    return entry;
  }
}

class MockTemplateRepository implements TemplateRepository {
  List<SurveyTemplate>? _cache;

  Future<List<SurveyTemplate>> _loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/seed/templates.json');
    final decoded = jsonDecode(raw) as List;
    _cache = decoded
        .map((e) => SurveyTemplate.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return _cache!;
  }

  @override
  Future<List<SurveyTemplate>> listTemplates() async {
    final all = await _loadAll();
    return all.where((t) => !t.isDemographicsBlock).toList();
  }

  @override
  Future<SurveyTemplate> getDemographicsBlock() async {
    final all = await _loadAll();
    return all.firstWhere((t) => t.isDemographicsBlock);
  }
}

class MockShareRepository implements ShareRepository {
  MockShareRepository(this._store);

  final MockStore _store;

  @override
  Future<ShareLinkModel> getOrCreateShareLink(String surveyId) async {
    _store.ensureInitialized();
    final existing = _store.shareLinks[surveyId];
    if (existing != null && !existing.revoked) return existing;
    final created = ShareLinkModel(
      shareId: 'sh_${DateTime.now().millisecondsSinceEpoch}',
      surveyId: surveyId,
      token: SecurityCrypto.generateShareToken(),
      access: _store.surveys[surveyId]?.access ?? SurveyAccess.community,
    );
    _store.shareLinks[surveyId] = created;
    await _store.persist();
    return created;
  }

  @override
  Future<ShareLinkModel> updateShareSettings({
    required String surveyId,
    required SurveyAccess access,
    String? rawPasscode,
    DateTime? expiresAt,
    bool clearExpiry = false,
  }) async {
    _store.ensureInitialized();
    final link = await getOrCreateShareLink(surveyId);
    String? hash = link.passcodeHash;
    String? salt = link.passcodeSalt;

    if (access == SurveyAccess.invite && rawPasscode != null && rawPasscode.isNotEmpty) {
      if (!InputValidators.isValidPasscode(rawPasscode)) {
        throw const RepositoryException(
          'Passcode must be 6 to 12 characters.',
          code: 'invalid-passcode',
        );
      }
      salt = SecurityCrypto.generateShareToken();
      hash = SecurityCrypto.hashPasscode(rawPasscode, salt: salt);
    }

    final updated = link.copyWith(
      access: access,
      passcodeHash: hash,
      passcodeSalt: salt,
      expiresAt: expiresAt,
      clearExpiry: clearExpiry,
    );
    _store.shareLinks[surveyId] = updated;
    final survey = _store.surveys[surveyId];
    if (survey != null) {
      _store.surveys[surveyId] = survey.copyWith(access: access);
    }
    await _store.persist();
    return updated;
  }

  @override
  Future<ShareLinkModel> regenerateLink(String surveyId) async {
    _store.ensureInitialized();
    final old = await getOrCreateShareLink(surveyId);
    final fresh = old.copyWith(
      token: SecurityCrypto.generateShareToken(),
      revoked: false,
      failedAttempts: 0,
      clearLock: true,
    );
    _store.shareLinks[surveyId] = fresh;
    await _store.persist();
    return fresh;
  }

  @override
  Future<SurveyModel> resolveShareToken({
    required String token,
    String? rawPasscode,
  }) async {
    _store.ensureInitialized();
    if (!InputValidators.isValidShareToken(token)) {
      throw const RepositoryException('This survey link is invalid.', code: 'invalid-token');
    }
    final link = _store.shareLinks.values.cast<ShareLinkModel?>().firstWhere(
      (l) => l != null && l.token == token && !l.revoked,
      orElse: () => null,
    );
    if (link == null) {
      throw const RepositoryException('This survey link has expired or been revoked.', code: 'not-found');
    }
    if (link.expiresAt != null && DateTime.now().isAfter(link.expiresAt!)) {
      throw const RepositoryException('This survey link has expired.', code: 'expired');
    }
    if (link.access == SurveyAccess.invite) {
      if (link.lockedUntil != null && DateTime.now().isBefore(link.lockedUntil!)) {
        throw const RepositoryException(
          'Too many wrong passcodes. Try again in 15 minutes.',
          code: 'passcode-locked',
        );
      }
      if (rawPasscode == null ||
          link.passcodeHash == null ||
          link.passcodeSalt == null ||
          !SecurityCrypto.verifyPasscode(
            passcode: rawPasscode,
            salt: link.passcodeSalt!,
            expectedHash: link.passcodeHash!,
          )) {
        final attempts = link.failedAttempts + 1;
        final locked = attempts >= AppLimits.passcodeMaxAttempts
            ? DateTime.now().add(const Duration(minutes: AppLimits.passcodeLockMinutes))
            : null;
        _store.shareLinks[link.surveyId] = link.copyWith(
          failedAttempts: attempts,
          lockedUntil: locked,
        );
        await _store.persist();
        throw const RepositoryException(
          'Incorrect passcode for this invite-only survey.',
          code: 'wrong-passcode',
        );
      }
    }

    final survey = _store.surveys[link.surveyId];
    if (survey == null) {
      throw const RepositoryException('Survey not found.', code: 'not-found');
    }
    return survey;
  }
}

/// Deterministic rule-based AI draft generator for mock mode (Section 7.8).
class MockAiRepository implements AiRepository {
  @override
  Future<List<QuestionModel>> generateSurveyDraft({
    required String studyDescription,
    required AudienceGroup audience,
    required String ageRange,
    required int questionCount,
    String? rePromptInstruction,
  }) async {
    final safeCount = questionCount.clamp(
      AppLimits.minAiQuestions,
      AppLimits.maxAiQuestions,
    );
    final topic = _extractTopic(studyDescription);
    final shorter =
        rePromptInstruction != null &&
        rePromptInstruction.toLowerCase().contains('short');
    final targetCount = shorter ? (safeCount - 2).clamp(5, 20) : safeCount;

    final pool = <QuestionModel>[
      QuestionModel(
        id: 'ai_q1',
        type: QuestionType.singleChoice,
        text: 'How often do you engage with $topic?',
        options: const ['Daily', 'Weekly', 'Monthly', 'Rarely'],
        order: 0,
      ),
      QuestionModel(
        id: 'ai_q2',
        type: QuestionType.likert,
        text: 'Overall, I am satisfied with my current experience of $topic.',
        order: 1,
      ),
      QuestionModel(
        id: 'ai_q3',
        type: QuestionType.likert,
        text: '$topic is easy and reliable to access when I need it.',
        order: 2,
      ),
      QuestionModel(
        id: 'ai_q4',
        type: QuestionType.dropdown,
        text: 'Which factor matters most to you regarding $topic?',
        options: const ['Quality', 'Cost', 'Convenience', 'Support', 'Speed'],
        order: 3,
      ),
      QuestionModel(
        id: 'ai_q5',
        type: QuestionType.multiChoice,
        text: 'Which challenges have you faced with $topic?',
        options: const ['High cost', 'Inconsistent quality', 'Limited access', 'Time', 'None'],
        order: 4,
      ),
      QuestionModel(
        id: 'ai_q6',
        type: QuestionType.rating,
        text: 'How would you rate $topic compared to alternatives?',
        order: 5,
      ),
      QuestionModel(
        id: 'ai_q7',
        type: QuestionType.yesNo,
        text: 'Would you recommend $topic to other ${audience.label.toLowerCase()}?',
        options: const ['Yes', 'No'],
        order: 6,
      ),
      QuestionModel(
        id: 'ai_q8',
        type: QuestionType.likert,
        text: 'Information and instructions about $topic are clear.',
        order: 7,
      ),
      QuestionModel(
        id: 'ai_q9',
        type: QuestionType.openText,
        text: 'What one improvement would make $topic better for you?',
        order: 8,
      ),
    ];

    final result = <QuestionModel>[];
    for (var i = 0; i < targetCount - 1; i++) {
      final base = pool[i % pool.length];
      result.add(
        base.copyWith(
          id: 'ai_q_${i + 1}',
          order: i,
        ),
      );
    }

    // Always include at least one attention-check question (Section 6.2 & 7.8).
    result.insert(
      (result.length / 2).floor(),
      QuestionModel(
        id: 'ai_att_${DateTime.now().millisecondsSinceEpoch}',
        type: QuestionType.singleChoice,
        text: 'To show you are reading carefully, select "Agree".',
        options: const ['Agree', 'Disagree'],
        isAttentionCheck: true,
        correctAnswer: 'Agree',
        order: result.length,
      ),
    );

    return [
      for (var i = 0; i < result.length; i++) result[i].copyWith(order: i),
    ];
  }

  @override
  Future<({double score, String reason})> reviewOpenText({
    required String questionText,
    required String answerText,
  }) async {
    final trimmed = answerText.trim();
    if (trimmed.length < 6) {
      return (score: 0.2, reason: 'Answer is too short to evaluate relevance.');
    }
    return (score: 0.85, reason: 'Answer appears relevant to the question.');
  }

  String _extractTopic(String description) {
    final cleaned = description.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return 'this service';
    final words = cleaned.split(' ').take(4).join(' ');
    return words.replaceAll(RegExp(r'[^A-Za-z0-9\s-]'), '').trim();
  }
}

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository(this._store);

  final MockStore _store;

  @override
  Future<List<AppNotification>> listNotifications(String uid) async {
    _store.ensureInitialized();
    return _store.notifications.where((n) => n.uid == uid).toList();
  }

  @override
  Future<void> markAllRead(String uid) async {
    _store.ensureInitialized();
    for (var i = 0; i < _store.notifications.length; i++) {
      if (_store.notifications[i].uid == uid && !_store.notifications[i].read) {
        _store.notifications[i] = _store.notifications[i].copyWith(read: true);
      }
    }
    await _store.persist();
  }
}
