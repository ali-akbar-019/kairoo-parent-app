import 'package:flutter_test/flutter_test.dart';
import 'package:kairoo_parent/app.dart';

void main() {
  testWidgets('KAIROO onboarding renders and advances', (tester) async {
    await tester.pumpWidget(const KairooApp());
    await tester.pumpAndSettle();
    expect(find.text('KAIROO'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Learning through conversation'), findsOneWidget);
  });
}
