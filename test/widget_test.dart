import 'package:flutter_test/flutter_test.dart';
import 'package:e_signature_app/main.dart';

void main() {
  testWidgets('shows the onboarding screen for a new guest', (WidgetTester tester) async {
    await tester.pumpWidget(const OfficerSignApp());
    expect(find.text('E-SIGNATURE PRO'), findsOneWidget);
    expect(find.text('ANZA KUTUMIA SEHEMU YA MAJARIBIO'), findsOneWidget);
  });
}
