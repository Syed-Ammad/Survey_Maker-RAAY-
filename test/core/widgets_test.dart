import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raay/core/theme/spacing.dart';
import 'package:raay/core/theme/theme.dart';
import 'package:raay/core/widgets/design_gallery_screen.dart';
import 'package:raay/core/widgets/widgets.dart';
import 'package:raay/l10n/app_localizations.dart';

Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1.0,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  group('Core design-system widgets', () {
    testWidgets('RaayButton handles tap, disabled, and loading states', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              RaayButton(label: 'Primary', onPressed: () => taps++),
              const RaayButton(label: 'Disabled', onPressed: null),
              RaayButton(label: 'Saving', isLoading: true, onPressed: () => taps++),
            ],
          ),
        ),
      );

      final primarySize = tester.getSize(find.widgetWithText(RaayButton, 'Primary'));
      expect(primarySize.height, greaterThanOrEqualTo(AppSpacing.primaryButtonHeight));

      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Disabled'));
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('RaayTag renders all 7 status kinds with text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Wrap(
            children: [
              RaayTag(kind: RaayTagKind.live),
              RaayTag(kind: RaayTagKind.flagged),
              RaayTag(kind: RaayTagKind.rejected),
              RaayTag(kind: RaayTagKind.accepted),
              RaayTag(kind: RaayTagKind.pending),
              RaayTag(kind: RaayTagKind.exchange),
              RaayTag(kind: RaayTagKind.paid),
            ],
          ),
        ),
      );

      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Flagged'), findsOneWidget);
      expect(find.text('Rejected'), findsOneWidget);
      expect(find.text('Accepted'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Exchange'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
    });

    testWidgets('RaayChip enforces 48dp tap target and toggles', (tester) async {
      var selected = false;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => RaayChip(
              label: 'Short',
              selected: selected,
              onTap: () => setState(() => selected = !selected),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(RaayChip));
      expect(size.height, greaterThanOrEqualTo(AppSpacing.minTapTarget));
      expect(size.width, greaterThanOrEqualTo(AppSpacing.minTapTarget));

      await tester.tap(find.text('Short'));
      await tester.pump();
      expect(selected, isTrue);
    });

    testWidgets('RaayStepper increments and decrements within bounds', (tester) async {
      var value = 10;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => RaayStepper(
              label: 'Responses',
              value: value,
              min: 10,
              max: 20,
              step: 5,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
      expect(value, 15);

      await tester.tap(find.byTooltip('Decrease'));
      await tester.pump();
      expect(value, 10);
    });

    testWidgets('RaayErrorState triggers Retry callback', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        _wrap(RaayErrorState(onRetry: () => retried = true)),
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('DesignGalleryScreen renders cleanly at 2.0 text scale and Urdu RTL', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DesignGalleryScreen(),
          locale: const Locale('ur'),
          textScale: 2.0,
        ),
      );
      await tester.pump();

      expect(find.text('ڈیزائن سسٹم گیلری'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
