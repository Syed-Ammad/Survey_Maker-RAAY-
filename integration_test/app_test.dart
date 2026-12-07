import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:raay/app/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Core mock-mode journey: Onboarding -> Demo -> Home -> Surveys -> Profile -> Settings', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RaayApp()));
    await tester.pumpAndSettle();

    expect(find.text('Create surveys in minutes'), findsOneWidget);
    await tester.ensureVisible(find.text('Try demo account'));
    await tester.tap(find.text('Try demo account'));
    await tester.pumpAndSettle();

    expect(find.text('Your credits'), findsOneWidget);

    await tester.tap(find.text('Surveys'));
    await tester.pumpAndSettle();
    expect(find.text('Surveys for you'), findsOneWidget);

    await tester.tap(find.text('Flagged'));
    await tester.pumpAndSettle();
    expect(find.text('Flagged responses'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy: what we check'), findsOneWidget);
  });
}
