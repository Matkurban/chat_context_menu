import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF2196F3),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext ctx, Animation<double> a, Animation<double> b) => builder(ctx),
        );
      },
      home: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
          child: child,
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'idle ChatSelectableText mounts zero CompositedTransformTarget, CustomPaint, or Shortcuts',
    (WidgetTester tester) async {
      final ChatSelectableTextController controller = ChatSelectableTextController();

      await tester.pumpWidget(
        _TestApp(
          child: Center(
            child: ChatSelectableText(
              'Zero idle overhead verification text',
              controller: controller,
            ),
          ),
        ),
      );

      final Finder textFinder = find.byType(ChatSelectableText);
      expect(
        find.descendant(of: textFinder, matching: find.byType(CompositedTransformTarget)),
        findsNothing,
      );
      expect(find.descendant(of: textFinder, matching: find.byType(CustomPaint)), findsNothing);
      expect(find.descendant(of: textFinder, matching: find.byType(Shortcuts)), findsNothing);

      // Activate selection -> active widgets mount on demand.
      expect(controller.selectAll(), isTrue);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: textFinder, matching: find.byType(CompositedTransformTarget)),
        findsOneWidget,
      );
      expect(find.descendant(of: textFinder, matching: find.byType(CustomPaint)), findsOneWidget);
      expect(find.descendant(of: textFinder, matching: find.byType(Shortcuts)), findsOneWidget);

      // Deactivate selection -> returns to zero-overhead idle fast-path.
      controller.clearSelection();
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: textFinder, matching: find.byType(CompositedTransformTarget)),
        findsNothing,
      );
      expect(find.descendant(of: textFinder, matching: find.byType(CustomPaint)), findsNothing);
      expect(find.descendant(of: textFinder, matching: find.byType(Shortcuts)), findsNothing);

      controller.dispose();
    },
  );

  testWidgets(
    '1000-item ListView.builder sharing one ChatContextMenuGroupController keeps O(visible) memory',
    (WidgetTester tester) async {
      final ScrollController scrollController = ScrollController();
      final ChatContextMenuGroupController groupController = ChatContextMenuGroupController();

      await tester.pumpWidget(
        _TestApp(
          child: ListView.builder(
            controller: scrollController,
            itemCount: 1000,
            itemBuilder: (BuildContext context, int index) {
              return SizedBox(
                height: 60,
                child: ChatContextMenu(
                  tag: 'msg_$index',
                  groupController: groupController,
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Action for msg_$index'),
                  ],
                  child: Align(alignment: Alignment.centerLeft, child: Text('Row $index')),
                ),
              );
            },
          ),
        ),
      );

      // Only visible + cacheExtent items are mounted (far less than 1000).
      final int initialMounted = groupController.mountedTagCount;
      expect(initialMounted, greaterThan(0));
      expect(initialMounted, lessThan(40));
      expect(groupController.isMounted('msg_2'), isTrue);
      expect(groupController.isMounted('msg_900'), isFalse);

      // Programmatically open menu for msg_2 via single shared groupController.
      expect(groupController.showMenu('msg_2'), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Action for msg_2'), findsOneWidget);
      expect(groupController.activeTag, 'msg_2');

      // Dismiss active menu via groupController.
      groupController.hideActive();
      await tester.pumpAndSettle();
      expect(find.text('Action for msg_2'), findsNothing);
      expect(groupController.activeTag, isNull);

      // Scroll deep into list -> old items are reclaimed, mountedTagCount stays O(visible).
      scrollController.jumpTo(30000);
      await tester.pumpAndSettle();
      expect(groupController.isMounted('msg_2'), isFalse);
      expect(groupController.mountedTagCount, lessThan(40));

      scrollController.dispose();
      groupController.dispose();
    },
  );
}
