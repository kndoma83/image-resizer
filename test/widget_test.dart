import 'package:flutter_test/flutter_test.dart';
import 'package:galpi/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GalpiApp());
    expect(find.text('갈  피'), findsOneWidget);
  });
}
