import 'package:flutter_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Onboarding carousel shows branding and reaches Camera '
      'Permission via Get Started', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SignaLinkApp()));

    expect(find.text('SignaLink'), findsOneWidget);
    expect(find.text('Bridging Signs. Connecting Lives.'), findsOneWidget);

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    expect(find.text('Camera Access Required'), findsOneWidget);
  });
}
