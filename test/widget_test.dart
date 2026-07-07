import 'package:flutter_test/flutter_test.dart';
import 'package:digital_scrapbook/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('我的手帐本'), findsOneWidget);
  });
}
