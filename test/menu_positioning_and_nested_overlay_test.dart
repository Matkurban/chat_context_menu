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
  testWidgets('outside vertical & horizontal modes clamp menu within viewport bounds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              style: const ChatContextMenuStyle(
                axis: Axis.vertical,
                positionMode: ChatContextMenuPositionMode.outside,
                horizontalMargin: 12,
              ),
              actions: const <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Corner Action 1'),
                ChatContextMenuAction(label: 'Corner Action 2'),
              ],
              child: const SizedBox(
                width: 90,
                height: 40,
                child: Center(child: Text('Corner Anchor')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Corner Anchor'));
    await tester.pumpAndSettle();

    final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
    expect(menuRect.left, greaterThanOrEqualTo(12));
    expect(menuRect.right, lessThanOrEqualTo(800 - 12));
    expect(menuRect.top, greaterThanOrEqualTo(0));
    expect(menuRect.bottom, lessThanOrEqualTo(600));
  });

  testWidgets('pointer mode anchors menu near tap point in horizontal axis', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            style: const ChatContextMenuStyle(
              axis: Axis.horizontal,
              positionMode: ChatContextMenuPositionMode.pointer,
            ),
            actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Pointer Action')],
            child: const SizedBox(
              width: 320,
              height: 180,
              child: Center(child: Text('Large Canvas')),
            ),
          ),
        ),
      ),
    );

    await tester.tapAt(const Offset(350, 280));
    await tester.pumpAndSettle();

    expect(find.text('Pointer Action'), findsOneWidget);
    final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
    expect(menuRect.left, greaterThan(340));
  });

  testWidgets(
    'excludeAnchorFromBarrier allows tapping anchor through cutout while tapping outside dismisses',
    (WidgetTester tester) async {
      int anchorTapCount = 0;
      final ChatContextMenuController controller = ChatContextMenuController();

      await tester.pumpWidget(
        _TestApp(
          child: Center(
            child: ChatContextMenu(
              controller: controller,
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x66000000),
                excludeAnchorFromBarrier: true,
                barrierAnchorBorderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Cutout Menu')],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => anchorTapCount++,
                child: const SizedBox(
                  width: 140,
                  height: 50,
                  child: Center(child: Text('Hole Anchor')),
                ),
              ),
            ),
          ),
        ),
      );

      expect(controller.show(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Cutout Menu'), findsOneWidget);

      // Tap inside cutout hole -> hits anchor and keeps menu open.
      await tester.tap(find.text('Hole Anchor'));
      await tester.pumpAndSettle();
      expect(anchorTapCount, 1);
      expect(find.text('Cutout Menu'), findsOneWidget);

      // Tap outside cutout -> dismisses menu.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Cutout Menu'), findsNothing);

      controller.dispose();
    },
  );

  testWidgets('nested Navigator with useRootNavigator positions menu aligned to anchor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: Row(
          children: <Widget>[
            const SizedBox(width: 260, child: Center(child: Text('Sidebar'))),
            Expanded(
              child: ClipRect(
                child: Navigator(
                  onGenerateRoute: (RouteSettings settings) {
                    return PageRouteBuilder<void>(
                      settings: settings,
                      pageBuilder: (BuildContext ctx, Animation<double> a, Animation<double> b) {
                        return Center(
                          child: ChatContextMenu(
                            triggerConfig: const ChatContextMenuTriggerConfig.tap(
                              useRootNavigator: true,
                            ),
                            actions: const <ChatContextMenuAction>[
                              ChatContextMenuAction(label: 'Root Nav Menu'),
                            ],
                            child: const SizedBox(
                              width: 140,
                              height: 44,
                              child: Center(child: Text('Pane Anchor')),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final Rect anchorRect = tester.getRect(find.text('Pane Anchor'));
    await tester.tap(find.text('Pane Anchor'));
    await tester.pumpAndSettle();

    expect(find.text('Root Nav Menu'), findsOneWidget);
    final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
    // Menu horizontal center should be close to the anchor in the right pane (> 260).
    expect(menuRect.center.dx, closeTo(anchorRect.center.dx, 80));
  });
}
