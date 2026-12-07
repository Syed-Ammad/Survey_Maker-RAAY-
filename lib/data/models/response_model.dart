import 'package:raay/data/models/survey_model.dart';

enum ResponseStatus { pending, accepted, flagged, rejected, appealed }

/// Quality flag codes defined in Section 7.4.
enum FlagCode {
  tooFast('TOO_FAST'),
  attentionFail('ATTENTION_FAIL'),
  straightLining('STRAIGHT_LINING'),
  duplicateDevice('DUPLICATE_DEVICE'),
  duplicateText('DUPLICATE_TEXT'),
  inconsistent('INCONSISTENT'),
  offTopic('OFF_TOPIC'),
  networkSignal('NETWORK_SIGNAL');

  const FlagCode(this.wireCode);
  final String wireCode;

  static FlagCode fromWireCode(String code) => FlagCode.values.firstWhere(
    (e) => e.wireCode == code || e.name == code,
    orElse: () => FlagCode.tooFast,
  );
}

class ResponseFlag {
  const ResponseFlag({required this.code, required this.detail});

  final FlagCode code;
  final String detail;

  Map<String, dynamic> toJson() => {
    'code': code.wireCode,
    'detail': detail,
  };

  factory ResponseFlag.fromJson(Map<String, dynamic> json) => ResponseFlag(
    code: FlagCode.fromWireCode(json['code'] as String),
    detail: json['detail'] as String,
  );
}

class AnswerItem {
  const AnswerItem({
    required this.questionId,
    required this.value,
    required this.answeredAtMs,
  });

  final String questionId;
  /// String (single/dropdown/likert/rating/open) or `List<String>` (multi_choice).
  final Object value;
  final int answeredAtMs;

  String get displayValue =>
      value is List ? (value as List).join('; ') : value.toString();

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'value': value,
    'answeredAtMs': answeredAtMs,
  };

  factory AnswerItem.fromJson(Map<String, dynamic> json) {
    final rawVal = json['value'];
    final Object parsedVal = rawVal is List
        ? rawVal.map((e) => e.toString()).toList()
        : rawVal.toString();
    return AnswerItem(
      questionId: json['questionId'] as String,
      value: parsedVal,
      answeredAtMs: (json['answeredAtMs'] as num).toInt(),
    );
  }
}

class ReviewDecision {
  const ReviewDecision({
    required this.by,
    required this.at,
    required this.approved,
    this.note = '',
  });

  final String by;
  final DateTime at;
  final bool approved;
  final String note;

  Map<String, dynamic> toJson() => {
    'by': by,
    'at': at.toIso8601String(),
    'approved': approved,
    'note': note,
  };

  factory ReviewDecision.fromJson(Map<String, dynamic> json) => ReviewDecision(
    by: json['by'] as String,
    at: DateTime.parse(json['at'] as String),
    approved: json['approved'] as bool,
    note: json['note'] as String? ?? '',
  );
}

class ResponseAppeal {
  const ResponseAppeal({required this.reason, required this.at});

  final String reason;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'reason': reason,
    'at': at.toIso8601String(),
  };

  factory ResponseAppeal.fromJson(Map<String, dynamic> json) => ResponseAppeal(
    reason: json['reason'] as String,
    at: DateTime.parse(json['at'] as String),
  );
}

/// Survey response document (Section 7.1). Never exposes respondent PII to researchers.
class SurveyResponse {
  const SurveyResponse({
    required this.id,
    required this.displayCode,
    required this.surveyId,
    required this.respondentId,
    required this.answers,
    required this.durationMs,
    required this.deviceHash,
    required this.ipHash,
    required this.status,
    required this.flags,
    required this.createdAt,
    this.decision,
    this.appeal,
  });

  final String id;
  final String displayCode;
  final String surveyId;
  final String respondentId;
  final List<AnswerItem> answers;
  final int durationMs;
  final String deviceHash;
  final String ipHash;
  final ResponseStatus status;
  final List<ResponseFlag> flags;
  final ReviewDecision? decision;
  final ResponseAppeal? appeal;
  final DateTime createdAt;

