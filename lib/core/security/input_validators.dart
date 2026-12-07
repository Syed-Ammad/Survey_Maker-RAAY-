import 'package:raay/core/constants/limits.dart';

/// Pure input validators and privacy masking utilities (Section 8.5 & 9).
abstract final class InputValidators {
  static final RegExp _pkMobileLocal = RegExp(r'^3[0-9]{9}$');
  static final RegExp _pkIban = RegExp(r'^PK[0-9]{2}[A-Z]{4}[0-9]{16}$');
  static final RegExp _shareToken = RegExp(r'^[A-Za-z0-9_-]{16,64}$');

  /// Normalizes spaces/dashes and validates Pakistani mobile local part (`3XX XXXXXXX`).
  static String normalizePkPhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('92') && digits.length == 12) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }
    return digits;
  }

  static bool isValidPkPhone(String raw) =>
      _pkMobileLocal.hasMatch(normalizePkPhone(raw));

  static String formatE164PkPhone(String raw) => '+92${normalizePkPhone(raw)}';

  /// Masks a phone number for UI display (e.g. `+92 3** ***4567`).
  static String maskPhone(String raw) {
    final local = normalizePkPhone(raw);
    if (local.length != 10) return '+92 *** ****';
    return '+92 ${local.substring(0, 1)}** ***${local.substring(6)}';
  }

  static bool isValidPkIban(String raw) =>
      _pkIban.hasMatch(raw.replaceAll(' ', '').toUpperCase());

  static bool isValidPayoutAccount({
    required String method,
    required String value,
  }) {
    if (method.toLowerCase() == 'bank') {
      return isValidPkIban(value);
    }
    return isValidPkPhone(value);
  }

  static String maskAccount(String raw) {
    final cleaned = raw.replaceAll(' ', '');
    if (cleaned.length <= 4) return '****';
    return '${'*' * (cleaned.length - 4)}${cleaned.substring(cleaned.length - 4)}';
  }

  static bool isValidSurveyTitle(String raw) {
    final len = raw.trim().length;
    return len >= AppLimits.titleMin && len <= AppLimits.titleMax;
  }

  static bool isValidDescription(String raw) =>
      raw.trim().length <= AppLimits.descriptionMax;

  static bool isValidAiPrompt(String raw) {
    final len = raw.trim().length;
    return len >= AppLimits.aiPromptMin && len <= AppLimits.aiPromptMax;
  }

  static bool isValidQuestionText(String raw) {
    final len = raw.trim().length;
    return len >= AppLimits.questionTextMin && len <= AppLimits.questionTextMax;
  }

  static bool isValidOptionText(String raw) {
    final len = raw.trim().length;
    return len >= AppLimits.optionTextMin && len <= AppLimits.optionTextMax;
  }

  static bool isValidOpenAnswer(String raw, {int maxLength = AppLimits.openAnswerMax}) =>
      raw.length <= maxLength;

  static bool isValidPasscode(String raw) {
    final len = raw.length;
    return len >= AppLimits.passcodeMin && len <= AppLimits.passcodeMax;
  }

  /// Returns a simple passcode strength score: 0 (weak), 1 (fair), 2 (strong).
  static int passcodeStrength(String raw) {
    if (!isValidPasscode(raw)) return 0;
    final hasLetters = RegExp(r'[A-Za-z]').hasMatch(raw);
    final hasDigits = RegExp(r'[0-9]').hasMatch(raw);
    final hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(raw);
    if (raw.length >= 8 && hasLetters && hasDigits && hasSpecial) return 2;
    if (hasLetters && hasDigits) return 1;
    return 0;
  }

  static bool isValidAppealReason(String raw) {
    final len = raw.trim().length;
    return len >= 5 && len <= AppLimits.appealMax;
  }

  static bool isValidShareToken(String raw) => _shareToken.hasMatch(raw);
}
