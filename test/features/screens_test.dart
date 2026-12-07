import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raay/app/providers.dart';
import 'package:raay/core/theme/theme.dart';
import 'package:raay/data/repositories/mock/mock_seed.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';
import 'package:raay/features/create/choose_method_screen.dart';
import 'package:raay/features/create/review_publish_screen.dart';
import 'package:raay/features/respondent/fill_survey_screen.dart';
import 'package:raay/features/responses/responses_flagged_screen.dart';
import 'package:raay/features/responses/results_summary_screen.dart';
import 'package:raay/features/sharing/share_survey_screen.dart';
import 'package:raay/l10n/app_localizations.dart';

Widget _wrapWithStore(Widget screen, MockStore store) {
  return ProviderScope(
    overrides: [mockStoreProvider.overrideWithValue(store)],
    child: MaterialApp(
      theme: AppTheme.light(),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: screen,
    ),
  );
}

void main() {
  late MockStore store;

  setUp(() {
    store = MockStore()..ensureInitialized();
    store.currentUid = MockSeedData.ayeshaUid;
  });

  tearDown(() => store.dispose());

  testWidgets('Screen 05 ChooseMethodScreen renders 3 distinct creation options', (tester) async {
    await tester.pumpWidget(_wrapWithStore(const ChooseMethodScreen(), store));
    await tester.pumpAndSettle();

    expect(find.text('Build manually'), findsOneWidget);
    expect(find.text('Start from a template'), findsOneWidget);
    expect(find.text('Generate with AI'), findsOneWidget);
  });

  testWidgets('Screen 07 ReviewPublishScreen shows Exchange shortage warning & Paid quote', (tester) async {
    await tester.pumpWidget(_wrapWithStore(const ReviewPublishScreen(), store));
    await tester.pumpAndSettle();

    expect(find.text('Exchange (earn credits)'), findsOneWidget);
    expect(find.textContaining('You need 30 more credits'), findsOneWidget);
    expect(find.textContaining('Paid · PKR'), findsOneWidget);
  });

  testWidgets('Screen 10 FillSurveyScreen renders question 1 and gates Next until answered', (tester) async {
    await tester.pumpWidget(
      _wrapWithStore(
        const FillSurveyScreen(surveyId: MockSeedData.campusFoodId),
        store,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 12'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 12'), findsOneWidget);
  });

  testWidgets('Screen 12 ResponsesFlaggedScreen shows counts and flagged items', (tester) async {
    await tester.pumpWidget(
      _wrapWithStore(
        const ResponsesFlaggedScreen(
          surveyId: MockSeedData.onlineLearningSurveyId,
          initialFlaggedOnly: true,
        ),
        store,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('87'), findsOneWidget);
    expect(find.text('Respondent #0172'), findsOneWidget);
    expect(find.text('Approve'), findsWidgets);
  });

  testWidgets('Screen 20 ResultsSummaryScreen shows charts and toggles table view', (tester) async {
    await tester.pumpWidget(
      _wrapWithStore(
        const ResultsSummaryScreen(surveyId: MockSeedData.onlineLearningSurveyId),
        store,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Online learning survey'), findsOneWidget);
    expect(find.textContaining('87 accepted responses'), findsOneWidget);
    expect(find.text('Responses over time'), findsOneWidget);

    await tester.tap(find.text('Table view'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Option'), findsWidgets);
  });

  testWidgets('Screen 21 ShareSurveyScreen shows link, access chips, and QR card', (tester) async {
    await tester.pumpWidget(
      _wrapWithStore(
        const ShareSurveyScreen(surveyId: MockSeedData.onlineLearningSurveyId),
        store,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Who can answer'), findsOneWidget);
    expect(find.text('QR code'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });
}
