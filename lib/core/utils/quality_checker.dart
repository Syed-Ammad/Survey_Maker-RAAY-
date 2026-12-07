import 'package:raay/data/models/models.dart';

/// Result of evaluating all quality rules on a newly submitted response.
class QualityCheckResult {
  const QualityCheckResult({
    required this.flags,
    required this.status,
  });

  final List<ResponseFlag> flags;

  /// Never [ResponseStatus.rejected]: only [ResponseStatus.flagged] or [ResponseStatus.accepted].
  final ResponseStatus status;
}

/// Pure, unit-tested quality-check engine (Section 7.4).
abstract final class QualityChecker {
  static QualityCheckResult evaluate({
    required SurveyModel survey,
    required List<AnswerItem> answers,
    required int durationMs,
    required String respondentId,
    required String deviceHash,
    required String ipHash,
    required List<SurveyResponse> existingResponses,
    DateTime? now,
  }) {
    final flags = <ResponseFlag>[];
    final currentTime = now ?? DateTime.now();

    // 1. TOO_FAST: durationMs < 0.30 * (estimatedMinutes * 60000)
    final minExpectedMs = (0.30 * survey.estimatedMinutes * 60000).round();
    if (durationMs < minExpectedMs) {
      final secs = (durationMs / 1000).round().clamp(0, 9999);
      flags.add(
        ResponseFlag(
          code: FlagCode.tooFast,
          detail: 'Too fast ($secs s)',
        ),
      );
    }

    // Map answers by questionId for lookup.
    final answerByQ = {for (final a in answers) a.questionId: a};

    // 2. ATTENTION_FAIL: wrong answer to any attention-check question
    for (final q in survey.questions.where((q) => q.isAttentionCheck)) {
      final ans = answerByQ[q.id];
      final expected = q.correctAnswer?.trim().toLowerCase();
      final actual = ans?.displayValue.trim().toLowerCase();
      if (expected != null && actual != expected) {
        flags.add(
          const ResponseFlag(
            code: FlagCode.attentionFail,
            detail: 'Failed attention check',
          ),
        );
        break;
      }
    }

    // 3. STRAIGHT_LINING: same choice index on 5+ consecutive scale/choice questions
    var longestRun = 0;
    var currentRun = 0;
    int? prevIndex;
    for (final q in survey.questions) {
      if (!q.isScaleOrChoice || q.isAttentionCheck) continue;
      final ans = answerByQ[q.id];
      if (ans == null) {
        currentRun = 0;
        prevIndex = null;
        continue;
      }
      final idx = _choiceIndex(q, ans.displayValue);
      if (idx == null) {
        currentRun = 0;
        prevIndex = null;
        continue;
      }
      if (idx == prevIndex) {
        currentRun++;
      } else {
        currentRun = 1;
        prevIndex = idx;
      }
      if (currentRun > longestRun) longestRun = currentRun;
    }
    if (longestRun >= 5) {
      flags.add(
        const ResponseFlag(
          code: FlagCode.straightLining,
          detail: 'Same answer repeated',
        ),
      );
    }

    // 4. DUPLICATE_DEVICE: another account answered the same survey from same deviceHash
    final dupDevice = existingResponses.cast<SurveyResponse?>().firstWhere(
      (r) =>
          r != null &&
          r.surveyId == survey.id &&
          r.deviceHash == deviceHash &&
          r.respondentId != respondentId,
      orElse: () => null,
    );
    if (dupDevice != null) {
      flags.add(
        ResponseFlag(
          code: FlagCode.duplicateDevice,
          detail: 'Same device as ${dupDevice.displayCode}',
        ),
      );
    }

    // 5. DUPLICATE_TEXT: identical normalized open text or gibberish/too short
    final existingTexts = <String>{};
    for (final r in existingResponses.where((r) => r.surveyId == survey.id)) {
      for (final q in survey.questions.where((q) => q.type == QuestionType.openText)) {
        final a = r.answers.cast<AnswerItem?>().firstWhere(
          (item) => item?.questionId == q.id,
          orElse: () => null,
        );
        if (a != null) {
          final norm = _normalizeText(a.displayValue);
          if (norm.isNotEmpty) existingTexts.add(norm);
        }
      }
    }
    for (final q in survey.questions.where((q) => q.type == QuestionType.openText)) {
      final ans = answerByQ[q.id];
      if (ans == null) continue;
      final raw = ans.displayValue.trim();
      if (raw.isEmpty && !q.required) continue;
      final norm = _normalizeText(raw);
      if (_isGibberishOrTooShort(norm) || existingTexts.contains(norm)) {
        flags.add(
          const ResponseFlag(
            code: FlagCode.duplicateText,
            detail: 'Repeated or empty text',
          ),
        );
        break;
      }
    }

    // 6. NETWORK_SIGNAL: > 10 responses from same ipHash within an hour (warning only)
    final oneHourAgo = currentTime.subtract(const Duration(hours: 1));
    final recentSameIp = existingResponses
        .where((r) => r.ipHash == ipHash && r.createdAt.isAfter(oneHourAgo))
        .length;
    if (recentSameIp >= 10) {
      flags.add(
        const ResponseFlag(
          code: FlagCode.networkSignal,
          detail: 'Unusual network activity',
        ),
      );
    }

    // NETWORK_SIGNAL is warning-only and never flags a response alone.
    final hasActionableFlag = flags.any((f) => f.code != FlagCode.networkSignal);
    return QualityCheckResult(
      flags: flags,
      status: hasActionableFlag ? ResponseStatus.flagged : ResponseStatus.accepted,
    );
  }

  static int? _choiceIndex(QuestionModel q, String answer) {
    if (q.type == QuestionType.likert || q.type == QuestionType.rating) {
      return int.tryParse(answer.trim());
    }
    final idx = q.options.indexWhere(
      (opt) => opt.trim().toLowerCase() == answer.trim().toLowerCase(),
    );
    return idx >= 0 ? idx : null;
  }

  static String _normalizeText(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  static bool _isGibberishOrTooShort(String normalized) {
    if (normalized.length < 4) return true;
    // Repeated single character like "aaaaaa" or "11111"
    final uniqueChars = normalized.replaceAll(' ', '').split('').toSet();
    if (uniqueChars.length <= 2) return true;
    return false;
  }
}
