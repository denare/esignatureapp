import 'package:flutter_test/flutter_test.dart';
import 'package:e_signature_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const OfficerSignApp());
    expect(find.text('E-Saini Ya Afisa (Officer Sign)'), findsOneWidget);
  });
}
