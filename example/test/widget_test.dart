import 'package:example/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'ExampleApp renders enterprise chat list and opens context menu',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ExampleApp());

      expect(find.text('Enterprise Chat (1,000 Items)'), findsOneWidget);
      expect(find.textContaining('Message #0'), findsOneWidget);

      await tester.longPress(find.textContaining('Message #0'));
      await tester.pumpAndSettle();

      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    },
  );
}
