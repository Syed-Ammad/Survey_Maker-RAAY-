import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/constants/pricing.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Post-OTP profile setup screen so new users enter their own name & details (no hardcoded name).
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _institutionController = TextEditingController();

  int _age = 22;
  AudienceGroup _group = AudienceGroup.universityStudents;
  String _language = 'en';
  bool _saving = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = 'Please enter your name (at least 2 characters).');
      return;
    }
    setState(() {
      _nameError = null;
      _saving = true;
    });
    try {
      await ref.read(authRepositoryProvider).updateProfile(
        displayName: name,
        age: _age,
        audienceGroup: _group.name,
        city: _cityController.text.trim(),
        institution: _institutionController.text.trim(),
        language: _language,
        profileCompleted: true,
      );
      ref.read(localeProvider.notifier).state = Locale(_language);
      ref.read(dataVersionProvider.notifier).state++;
      if (!mounted) return;
      context.go(AppRoutes.welcomeCelebration);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'Complete your profile', showBack: false),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          Text('Tell us a bit about you', style: AppTypography.title),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'This personalises your profile and matches you with eligible surveys.',
            style: AppTypography.label,
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayTextField(
            controller: _nameController,
            label: 'Full name',
            hint: 'e.g. Syed Ammad',
            errorText: _nameError,
            maxLength: 60,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          RaayCard(
            child: RaayStepper(
              label: 'Your age',
              value: _age,
              min: 15,
              max: 85,
              onChanged: (v) => setState(() => _age = v),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your role / audience group',
            style: AppTypography.label.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<AudienceGroup>(
            initialValue: _group,
            items: AudienceGroup.values
                .map((g) => DropdownMenuItem(value: g, child: Text(g.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _group = v);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          RaayTextField(
            controller: _cityController,
            label: 'City (optional)',
            hint: 'e.g. Islamabad, Lahore, Karachi',
            maxLength: 40,
          ),
          const SizedBox(height: AppSpacing.md),
          RaayTextField(
            controller: _institutionController,
            label: 'University or organisation (optional)',
            hint: 'e.g. FAST-NUCES, NUST',
            maxLength: 80,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Preferred language',
            style: AppTypography.label.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              RaayChip(
                label: 'English',
                selected: _language == 'en',
                onTap: () => setState(() => _language = 'en'),
              ),
              const SizedBox(width: AppSpacing.xs),
              RaayChip(
                label: 'اردو',
                selected: _language == 'ur',
                onTap: () => setState(() => _language = 'ur'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          RaayButton(
            label: 'Continue',
            isLoading: _saving,
            onPressed: _saveAndContinue,
          ),
        ],
      ),
    );
  }
}
