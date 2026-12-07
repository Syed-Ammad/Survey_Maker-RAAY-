/// RAAY economy and reputation constants (brief Section 7.2 & 7.5).
const int welcomeBonusDemoCredits = 100;
const int minWithdrawPkr = 500;
const int maxTargetResponses = 1000;
const int minTargetResponses = 10;

/// Credits earned by answering a survey of [minutes] estimated length (6 min -> 8).
double rewardCredits(int minutes) =>
    (1.25 * minutes).roundToDouble().clamp(2, 40);

/// Exchange publish cost: 1 credit per requested response.
int publishCostExchange(int targetResponses) => targetResponses;

/// Proportional exchange credit refund for unmet responses when closing early.
int earlyCloseRefundCredits({
  required int targetResponses,
  required int acceptedResponses,
}) {
  if (targetResponses <= 0) return 0;
  final unmet = targetResponses - acceptedResponses;
  if (unmet <= 0) return 0;
  return unmet.clamp(0, targetResponses);
}

const double initialReputation = 4.0;
const double acceptedReputationDelta = 0.02;
const double rejectedReputationDelta = -0.10;

double clampReputation(double value) =>
    double.parse(value.clamp(1.0, 5.0).toStringAsFixed(2));

/// Respondent reputation tiers (Section 7.5).
enum ReputationLevel { newcomer, regular, trusted }

ReputationLevel computeReputationLevel({
  required int acceptedCount,
  required double reputation,
}) {
  if (acceptedCount >= 30 && reputation >= 4.5) {
    return ReputationLevel.trusted;
  }
  if (acceptedCount >= 10) {
    return ReputationLevel.regular;
  }
  return ReputationLevel.newcomer;
}
