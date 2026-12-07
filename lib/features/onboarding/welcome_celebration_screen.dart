import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/app/router.dart';
import 'package:raay/core/theme/colors.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/typography.dart';
import 'package:raay/core/widgets/widgets.dart';

/// Post-signup celebration screen with animated rising balloons (respects reduced motion).
class WelcomeCelebrationScreen extends ConsumerStatefulWidget {
  const WelcomeCelebrationScreen({super.key});

  @override
  ConsumerState<WelcomeCelebrationScreen> createState() =>
      _WelcomeCelebrationScreenState();
}

class _WelcomeCelebrationScreenState
    extends ConsumerState<WelcomeCelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    final firstName = (user?.displayName.trim().isNotEmpty == true)
        ? user!.displayName.trim().split(' ').first
        : 'Friend';

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: AppColors.auroraGradient),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _BalloonsPainter(progress: _controller.value),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        gradient: AppColors.heroGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.celebration_outlined,
                        size: 44,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Welcome, $firstName!',
                    textAlign: TextAlign.center,
                    style: AppTypography.title.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    "We're glad you're here.",
                    textAlign: TextAlign.center,
                    style: AppTypography.heading.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RaayCard(
                    child: Column(
                      children: [
                        const RaayTag(
                          kind: RaayTagKind.accepted,
                          labelOverride: 'Rs 100 demo welcome credit added',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Start by taking a 30-second tour of RAAY or jump straight into your workspace.',
                          textAlign: TextAlign.center,
                          style: AppTypography.label,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  RaayButton(
                    label: 'Take a quick tour',
                    leadingIcon: Icons.explore_outlined,
                    onPressed: () => context.go('${AppRoutes.home}?tour=true'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  RaayButton(
                    label: 'Skip to Home',
                    variant: RaayButtonVariant.secondary,
                    onPressed: () async {
                      await ref
                          .read(authRepositoryProvider)
                          .updateProfile(tutorialSeen: true);
                      if (context.mounted) context.go(AppRoutes.home);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalloonsPainter extends CustomPainter {
  const _BalloonsPainter({required this.progress});

  final double progress;

  static const _balloons = [
    (xFrac: 0.14, offset: 0.0, radius: 22.0, color: AppColors.primary),
    (xFrac: 0.30, offset: 0.35, radius: 18.0, color: AppColors.gradientEnd),
    (xFrac: 0.50, offset: 0.65, radius: 24.0, color: AppColors.success),
    (xFrac: 0.72, offset: 0.20, radius: 20.0, color: AppColors.flag),
    (xFrac: 0.88, offset: 0.52, radius: 19.0, color: AppColors.primary),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final stringPaint = Paint()
      ..color = AppColors.muted.withValues(alpha: 0.35)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    for (final b in _balloons) {
      final t = (progress + b.offset) % 1.0;
      final y = size.height * (1.15 - t * 1.35);
      final sway = math.sin((t * math.pi * 4) + b.offset * 6) * 10;
      final cx = size.width * b.xFrac + sway;

      final fillPaint = Paint()
        ..color = b.color.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill;

      final rect = Rect.fromCenter(
        center: Offset(cx, y),
        width: b.radius * 1.75,
        height: b.radius * 2.1,
      );
      canvas.drawOval(rect, fillPaint);

      final path = Path()
        ..moveTo(cx, y + b.radius * 1.05)
        ..quadraticBezierTo(
          cx + 6,
          y + b.radius * 1.8,
          cx - 4,
          y + b.radius * 2.6,
        );
      canvas.drawPath(path, stringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BalloonsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
