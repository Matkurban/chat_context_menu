import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _SubmenuAnimTestHost extends StatelessWidget {
  const _SubmenuAnimTestHost({this.theme, required this.child});

  final ChatContextMenuThemeData? theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget nav = Navigator(
      onGenerateRoute: (RouteSettings settings) {
        return PageRouteBuilder<void>(
          pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) => child,
        );
      },
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: theme == null ? nav : ChatContextMenuTheme(data: theme!, child: nav),
      ),
    );
  }
}

void main() {
  testWidgets(
    'submenu transition uses AnimatedSize + AnimatedSwitcher + Slide/Fade with zero ClipRect and directional sign inversion',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _SubmenuAnimTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              submenuMode: ChatContextMenuSubmenuMode.inline,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(
                  label: 'More',
                  subActions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Pin Message', onPressed: () {}),
                    ChatContextMenuAction(label: 'Translate', onPressed: () {}),
                  ],
                ),
              ],
              child: const SizedBox(width: 120, height: 40, child: Text('Open')),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(AnimatedSize), findsOneWidget);
      expect(find.byType(AnimatedSwitcher), findsOneWidget);
      expect(find.byType(ClipRect), findsNothing);

      // Navigate forward into submenu and inspect mid-animation state.
      await tester.tap(find.text('More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(ClipRect), findsNothing);
      expect(find.byType(SlideTransition), findsWidgets);
      expect(find.byType(FadeTransition), findsWidgets);

      final SlideTransition incomingForward = tester.widget<SlideTransition>(
        find.ancestor(of: find.text('Pin Message'), matching: find.byType(SlideTransition)).first,
      );
      expect(incomingForward.position.value.dx, greaterThan(0.0));

      await tester.pumpAndSettle();
      expect(find.text('Pin Message'), findsOneWidget);

      // Navigate back and verify reverse slide direction sign inversion.
      await tester.tap(find.text('Back · More'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final SlideTransition incomingBackward = tester.widget<SlideTransition>(
        find.ancestor(of: find.text('Copy'), matching: find.byType(SlideTransition)).first,
      );
      expect(incomingBackward.position.value.dx, lessThan(0.0));

      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    },
  );

  testWidgets('custom submenuTransitionBuilder works globally and respects single-point override', (
    WidgetTester tester,
  ) async {
    int themeBuilderCalls = 0;
    int widgetBuilderCalls = 0;

    final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light().copyWith(
      motionTheme: ChatContextMenuMotionThemeData(
        submenuTransitionBuilder:
            (
              BuildContext _,
              Animation<double> animation,
              bool isForward,
              bool isIncoming,
              Widget child,
            ) {
              themeBuilderCalls++;
              return FadeTransition(opacity: animation, child: child);
            },
      ),
    );

    await tester.pumpWidget(
      _SubmenuAnimTestHost(
        theme: theme,
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            panelLayout: ChatContextMenuPanelLayout.verticalList,
            submenuMode: ChatContextMenuSubmenuMode.inline,
            animationConfig: ChatContextMenuAnimationConfig(
              submenuTransitionBuilder:
                  (
                    BuildContext _,
                    Animation<double> animation,
                    bool isForward,
                    bool isIncoming,
                    Widget child,
                  ) {
                    widgetBuilderCalls++;
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
            actions: <ChatContextMenuAction>[
              ChatContextMenuAction(
                label: 'More',
                subActions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Nested', onPressed: () {}),
                ],
              ),
            ],
            child: const SizedBox(width: 100, height: 40, child: Text('CustomSub')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('CustomSub'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(widgetBuilderCalls, greaterThan(0));
    expect(themeBuilderCalls, equals(0));
  });

  testWidgets(
    'near-edge pinning keeps bottom-right vertical anchor menu zero-drift during submenu expansion',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _SubmenuAnimTestHost(
          child: Stack(
            children: <Widget>[
              Positioned(
                right: 24,
                bottom: 24,
                child: ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  submenuMode: ChatContextMenuSubmenuMode.inline,
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                    ChatContextMenuAction(
                      label: 'More',
                      subActions: <ChatContextMenuAction>[
                        ChatContextMenuAction(label: 'Forward to Group Chat', onPressed: () {}),
                        ChatContextMenuAction(label: 'Save to Favorites', onPressed: () {}),
                        ChatContextMenuAction(label: 'Translate Message', onPressed: () {}),
                        ChatContextMenuAction(label: 'Select Multiple', onPressed: () {}),
                        ChatContextMenuAction(label: 'Delete Forever', onPressed: () {}),
                      ],
                    ),
                  ],
                  child: const SizedBox(width: 100, height: 40, child: Text('BottomRightAnchor')),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('BottomRightAnchor'));
      await tester.pumpAndSettle();

      final Offset bottomRightBefore = tester.getBottomRight(find.byType(ChatContextMenuShell));

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 110));

      final Offset bottomRightMid = tester.getBottomRight(find.byType(ChatContextMenuShell));
      expect((bottomRightMid.dx - bottomRightBefore.dx).abs(), lessThan(0.01));
      expect((bottomRightMid.dy - bottomRightBefore.dy).abs(), lessThan(0.01));

      await tester.pumpAndSettle();

      final Offset bottomRightAfter = tester.getBottomRight(find.byType(ChatContextMenuShell));
      expect((bottomRightAfter.dx - bottomRightBefore.dx).abs(), lessThan(0.01));
      expect((bottomRightAfter.dy - bottomRightBefore.dy).abs(), lessThan(0.01));
    },
  );

  testWidgets(
    'near-edge pinning keeps right-side horizontal anchor menu right edge zero-drift during submenu expansion',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _SubmenuAnimTestHost(
          child: Stack(
            children: <Widget>[
              Positioned(
                right: 24,
                top: 200,
                child: ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  style: const ChatContextMenuStyle(axis: Axis.horizontal),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  submenuMode: ChatContextMenuSubmenuMode.inline,
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                    ChatContextMenuAction(
                      label: 'More',
                      subActions: <ChatContextMenuAction>[
                        ChatContextMenuAction(label: 'Forward to Group Chat', onPressed: () {}),
                        ChatContextMenuAction(label: 'Save to Favorites', onPressed: () {}),
                        ChatContextMenuAction(label: 'Translate Message', onPressed: () {}),
                        ChatContextMenuAction(label: 'Select Multiple', onPressed: () {}),
                      ],
                    ),
                  ],
                  child: const SizedBox(width: 100, height: 40, child: Text('RightSideAnchor')),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('RightSideAnchor'));
      await tester.pumpAndSettle();

      final double rightEdgeBefore = tester.getTopRight(find.byType(ChatContextMenuShell)).dx;

      await tester.tap(find.text('More'));
      await tester.pump(const Duration(milliseconds: 110));

      final double rightEdgeMid = tester.getTopRight(find.byType(ChatContextMenuShell)).dx;
      expect((rightEdgeMid - rightEdgeBefore).abs(), lessThan(0.01));

      await tester.pumpAndSettle();

      final double rightEdgeAfter = tester.getTopRight(find.byType(ChatContextMenuShell)).dx;
      expect((rightEdgeAfter - rightEdgeBefore).abs(), lessThan(0.01));
    },
  );

  testWidgets(
    'inline submenu shrinks immediately at 50ms when transitioning from taller parent to shorter submenu',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _SubmenuAnimTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              submenuMode: ChatContextMenuSubmenuMode.inline,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(
                  label: 'Forward',
                  subActions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Engineering', onPressed: () {}),
                    ChatContextMenuAction(label: 'Saved', onPressed: () {}),
                  ],
                ),
                ChatContextMenuAction(label: 'Pin', onPressed: () {}),
                ChatContextMenuAction(label: 'Delete', isDestructive: true, onPressed: () {}),
              ],
              child: const SizedBox(width: 120, height: 40, child: Text('ShrinkAnchor')),
            ),
          ),
        ),
      );

      await tester.tap(find.text('ShrinkAnchor'));
      await tester.pumpAndSettle();

      final double initialHeight = tester.getSize(find.byType(ChatContextMenuShell)).height;

      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final double midHeight = tester.getSize(find.byType(ChatContextMenuShell)).height;

      await tester.pumpAndSettle();
      final double finalHeight = tester.getSize(find.byType(ChatContextMenuShell)).height;

      expect(finalHeight, lessThan(initialHeight));
      expect(midHeight, lessThan(initialHeight));
      expect(midHeight, greaterThan(finalHeight));
    },
  );
}
