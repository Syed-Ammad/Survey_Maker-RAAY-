/// Target audience groups with deterministic pricing multipliers (Section 7.3).
enum AudienceGroup {
  universityStudents('University students', 1.0),
  generalPublic('General public', 1.2),
  workingProfessionals('Working professionals', 1.6),
  custom('Custom', 2.0);

  const AudienceGroup(this.label, this.multiplier);
  final String label;
  final double multiplier;

  static AudienceGroup fromKey(String key) {
    return AudienceGroup.values.firstWhere(
      (e) => e.name == key || e.label.toLowerCase() == key.toLowerCase(),
      orElse: () => AudienceGroup.universityStudents,
    );
  }
}

/// Quality tier with pricing multiplier (Section 7.3).
enum QualityLevel {
  standard('Standard', 1.0),
  strict('Strict', 1.2);

  const QualityLevel(this.label, this.multiplier);
  final String label;
  final double multiplier;
}

/// Deterministic simulated Paid quote with breakdown (Section 7.3).
class PriceQuote {
  const PriceQuote({
    required this.perResponsePkr,
    required this.targetResponses,
    required this.estimatedMinutes,
    required this.audienceMultiplier,
    required this.urgencyMultiplier,
    required this.qualityMultiplier,
    required this.subtotalPkr,
    required this.platformFeePkr,
    required this.totalPkr,
  });

  final double perResponsePkr;
  final int targetResponses;
  final int estimatedMinutes;
  final double audienceMultiplier;
  final double urgencyMultiplier;
  final double qualityMultiplier;
  final double subtotalPkr;
  final double platformFeePkr;
  final int totalPkr;

  Map<String, dynamic> toJson() => {
    'perResponsePkr': perResponsePkr,
    'targetResponses': targetResponses,
    'estimatedMinutes': estimatedMinutes,
    'audienceMultiplier': audienceMultiplier,
    'urgencyMultiplier': urgencyMultiplier,
    'qualityMultiplier': qualityMultiplier,
    'subtotalPkr': subtotalPkr,
    'platformFeePkr': platformFeePkr,
    'totalPkr': totalPkr,
  };

  factory PriceQuote.fromJson(Map<String, dynamic> json) => PriceQuote(
    perResponsePkr: (json['perResponsePkr'] as num).toDouble(),
    targetResponses: (json['targetResponses'] as num).toInt(),
    estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
    audienceMultiplier: (json['audienceMultiplier'] as num).toDouble(),
    urgencyMultiplier: (json['urgencyMultiplier'] as num).toDouble(),
    qualityMultiplier: (json['qualityMultiplier'] as num).toDouble(),
    subtotalPkr: (json['subtotalPkr'] as num).toDouble(),
    platformFeePkr: (json['platformFeePkr'] as num).toDouble(),
    totalPkr: (json['totalPkr'] as num).toInt(),
  );
}

/// Computes urgency multiplier from deadline days: >7 -> 1.0, 3..7 -> 1.15, <3 -> 1.35.
double urgencyMultiplierForDays(int deadlineDays) {
  if (deadlineDays > 7) return 1.0;
  if (deadlineDays >= 3) return 1.15;
  return 1.35;
}

/// Deterministic Paid survey price quote rounded up to the nearest 10 PKR.
PriceQuote calculatePaidQuote({
  required int estimatedMinutes,
  required int targetResponses,
  required AudienceGroup audience,
  required int deadlineDays,
  QualityLevel quality = QualityLevel.standard,
}) {
  final safeMinutes = estimatedMinutes.clamp(1, 60);
  final safeTarget = targetResponses.clamp(1, 1000);
  final urgency = urgencyMultiplierForDays(deadlineDays);
  final perResponse =
      12.0 * safeMinutes * audience.multiplier * urgency * quality.multiplier;
  final subtotal = perResponse * safeTarget;
  final rawTotal = double.parse((subtotal * 1.10).toStringAsFixed(2));
  final roundedTotal = (rawTotal / 10).ceil() * 10;
  final platformFee = roundedTotal - subtotal;

  return PriceQuote(
    perResponsePkr: double.parse(perResponse.toStringAsFixed(2)),
    targetResponses: safeTarget,
    estimatedMinutes: safeMinutes,
    audienceMultiplier: audience.multiplier,
    urgencyMultiplier: urgency,
    qualityMultiplier: quality.multiplier,
    subtotalPkr: double.parse(subtotal.toStringAsFixed(2)),
    platformFeePkr: double.parse(platformFee.toStringAsFixed(2)),
    totalPkr: roundedTotal,
  );
}
