/// Input length, security, and rate-limit constants (brief Sections 6.2, 8.1, 8.5).
abstract final class AppLimits {
  static const int titleMin = 3;
  static const int titleMax = 120;
  static const int descriptionMax = 1000;
  static const int aiPromptMin = 20;
  static const int aiPromptMax = 1000;
  static const int questionTextMin = 3;
  static const int questionTextMax = 200;
  static const int optionTextMin = 1;
  static const int optionTextMax = 80;
  static const int minOptions = 2;
  static const int maxOptions = 10;
  static const int openAnswerMax = 500;
  static const int passcodeMin = 6;
  static const int passcodeMax = 12;
  static const int appealMax = 280;
  static const int minQuestionsToPublish = 3;
  static const int minAiQuestions = 5;
  static const int maxAiQuestions = 20;

  static const int otpLength = 6;
  static const int otpMaxAttempts = 5;
  static const int otpResendSeconds = 60;
  static const int passcodeMaxAttempts = 5;
  static const int passcodeLockMinutes = 15;
  static const String mockOtpCode = '123456';
}
