import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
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
  testWidgets('built-in panel supports verticalList submenu drill-down and back navigation', (
    WidgetTester tester,
  ) async {
    bool forwardToGroupTapped = false;

    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            panelLayout: ChatContextMenuPanelLayout.verticalList,
            submenuMode: ChatContextMenuSubmenuMode.inline,
            actions: <ChatContextMenuAction>[
              const ChatContextMenuAction(label: 'Reply'),
              ChatContextMenuAction(
                label: 'Forward',
                subActions: <ChatContextMenuAction>[
                  ChatContextMenuAction(
                    label: 'To Team Group',
                    onPressed: () => forwardToGroupTapped = true,
                  ),
                  const ChatContextMenuAction(label: 'To Saved Messages'),
                ],
              ),
              const ChatContextMenuAction(label: 'Delete', isDestructive: true),
            ],
            child: const SizedBox(
              width: 120,
              height: 44,
              child: Center(child: Text('Message Bubble')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Message Bubble'));
    await tester.pumpAndSettle();
    expect(find.text('Forward'), findsOneWidget);

    // Drill down into submenu.
    await tester.tap(find.text('Forward'));
    await tester.pumpAndSettle();
    expect(find.text('To Team Group'), findsOneWidget);
    expect(find.text('Back · Forward'), findsOneWidget);

    // Navigate back to top level.
    await tester.tap(find.text('Back · Forward'));
    await tester.pumpAndSettle();
    expect(find.text('Reply'), findsOneWidget);

    // Drill down again and invoke nested action.
    await tester.tap(find.text('Forward'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To Team Group'));
    await tester.pumpAndSettle();

    expect(forwardToGroupTapped, isTrue);
    expect(find.text('To Team Group'), findsNothing);
  });

  testWidgets('reactions bar fires reaction tap and more callback', (WidgetTester tester) async {
    String? tappedReaction;
    bool moreTapped = false;

    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            reactions: <ChatContextMenuReaction>[
              ChatContextMenuReaction(
                id: 'like',
                emoji: '👍',
                onTap: () => tappedReaction = 'like',
              ),
              ChatContextMenuReaction(
                id: 'heart',
                emoji: '❤️',
                isSelected: true,
                onTap: () => tappedReaction = 'heart',
              ),
            ],
            onMoreReactionsTap: () => moreTapped = true,
            actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Copy')],
            child: const SizedBox(
              width: 120,
              height: 44,
              child: Center(child: Text('React Target')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('React Target'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('👍'));
    await tester.pumpAndSettle();
    expect(tappedReaction, 'like');

    await tester.tap(find.text('React Target'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(CupertinoIcons.add));
    await tester.pumpAndSettle();
    expect(moreTapped, isTrue);
  });

  testWidgets('global coordinator enforces mutual exclusion between menus', (
    WidgetTester tester,
  ) async {
    final ChatContextMenuController controllerA = ChatContextMenuController();
    final ChatContextMenuController controllerB = ChatContextMenuController();

    await tester.pumpWidget(
      _TestApp(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            ChatContextMenu(
              controller: controllerA,
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Menu A')],
              child: const SizedBox(width: 80, height: 40, child: Text('Item A')),
            ),
            ChatContextMenu(
              controller: controllerB,
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Menu B')],
              child: const SizedBox(width: 80, height: 40, child: Text('Item B')),
            ),
          ],
        ),
      ),
    );

    expect(controllerA.show(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Menu A'), findsOneWidget);

    expect(controllerB.show(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Menu B'), findsOneWidget);
    expect(find.text('Menu A'), findsNothing);

    controllerA.dispose();
    controllerB.dispose();
  });

  testWidgets('Escape key dismisses panel menu', (WidgetTester tester) async {
    await tester.pumpWidget(
      _TestApp(
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(requestFocus: true),
            actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Keyboard Action')],
            child: const SizedBox(width: 120, height: 44, child: Center(child: Text('Key Target'))),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Key Target'));
    await tester.pumpAndSettle();
    expect(find.text('Keyboard Action'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Keyboard Action'), findsNothing);
  });

  testWidgets(
    'ChatContextMenuThemeData typography and icon size tokens propagate to all sub-widgets',
    (WidgetTester tester) async {
      final ChatContextMenuThemeData customTheme = ChatContextMenuThemeData.light().copyWith(
        defaultTextStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          decoration: TextDecoration.none,
        ),
        labelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
        ),
        badgeTextStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          decoration: TextDecoration.none,
        ),
        reactionEmojiStyle: const TextStyle(
          fontSize: 24,
          height: 1.2,
          decoration: TextDecoration.none,
        ),
        iconSize: 22.0,
        submenuIndicatorSize: 16.0,
        moreReactionIconSize: 20.0,
      );

      await tester.pumpWidget(
        _TestApp(
          child: ChatContextMenuTheme(
            data: customTheme,
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                reactions: const <ChatContextMenuReaction>[
                  ChatContextMenuReaction(id: 'fire', emoji: '🔥'),
                ],
                onMoreReactionsTap: () {},
                actions: const <ChatContextMenuAction>[
                  ChatContextMenuAction(
                    label: 'Themed Action',
                    icon: CupertinoIcons.doc_on_doc,
                    badge: 'HOT',
                    subActions: <ChatContextMenuAction>[ChatContextMenuAction(label: 'Sub Item')],
                  ),
                ],
                child: const SizedBox(
                  width: 140,
                  height: 44,
                  child: Center(child: Text('Theme Target')),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Theme Target'));
      await tester.pumpAndSettle();

      final Text labelWidget = tester.widget<Text>(find.text('Themed Action'));
      expect(labelWidget.style?.fontSize, 16);
      expect(labelWidget.style?.fontWeight, FontWeight.w700);

      final Text badgeWidget = tester.widget<Text>(find.text('HOT'));
      expect(badgeWidget.style?.fontSize, 11);
      expect(badgeWidget.style?.fontWeight, FontWeight.w800);

      final Text emojiWidget = tester.widget<Text>(find.text('🔥'));
      expect(emojiWidget.style?.fontSize, 24);

      final Icon actionIcon = tester.widget<Icon>(find.byIcon(CupertinoIcons.doc_on_doc));
      expect(actionIcon.size, 22.0);

      final Icon chevronIcon = tester.widget<Icon>(find.byIcon(CupertinoIcons.chevron_right));
      expect(chevronIcon.size, 16.0);

      final Icon moreIcon = tester.widget<Icon>(find.byIcon(CupertinoIcons.add));
      expect(moreIcon.size, 20.0);
    },
  );
}
