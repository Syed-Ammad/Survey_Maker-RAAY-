import 'package:raay/core/constants/economy.dart';

/// Saved demo payout method (stored masked; never moves real money).
class PayoutMethodConfig {
  const PayoutMethodConfig({
    required this.method,
    required this.maskedAccount,
  });

  /// One of `easypaisa`, `jazzcash`, `bank`.
  final String method;
  final String maskedAccount;

  Map<String, dynamic> toJson() => {
    'method': method,
    'maskedAccount': maskedAccount,
  };

  factory PayoutMethodConfig.fromJson(Map<String, dynamic> json) =>
      PayoutMethodConfig(
        method: json['method'] as String,
        maskedAccount: json['maskedAccount'] as String,
      );
}

/// Authenticated (or demo) user account model (Section 7.1).
class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.maskedPhone,
    required this.language,
    required this.phoneVerified,
    required this.isDemo,
    required this.createdAt,
    this.notificationsOn = true,
    this.reputation = initialReputation,
    this.answeredCount = 0,
    this.createdCount = 0,
    this.acceptedCount = 0,
    this.rejectedCount = 0,
    this.age = 22,
    this.audienceGroup = 'universityStudents',
    this.payoutMethod,
    this.profileCompleted = true,
    this.city = '',
    this.institution = '',
    this.tutorialSeen = true,
    this.bookmarkedSurveyIds = const [],
    this.honestStreak = 0,
  });

  final String uid;
  final String displayName;
  final String maskedPhone;
  final String language;
  final bool phoneVerified;
  final bool isDemo;
  final DateTime createdAt;
  final bool notificationsOn;
  final double reputation;
  final int answeredCount;
  final int createdCount;
  final int acceptedCount;
  final int rejectedCount;
  final int age;
  final String audienceGroup;
  final PayoutMethodConfig? payoutMethod;
  final bool profileCompleted;
  final String city;
  final String institution;
  final bool tutorialSeen;
  final List<String> bookmarkedSurveyIds;
  final int honestStreak;

  ReputationLevel get level => computeReputationLevel(
    acceptedCount: acceptedCount,
    reputation: reputation,
  );

  int get acceptedRatePercent {
    final total = acceptedCount + rejectedCount;
    if (total == 0) return 100;
    return ((acceptedCount / total) * 100).round();
  }

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'R';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AppUser copyWith({
    String? displayName,
    String? maskedPhone,
    String? language,
    bool? phoneVerified,
    bool? isDemo,
    bool? notificationsOn,
    double? reputation,
    int? answeredCount,
    int? createdCount,
    int? acceptedCount,
    int? rejectedCount,
    int? age,
    String? audienceGroup,
    PayoutMethodConfig? payoutMethod,
    bool? profileCompleted,
    String? city,
    String? institution,
    bool? tutorialSeen,
    List<String>? bookmarkedSurveyIds,
    int? honestStreak,
  }) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      maskedPhone: maskedPhone ?? this.maskedPhone,
      language: language ?? this.language,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt,
      notificationsOn: notificationsOn ?? this.notificationsOn,
      reputation: reputation ?? this.reputation,
      answeredCount: answeredCount ?? this.answeredCount,
      createdCount: createdCount ?? this.createdCount,
      acceptedCount: acceptedCount ?? this.acceptedCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      age: age ?? this.age,
      audienceGroup: audienceGroup ?? this.audienceGroup,
      payoutMethod: payoutMethod ?? this.payoutMethod,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      city: city ?? this.city,
      institution: institution ?? this.institution,
      tutorialSeen: tutorialSeen ?? this.tutorialSeen,
      bookmarkedSurveyIds: bookmarkedSurveyIds ?? this.bookmarkedSurveyIds,
      honestStreak: honestStreak ?? this.honestStreak,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'displayName': displayName,
    'maskedPhone': maskedPhone,
    'language': language,
    'phoneVerified': phoneVerified,
    'isDemo': isDemo,
    'createdAt': createdAt.toIso8601String(),
    'notificationsOn': notificationsOn,
    'reputation': reputation,
    'answeredCount': answeredCount,
    'createdCount': createdCount,
    'acceptedCount': acceptedCount,
    'rejectedCount': rejectedCount,
    'age': age,
    'audienceGroup': audienceGroup,
    'payoutMethod': payoutMethod?.toJson(),
    'profileCompleted': profileCompleted,
    'city': city,
    'institution': institution,
    'tutorialSeen': tutorialSeen,
    'bookmarkedSurveyIds': bookmarkedSurveyIds,
    'honestStreak': honestStreak,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    uid: json['uid'] as String,
    displayName: json['displayName'] as String,
    maskedPhone: json['maskedPhone'] as String,
    language: json['language'] as String? ?? 'en',
    phoneVerified: json['phoneVerified'] as bool? ?? false,
    isDemo: json['isDemo'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
    notificationsOn: json['notificationsOn'] as bool? ?? true,
    reputation: (json['reputation'] as num?)?.toDouble() ?? initialReputation,
    answeredCount: (json['answeredCount'] as num?)?.toInt() ?? 0,
    createdCount: (json['createdCount'] as num?)?.toInt() ?? 0,
    acceptedCount: (json['acceptedCount'] as num?)?.toInt() ?? 0,
    rejectedCount: (json['rejectedCount'] as num?)?.toInt() ?? 0,
    age: (json['age'] as num?)?.toInt() ?? 22,
    audienceGroup: json['audienceGroup'] as String? ?? 'universityStudents',
    payoutMethod: json['payoutMethod'] != null
        ? PayoutMethodConfig.fromJson(
            Map<String, dynamic>.from(json['payoutMethod'] as Map),
          )
        : null,
    profileCompleted: json['profileCompleted'] as bool? ?? true,
    city: json['city'] as String? ?? '',
    institution: json['institution'] as String? ?? '',
    tutorialSeen: json['tutorialSeen'] as bool? ?? true,
    bookmarkedSurveyIds:
        (json['bookmarkedSurveyIds'] as List?)?.cast<String>() ?? const [],
    honestStreak: (json['honestStreak'] as num?)?.toInt() ?? 0,
  );
}

/// Public researcher/respondent summary visible to signed-in users (no PII).
class PublicProfile {
  const PublicProfile({
    required this.uid,
    required this.shortName,
    required this.reputation,
    required this.studiesCount,
    required this.acceptedRate,
  });

  final String uid;
  final String shortName;
  final double reputation;
  final int studiesCount;
  final int acceptedRate;

  String get initials {
    final parts = shortName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'R';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'shortName': shortName,
    'reputation': reputation,
    'studiesCount': studiesCount,
    'acceptedRate': acceptedRate,
  };

  factory PublicProfile.fromJson(Map<String, dynamic> json) => PublicProfile(
    uid: json['uid'] as String,
    shortName: json['shortName'] as String,
    reputation: (json['reputation'] as num).toDouble(),
    studiesCount: (json['studiesCount'] as num).toInt(),
    acceptedRate: (json['acceptedRate'] as num).toInt(),
  );
}
