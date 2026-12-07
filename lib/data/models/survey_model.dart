import 'package:raay/core/constants/economy.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/data/models/question_model.dart';

enum CollectionMode { exchange, paid }

enum SurveyStatus { draft, live, paused, closed }

enum CloseRule { target, date }

enum SurveyAccess { community, link, invite }

class SurveyAudience {
  const SurveyAudience({
    required this.group,
    this.ageMin = 18,
    this.ageMax = 35,
    this.customLabel,
  });

  final AudienceGroup group;
  final int ageMin;
  final int ageMax;
  final String? customLabel;

  String get displayLabel =>
      customLabel != null && customLabel!.isNotEmpty
          ? '$customLabel, $ageMin-$ageMax'
          : '${group.label}, $ageMin-$ageMax';

  Map<String, dynamic> toJson() => {
    'group': group.name,
    'ageMin': ageMin,
    'ageMax': ageMax,
    'customLabel': customLabel,
  };

  factory SurveyAudience.fromJson(Map<String, dynamic> json) => SurveyAudience(
    group: AudienceGroup.fromKey(json['group'] as String? ?? 'universityStudents'),
    ageMin: (json['ageMin'] as num?)?.toInt() ?? 18,
    ageMax: (json['ageMax'] as num?)?.toInt() ?? 35,
    customLabel: json['customLabel'] as String?,
  );
}

/// Core survey document model (Section 7.1).
class SurveyModel {
  const SurveyModel({
    required this.id,
    required this.ownerId,
    required this.ownerShortName,
    required this.ownerReputation,
    required this.ownerStudiesCount,
    required this.title,
    required this.description,
    required this.audience,
    required this.targetResponses,
    required this.estimatedMinutes,
    required this.mode,
    required this.status,
    required this.closeRule,
    required this.anonymous,
    required this.access,
    required this.questions,
    required this.createdAt,
    this.quote,
    this.closesAt,
    this.publishedAt,
    this.paidRewardPkr = 0,
  });

  final String id;
  final String ownerId;
  final String ownerShortName;
  final double ownerReputation;
  final int ownerStudiesCount;
  final String title;
  final String description;
  final SurveyAudience audience;
  final int targetResponses;
  final int estimatedMinutes;
  final CollectionMode mode;
  final PriceQuote? quote;
  final SurveyStatus status;
  final CloseRule closeRule;
  final DateTime? closesAt;
  final bool anonymous;
  final SurveyAccess access;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  final DateTime? publishedAt;
  final int paidRewardPkr;

  int get exchangeReward => rewardCredits(estimatedMinutes).round();

  SurveyModel copyWith({
    String? title,
    String? description,
    SurveyAudience? audience,
    int? targetResponses,
    int? estimatedMinutes,
    CollectionMode? mode,
    PriceQuote? quote,
    SurveyStatus? status,
    CloseRule? closeRule,
    DateTime? closesAt,
    bool? anonymous,
    SurveyAccess? access,
    List<QuestionModel>? questions,
    DateTime? publishedAt,
    int? paidRewardPkr,
  }) {
    return SurveyModel(
      id: id,
      ownerId: ownerId,
      ownerShortName: ownerShortName,
      ownerReputation: ownerReputation,
      ownerStudiesCount: ownerStudiesCount,
      title: title ?? this.title,
      description: description ?? this.description,
      audience: audience ?? this.audience,
      targetResponses: targetResponses ?? this.targetResponses,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      mode: mode ?? this.mode,
      quote: quote ?? this.quote,
      status: status ?? this.status,
      closeRule: closeRule ?? this.closeRule,
      closesAt: closesAt ?? this.closesAt,
      anonymous: anonymous ?? this.anonymous,
      access: access ?? this.access,
      questions: questions ?? this.questions,
      createdAt: createdAt,
      publishedAt: publishedAt ?? this.publishedAt,
      paidRewardPkr: paidRewardPkr ?? this.paidRewardPkr,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerId': ownerId,
    'ownerShortName': ownerShortName,
    'ownerReputation': ownerReputation,
    'ownerStudiesCount': ownerStudiesCount,
    'title': title,
    'description': description,
    'audience': audience.toJson(),
    'targetResponses': targetResponses,
    'estimatedMinutes': estimatedMinutes,
    'mode': mode.name,
    'quote': quote?.toJson(),
    'status': status.name,
    'closeRule': closeRule.name,
    'closesAt': closesAt?.toIso8601String(),
    'anonymous': anonymous,
    'access': access.name,
    'questions': questions.map((q) => q.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'publishedAt': publishedAt?.toIso8601String(),
    'paidRewardPkr': paidRewardPkr,
  };

  factory SurveyModel.fromJson(Map<String, dynamic> json) => SurveyModel(
    id: json['id'] as String,
    ownerId: json['ownerId'] as String,
    ownerShortName: json['ownerShortName'] as String? ?? 'Researcher',
    ownerReputation: (json['ownerReputation'] as num?)?.toDouble() ?? 4.5,
    ownerStudiesCount: (json['ownerStudiesCount'] as num?)?.toInt() ?? 1,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    audience: SurveyAudience.fromJson(
      Map<String, dynamic>.from(json['audience'] as Map),
    ),
    targetResponses: (json['targetResponses'] as num).toInt(),
    estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
    mode: CollectionMode.values.firstWhere(
      (e) => e.name == json['mode'],
      orElse: () => CollectionMode.exchange,
    ),
    quote: json['quote'] != null
        ? PriceQuote.fromJson(Map<String, dynamic>.from(json['quote'] as Map))
        : null,
    status: SurveyStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => SurveyStatus.draft,
    ),
    closeRule: CloseRule.values.firstWhere(
      (e) => e.name == json['closeRule'],
      orElse: () => CloseRule.target,
    ),
    closesAt: json['closesAt'] != null
        ? DateTime.parse(json['closesAt'] as String)
        : null,
    anonymous: json['anonymous'] as bool? ?? true,
    access: SurveyAccess.values.firstWhere(
      (e) => e.name == json['access'],
      orElse: () => SurveyAccess.community,
    ),
    questions: (json['questions'] as List)
        .map((q) => QuestionModel.fromJson(Map<String, dynamic>.from(q as Map)))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    publishedAt: json['publishedAt'] != null
        ? DateTime.parse(json['publishedAt'] as String)
        : null,
    paidRewardPkr: (json['paidRewardPkr'] as num?)?.toInt() ?? 0,
  );
}

/// Ready-made survey template loaded from `assets/seed/templates.json`.
class SurveyTemplate {
  const SurveyTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.minutes,
    required this.questions,
    this.isDemographicsBlock = false,
  });

  final String id;
  final String name;
  final String category;
  final int minutes;
  final List<QuestionModel> questions;
  final bool isDemographicsBlock;

  factory SurveyTemplate.fromJson(Map<String, dynamic> json) => SurveyTemplate(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    minutes: (json['minutes'] as num).toInt(),
    isDemographicsBlock: json['isDemographicsBlock'] as bool? ?? false,
    questions: (json['questions'] as List)
        .map((q) => QuestionModel.fromJson(Map<String, dynamic>.from(q as Map)))
        .toList(),
  );
}
