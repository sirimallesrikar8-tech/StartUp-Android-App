import 'package:flutter_test/flutter_test.dart';
import 'package:eventallinone_app/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const EventAllInOneApp());

    // Just check app loads without crashing
    expect(find.byType(EventAllInOneApp), findsOneWidget);
  });
}
