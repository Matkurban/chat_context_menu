import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/gestures.dart';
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
    'enableTap menuFirst wrapping interactive button opens menu without firing child onTap',
    (WidgetTester tester) async {
      int childTapCount = 0;

      await tester.pumpWidget(
        _TestApp(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Menu Action A')],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => childTapCount++,
                child: const SizedBox(
                  width: 80,
                  height: 44,
                  child: Center(child: Text('More Button')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('More Button'));
      await tester.pumpAndSettle();

      expect(find.text('Menu Action A'), findsOneWidget);
      expect(childTapCount, 0);
    },
  );

  testWidgets(
    'chatDefault passes single tap to inner button while long-press and right-click open menu',
    (WidgetTester tester) async {
      int innerButtonTaps = 0;

      await tester.pumpWidget(
        _TestApp(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.chatDefault(),
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Bubble Reply')],
              child: Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFFE5E7EB),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => innerButtonTaps++,
                  child: const SizedBox(
                    width: 100,
                    height: 40,
                    child: Center(child: Text('Play Voice')),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // 1. Short tap reaches inner button without opening menu.
      await tester.tap(find.text('Play Voice'));
      await tester.pumpAndSettle();
      expect(innerButtonTaps, 1);
      expect(find.text('Bubble Reply'), findsNothing);

      // 2. Long press opens menu and does NOT increment innerButtonTaps.
      await tester.longPress(find.text('Play Voice'));
      await tester.pumpAndSettle();
      expect(find.text('Bubble Reply'), findsOneWidget);
      expect(innerButtonTaps, 1);

      // Dismiss menu.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Bubble Reply'), findsNothing);

      // 3. Secondary click opens menu and does NOT increment innerButtonTaps.
      await tester.tap(find.text('Play Voice'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Bubble Reply'), findsOneWidget);
      expect(innerButtonTaps, 1);
    },
  );

  testWidgets('childFirst lets child long-press win over outer menu trigger', (
    WidgetTester tester,
  ) async {
    int childLongPressCount = 0;

    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.chatDefault(
              childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
            ),
            actions: const <ChatContextMenuAction>[
              ChatContextMenuAction(label: 'Outer Menu Action'),
            ],
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: () => childLongPressCount++,
              child: const SizedBox(
                width: 140,
                height: 48,
                child: Center(child: Text('Child LongPress')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Child LongPress'));
    await tester.pumpAndSettle();

    expect(childLongPressCount, 1);
    expect(find.text('Outer Menu Action'), findsNothing);
  });

  testWidgets('nested ChatContextMenu yields outer trigger to innermost menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Outer Menu')],
            child: Container(
              width: 240,
              height: 120,
              color: const Color(0xFFE2E8F0),
              alignment: Alignment.center,
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Inner Menu')],
                child: const SizedBox(
                  width: 100,
                  height: 44,
                  child: Center(child: Text('Inner Target')),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Inner Target'));
    await tester.pumpAndSettle();

    expect(find.text('Inner Menu'), findsOneWidget);
    expect(find.text('Outer Menu'), findsNothing);
  });
}
