import 'package:raay/core/constants/pricing.dart';
import 'package:raay/data/models/models.dart';

/// User-safe domain exception thrown by repositories.
class RepositoryException implements Exception {
  const RepositoryException(this.message, {this.code = 'error'});

  final String message;
  final String code;

  @override
  String toString() => message;
}

/// Auth session & user profile repository.
abstract class AuthRepository {
  AppUser? get currentUser;
  Stream<AppUser?> watchUser();

  Future<void> sendOtp(String phoneE164);
  Future<({AppUser user, bool isNewAccount})> verifyOtp({
    required String phoneE164,
    required String code,
  });
  Future<AppUser> enterDemoMode();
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
  });
  Future<AppUser> toggleBookmark(String surveyId);
  Future<void> switchAccountForTesting(String uid);
  Future<void> logout();
  Future<void> deleteMyAccount();
}

/// Survey CRUD, publishing, pause/resume, duplicate, closing, and discovery repository.
abstract class SurveyRepository {
  Future<List<SurveyModel>> listMySurveys(String ownerId);
  Future<List<SurveyModel>> listCommunitySurveys({required String currentUid});
  Future<SurveyModel?> getSurvey(String surveyId);
  Future<SurveyModel> saveDraft(SurveyModel draft);
  Future<void> deleteDraft(String surveyId);
  Future<SurveyModel> publishSurvey({
    required SurveyModel draft,
    required CollectionMode mode,
    required CloseRule closeRule,
    required DateTime? closesAt,
    required bool anonymous,
    required int deadlineDays,
    QualityLevel qualityLevel = QualityLevel.standard,
  });
  Future<SurveyModel> duplicateSurvey(String surveyId);
  Future<SurveyModel> togglePauseSurvey(String surveyId);
  Future<SurveyModel> closeSurvey(String surveyId);
  Future<void> runAutoCloseCheck();
}

/// In-app notifications repository.
abstract class NotificationRepository {
  Future<List<AppNotification>> listNotifications(String uid);
  Future<void> markAllRead(String uid);
}

/// Response submission, review, appeal, and local answer draft repository.
abstract class ResponseRepository {
  Future<List<SurveyResponse>> listResponsesForSurvey(String surveyId);
  Future<List<SurveyResponse>> listMyResponses(String respondentId);
  Future<SurveyResponse?> getResponse(String responseId);
  Future<SurveyResponse> submitResponse({
    required String surveyId,
    required List<AnswerItem> answers,
    required int durationMs,
    String? deviceFingerprintOverride,
  });
  Future<SurveyResponse> reviewResponse({
    required String responseId,
    required bool approve,
    String note = '',
  });
  Future<SurveyResponse> appealResponse({
    required String responseId,
    required String reason,
  });
  Future<Map<String, Object>> loadDraftAnswers(String surveyId);
  Future<void> saveDraftAnswers(String surveyId, Map<String, Object> answers);
  Future<void> clearDraftAnswers(String surveyId);
}

/// Server-authoritative wallet and ledger repository.
abstract class WalletRepository {
  Future<Wallet> getWallet(String uid);
  Future<List<LedgerEntry>> getLedger(String uid);
  Future<LedgerEntry> requestDemoPayout({
    required String uid,
    required int amountPkr,
    required String method,
  });
}

/// Ready-made survey templates repository.
abstract class TemplateRepository {
  Future<List<SurveyTemplate>> listTemplates();
  Future<SurveyTemplate> getDemographicsBlock();
}

/// Share link, passcode, QR token, and deep-link resolver repository.
abstract class ShareRepository {
  Future<ShareLinkModel> getOrCreateShareLink(String surveyId);
  Future<ShareLinkModel> updateShareSettings({
    required String surveyId,
    required SurveyAccess access,
    String? rawPasscode,
    DateTime? expiresAt,
    bool clearExpiry = false,
  });
  Future<ShareLinkModel> regenerateLink(String surveyId);
  Future<SurveyModel> resolveShareToken({
    required String token,
    String? rawPasscode,
  });
}

/// AI survey draft generator & open-text relevance repository.
abstract class AiRepository {
  Future<List<QuestionModel>> generateSurveyDraft({
    required String studyDescription,
    required AudienceGroup audience,
    required String ageRange,
    required int questionCount,
    String? rePromptInstruction,
  });

  Future<({double score, String reason})> reviewOpenText({
    required String questionText,
    required String answerText,
  });
}
