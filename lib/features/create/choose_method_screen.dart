import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/features/create/draft_state.dart';

/// Screen 05: Create - choose method (Build manually, Template, or AI).
class ChooseMethodScreen extends ConsumerWidget {
  const ChooseMethodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const RaayTopBar(title: 'New survey'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          Text('How do you want to create it?', style: AppTypography.title),
          const SizedBox(height: AppSpacing.lg),
          _MethodCard(
            icon: Icons.edit_note_outlined,
            title: 'Build manually',
            description:
                'Write your own questions: dropdown, Likert, options, text',
            buttonLabel: 'Start building',
            onPressed: () {
              ref.read(surveyDraftProvider.notifier).startNew();
              context.push(AppRoutes.createManual);
            },
          ),
          const SizedBox(height: AppSpacing.cardGap),
          _MethodCard(
            icon: Icons.dashboard_customize_outlined,
            title: 'Start from a template',
            description: 'Pick a ready-made survey and edit it',
            buttonLabel: 'Browse templates',
            onPressed: () => context.push(AppRoutes.createTemplates),
          ),
          const SizedBox(height: AppSpacing.cardGap),
          _MethodCard(
            icon: Icons.auto_awesome_outlined,
            title: 'Generate with AI',
            description: 'Describe your study and get a draft in seconds',
            buttonLabel: 'Start with AI',
            isPrimary: true,
            onPressed: () => context.push(AppRoutes.createAi),
          ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
    this.isPrimary = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return RaayCard(
      onTap: onPressed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.infoTint,
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: AppTypography.heading)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(description, style: AppTypography.label),
          const SizedBox(height: AppSpacing.md),
          RaayButton(
            label: buttonLabel,
            variant: isPrimary
                ? RaayButtonVariant.primary
                : RaayButtonVariant.secondary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
