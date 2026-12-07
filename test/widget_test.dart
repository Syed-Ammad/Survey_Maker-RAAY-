import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raay/app/app.dart';

void main() {
  testWidgets('RaayApp opens on Onboarding and enters Demo mode to Home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RaayApp()));
    await tester.pumpAndSettle();

    expect(find.text('Create surveys in minutes'), findsOneWidget);
    expect(find.text('Try demo account'), findsOneWidget);

    await tester.ensureVisible(find.text('Try demo account'));
    await tester.tap(find.text('Try demo account'));
    await tester.pumpAndSettle();

    expect(find.text('Your credits'), findsOneWidget);
    expect(find.text('Online learning survey'), findsOneWidget);
  });
}
