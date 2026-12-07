import 'dart:math' as math;

import 'package:raay/data/models/models.dart';

/// Descriptive statistics for numeric/Likert/rating questions.
class DescriptiveStats {
  const DescriptiveStats({
    required this.count,
    required this.mean,
    required this.median,
    required this.mode,
    required this.stdDev,
    required this.min,
    required this.max,
  });

  final int count;
  final double mean;
  final double median;
  final double mode;
  final double stdDev;
  final double min;
  final double max;
}

/// Daily response velocity point for time-series charts.
class DailyResponsePoint {
  const DailyResponsePoint({required this.dayLabel, required this.count});

  final String dayLabel;
  final int count;
}

/// Simple keyword sentiment breakdown for open-text responses.
class SentimentSummary {
  const SentimentSummary({
    required this.positive,
    required this.neutral,
    required this.constructive,
  });

  final int positive;
  final int neutral;
  final int constructive;
}

/// Pure statistical helper functions for Survey Results (Screen 20).
abstract final class StatisticsHelper {
  static DescriptiveStats? computeDescriptive(List<double> values) {
    if (values.isEmpty) return null;
    final sorted = List<double>.from(values)..sort();
    final n = sorted.length;
    final sum = sorted.reduce((a, b) => a + b);
    final mean = sum / n;

    final median = n.isOdd
        ? sorted[n ~/ 2]
        : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;

    final freq = <double, int>{};
    for (final v in sorted) {
      freq[v] = (freq[v] ?? 0) + 1;
    }
    var mode = sorted.first;
    var bestCount = 0;
    for (final entry in freq.entries) {
      if (entry.value > bestCount) {
        bestCount = entry.value;
        mode = entry.key;
      }
    }

    final sqDiffSum = sorted.fold<double>(
      0,
      (acc, v) => acc + math.pow(v - mean, 2).toDouble(),
    );
    final stdDev = math.sqrt(sqDiffSum / n);

    return DescriptiveStats(
      count: n,
      mean: mean,
      median: median,
      mode: mode,
      stdDev: stdDev,
      min: sorted.first,
      max: sorted.last,
    );
  }

  /// Groups responses by calendar day (up to last 7 active days, chronological).
  static List<DailyResponsePoint> computeDailyTrend(
    List<SurveyResponse> responses,
  ) {
    if (responses.isEmpty) return const [];
    final buckets = <DateTime, int>{};
    for (final r in responses) {
      final day = DateTime(r.createdAt.year, r.createdAt.month, r.createdAt.day);
      buckets[day] = (buckets[day] ?? 0) + 1;
    }
    final sortedDays = buckets.keys.toList()..sort();
    final recent = sortedDays.length > 7
        ? sortedDays.sublist(sortedDays.length - 7)
        : sortedDays;

    return recent
        .map(
          (d) => DailyResponsePoint(
            dayLabel: '${d.day}/${d.month}',
            count: buckets[d] ?? 0,
          ),
        )
        .toList();
  }

  /// Lightweight deterministic sentiment categorization for open-ended answers.
  static SentimentSummary analyzeSentiment(List<String> answers) {
    const posWords = {'good', 'great', 'better', 'clear', 'helpful', 'easy', 'love', 'nice', 'engaged'};
    const conWords = {'improve', 'problem', 'issue', 'slow', 'bad', 'hard', 'fix', 'short', 'unstable'};
    var pos = 0;
    var neu = 0;
    var con = 0;

    for (final raw in answers) {
      final words = raw.toLowerCase().split(RegExp(r'[^a-z]+')).toSet();
      final pScore = words.intersection(posWords).length;
      final cScore = words.intersection(conWords).length;
      if (pScore > cScore) {
        pos++;
      } else if (cScore > pScore) {
        con++;
      } else {
        neu++;
      }
    }
    return SentimentSummary(positive: pos, neutral: neu, constructive: con);
  }
}