  SurveyResponse copyWith({
    ResponseStatus? status,
    List<ResponseFlag>? flags,
    ReviewDecision? decision,
    ResponseAppeal? appeal,
    String? respondentId,
  }) {
    return SurveyResponse(
      id: id,
      displayCode: displayCode,
      surveyId: surveyId,
      respondentId: respondentId ?? this.respondentId,
      answers: answers,
      durationMs: durationMs,
      deviceHash: deviceHash,
      ipHash: ipHash,
      status: status ?? this.status,
      flags: flags ?? this.flags,
      decision: decision ?? this.decision,
      appeal: appeal ?? this.appeal,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayCode': displayCode,
    'surveyId': surveyId,
    'respondentId': respondentId,
    'answers': answers.map((a) => a.toJson()).toList(),
    'durationMs': durationMs,
    'deviceHash': deviceHash,
    'ipHash': ipHash,
    'status': status.name,
    'flags': flags.map((f) => f.toJson()).toList(),
    'decision': decision?.toJson(),
    'appeal': appeal?.toJson(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory SurveyResponse.fromJson(Map<String, dynamic> json) => SurveyResponse(
    id: json['id'] as String,
    displayCode: json['displayCode'] as String? ?? '#0001',
    surveyId: json['surveyId'] as String,
    respondentId: json['respondentId'] as String,
    answers: (json['answers'] as List)
        .map((a) => AnswerItem.fromJson(Map<String, dynamic>.from(a as Map)))
        .toList(),
    durationMs: (json['durationMs'] as num).toInt(),
    deviceHash: json['deviceHash'] as String,
    ipHash: json['ipHash'] as String,
    status: ResponseStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => ResponseStatus.pending,
    ),
    flags: (json['flags'] as List)
        .map((f) => ResponseFlag.fromJson(Map<String, dynamic>.from(f as Map)))
        .toList(),
    decision: json['decision'] != null
        ? ReviewDecision.fromJson(
            Map<String, dynamic>.from(json['decision'] as Map),
          )
        : null,
    appeal: json['appeal'] != null
        ? ResponseAppeal.fromJson(
            Map<String, dynamic>.from(json['appeal'] as Map),
          )
        : null,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

/// Share link configuration for Screen 21 (Section 7.1 & 7.7).
class ShareLinkModel {
  const ShareLinkModel({
    required this.shareId,
    required this.surveyId,
    required this.token,
    required this.access,
    this.passcodeHash,
    this.passcodeSalt,
    this.expiresAt,
    this.revoked = false,
    this.failedAttempts = 0,
    this.lockedUntil,
  });

  final String shareId;
  final String surveyId;
  final String token;
  final SurveyAccess access;
  final String? passcodeHash;
  final String? passcodeSalt;
  final DateTime? expiresAt;
  final bool revoked;
  final int failedAttempts;
  final DateTime? lockedUntil;

  ShareLinkModel copyWith({
    String? token,
    SurveyAccess? access,
    String? passcodeHash,
    String? passcodeSalt,
    DateTime? expiresAt,
    bool clearExpiry = false,
    bool? revoked,
    int? failedAttempts,
    DateTime? lockedUntil,
    bool clearLock = false,
  }) {
    return ShareLinkModel(
      shareId: shareId,
      surveyId: surveyId,
      token: token ?? this.token,
      access: access ?? this.access,
      passcodeHash: passcodeHash ?? this.passcodeHash,
      passcodeSalt: passcodeSalt ?? this.passcodeSalt,
      expiresAt: clearExpiry ? null : (expiresAt ?? this.expiresAt),
      revoked: revoked ?? this.revoked,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: clearLock ? null : (lockedUntil ?? this.lockedUntil),
    );
  }

  Map<String, dynamic> toJson() => {
    'shareId': shareId,
    'surveyId': surveyId,
    'token': token,
    'access': access.name,
    'passcodeHash': passcodeHash,
    'passcodeSalt': passcodeSalt,
    'expiresAt': expiresAt?.toIso8601String(),
    'revoked': revoked,
    'failedAttempts': failedAttempts,
    'lockedUntil': lockedUntil?.toIso8601String(),
  };

  factory ShareLinkModel.fromJson(Map<String, dynamic> json) => ShareLinkModel(
    shareId: json['shareId'] as String,
    surveyId: json['surveyId'] as String,
    token: json['token'] as String,
    access: SurveyAccess.values.firstWhere(
      (e) => e.name == json['access'],
      orElse: () => SurveyAccess.community,
    ),
    passcodeHash: json['passcodeHash'] as String?,
    passcodeSalt: json['passcodeSalt'] as String?,
    expiresAt: json['expiresAt'] != null
        ? DateTime.parse(json['expiresAt'] as String)
        : null,
    revoked: json['revoked'] as bool? ?? false,
    failedAttempts: (json['failedAttempts'] as num?)?.toInt() ?? 0,
    lockedUntil: json['lockedUntil'] != null
        ? DateTime.parse(json['lockedUntil'] as String)
        : null,
  );
}
