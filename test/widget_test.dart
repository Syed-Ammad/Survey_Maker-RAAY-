import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raay/app/app.dart';

void main() {
  testWidgets('RaayApp boots in mock mode and opens Design System Gallery', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RaayApp()));
    await tester.pumpAndSettle();

    expect(find.text('RAAY Setup Ready'), findsOneWidget);
    await tester.tap(find.text('Open Design System Gallery'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Design System Gallery'), findsOneWidget);
  });
}
