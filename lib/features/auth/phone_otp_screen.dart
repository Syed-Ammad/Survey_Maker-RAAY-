import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/app_config.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/limits.dart';
import 'package:raay/core/security/input_validators.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/data/repositories/repositories.dart';

/// Screen 02: Phone OTP verification (+92 validation, 6-box code, resend timer).
class PhoneOtpScreen extends ConsumerStatefulWidget {
  const PhoneOtpScreen({this.mode = 'signup', super.key});

  final String mode;

  @override
  ConsumerState<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends ConsumerState<PhoneOtpScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _codeSent = false;
  bool _sending = false;
  bool _verifying = false;
  String? _phoneError;
  String? _otpError;
  int _resendSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _resendSeconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _sendCode() async {
    final raw = _phoneController.text.trim();
    if (!InputValidators.isValidPkPhone(raw)) {
      setState(
        () => _phoneError = 'Enter a valid Pakistani mobile number (3XX XXXXXXX).',
      );
      return;
    }
    setState(() {
      _phoneError = null;
      _otpError = null;
      _sending = true;
    });
    try {
      final e164 = InputValidators.formatE164PkPhone(raw);
      await ref.read(authRepositoryProvider).sendOtp(e164);
      if (!mounted) return;
      setState(() => _codeSent = true);
      _startCountdown();
      _otpFocusNodes.first.requestFocus();
      final isMock = ref.read(backendModeProvider) == BackendMode.mock;
      RaayToast.show(
        context,
        message: isMock
            ? 'Mock mode: use demo code 123456.'
            : '6-digit verification code sent via SMS.',
      );
    } on RepositoryException catch (e) {
      if (mounted) setState(() => _phoneError = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String get _enteredCode =>
      _otpControllers.map((c) => c.text.trim()).join();

  void _handleOtpChange(int index, String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 1) {
      // Paste support across all 6 boxes.
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextIdx = digits.length.clamp(0, 5);
      _otpFocusNodes[nextIdx].requestFocus();
      setState(() => _otpError = null);
      return;
    }
    _otpControllers[index].text = digits;
    if (digits.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (digits.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
    setState(() => _otpError = null);
  }

  Future<void> _verifyCode() async {
    final code = _enteredCode;
    if (code.length < AppLimits.otpLength) {
      setState(() => _otpError = 'Enter all 6 digits of the verification code.');
      return;
    }
    setState(() {
      _otpError = null;
      _verifying = true;
    });
    try {
      final e164 = InputValidators.formatE164PkPhone(_phoneController.text);
      final res = await ref.read(authRepositoryProvider).verifyOtp(
        phoneE164: e164,
        code: code,
      );
      if (!mounted) return;
      ref.read(dataVersionProvider.notifier).state++;
      if (res.isNewAccount || !res.user.profileCompleted) {
        context.go(AppRoutes.profileSetup);
      } else {
        context.go(AppRoutes.home);
      }
    } on RepositoryException catch (e) {
      if (mounted) setState(() => _otpError = e.message);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: RaayTopBar(
        title: widget.mode == 'login' ? 'Sign in' : 'Verify your phone',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Verify your phone', style: AppTypography.title),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'We will send you a 6-digit code',
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '+92',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: RaayTextField(
                    controller: _phoneController,
                    hint: '3XX XXXXXXX',
                    errorText: _phoneError,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9\s-]')),
                      LengthLimitingTextInputFormatter(13),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            RaayButton(
              label: _codeSent ? 'Send code again' : 'Send code',
              variant: _codeSent
                  ? RaayButtonVariant.secondary
                  : RaayButtonVariant.primary,
              isLoading: _sending,
              onPressed: _resendSeconds == 0 ? _sendCode : null,
            ),
            if (_codeSent) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Enter the code',
                style: AppTypography.label.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: List.generate(6, (i) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 5 ? AppSpacing.xs : 0),
                      child: TextField(
                        controller: _otpControllers[i],
                        focusNode: _otpFocusNodes[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: AppTypography.heading,
                        onChanged: (v) => _handleOtpChange(i, v),
                        decoration: const InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              if (_otpError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _otpError!,
                  style: AppTypography.tag.copyWith(color: AppColors.errorText),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              if (_resendSeconds > 0)
                Text(
                  'Resend code in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                  style: AppTypography.label,
                ),
              const SizedBox(height: AppSpacing.md),
              RaayButton(
                label: 'Verify',
                isLoading: _verifying,
                onPressed: _verifyCode,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'One account per phone number. This keeps responses genuine.',
                      style: AppTypography.label,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
