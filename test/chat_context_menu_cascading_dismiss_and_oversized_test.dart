import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestHost extends StatelessWidget {
  const _TestHost({
    super.key,
    this.size = const Size(800, 600),
    this.themeData,
    required this.child,
  });

  final Size size;
  final ChatContextMenuThemeData? themeData;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget content = Navigator(
      onGenerateRoute: (RouteSettings settings) {
        return PageRouteBuilder<void>(
          pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) => child,
        );
      },
    );
    if (themeData != null) {
      content = ChatContextMenuTheme(data: themeData!, child: content);
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: content,
      ),
    );
  }
}

void main() {
  group('Cascading submenu synchronized exit choreography', () {
    testWidgets(
      'barrier tap dismisses 2-level cascading submenus faster than cupertinoSheet root panel and blocks clicks during exit',
      (WidgetTester tester) async {
        int coldVaultTaps = 0;

        await tester.pumpWidget(
          _TestHost(
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                submenuMode: ChatContextMenuSubmenuMode.cascading,
                animationConfig: const ChatContextMenuAnimationConfig(
                  animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
                ),
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ChatContextMenuAction(
                    label: 'Forward',
                    subActions: <ChatContextMenuAction>[
                      ChatContextMenuAction(
                        label: 'Archive Targets',
                        subActions: <ChatContextMenuAction>[
                          ChatContextMenuAction(
                            label: 'Cold Vault',
                            onPressed: () => coldVaultTaps++,
                          ),
                        ],
                      ),
                      ChatContextMenuAction(label: 'Saved Messages', onPressed: () {}),
                    ],
                  ),
                ],
                child: const SizedBox(
                  width: 140,
                  height: 44,
                  child: Center(child: Text('CascadeDismissAnchor')),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('CascadeDismissAnchor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Forward'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Targets'));
        await tester.pumpAndSettle();

        expect(find.text('Cold Vault'), findsOneWidget);
        expect(find.byType(ChatContextMenuShell), findsNWidgets(3));

        // Tap outside barrier to trigger parent reverse (cupertinoSheet = 335ms).
        await tester.tapAt(const Offset(10, 10));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));

        // During exit, IgnorePointer must block clicks on exiting submenu items.
        if (find.text('Cold Vault').evaluate().isNotEmpty) {
          await tester.tap(find.text('Cold Vault'), warnIfMissed: false);
          await tester.pump();
        }
        expect(coldVaultTaps, 0);

        // At ~156ms (< 335ms parent reverse), both submenu levels are already gone while root remains.
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.text('Cold Vault'), findsNothing);
        expect(find.text('Archive Targets'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'deepest-first micro-stagger finishes level 2 before level 1 and both before root panel',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _TestHost(
            themeData: ChatContextMenuThemeData.light().copyWith(
              motionTheme: const ChatContextMenuMotionThemeData(
                cascadingSubmenuExitDuration: Duration(milliseconds: 80),
                cascadingSubmenuExitStagger: Duration(milliseconds: 60),
              ),
            ),
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                submenuMode: ChatContextMenuSubmenuMode.cascading,
                animationConfig: const ChatContextMenuAnimationConfig(
                  animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
                ),
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ChatContextMenuAction(
                    label: 'Forward',
                    subActions: <ChatContextMenuAction>[
                      ChatContextMenuAction(
                        label: 'Archive Targets',
                        subActions: <ChatContextMenuAction>[
                          ChatContextMenuAction(label: 'Cold Vault', onPressed: () {}),
                        ],
                      ),
                    ],
                  ),
                ],
                child: const SizedBox(
                  width: 140,
                  height: 44,
                  child: Center(child: Text('StaggerAnchor')),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('StaggerAnchor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Forward'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Targets'));
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pump();

        // At 40ms: level 2 is mid-fade (< 0.9) while level 1 stays at opacity 1.0 during its 60ms delay.
        await tester.pump(const Duration(milliseconds: 40));
        final FadeTransition level2Fade = tester.widget<FadeTransition>(
          find.ancestor(of: find.text('Cold Vault'), matching: find.byType(FadeTransition)).first,
        );
        final FadeTransition level1Fade = tester.widget<FadeTransition>(
          find
              .ancestor(of: find.text('Archive Targets'), matching: find.byType(FadeTransition))
              .first,
        );
        expect(level2Fade.opacity.value, lessThan(0.9));
        expect(level1Fade.opacity.value, equals(1.0));

        // At 90ms: level 2 (0ms delay + 80ms exit) is gone; level 1 (60ms delay + 80ms = 140ms) is still exiting.
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Cold Vault'), findsNothing);
        expect(find.text('Archive Targets'), findsOneWidget);
        expect(find.text('Copy'), findsOneWidget);

        // At 170ms: level 1 is now gone while root panel (335ms reverse) is still closing.
        await tester.pump(const Duration(milliseconds: 80));
        expect(find.text('Archive Targets'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'short scaleFade parent reverse (150ms) clamps longer theme submenu exit (240ms) so submenus finish before root',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _TestHost(
            themeData: ChatContextMenuThemeData.light().copyWith(
              motionTheme: const ChatContextMenuMotionThemeData(
                cascadingSubmenuExitDuration: Duration(milliseconds: 240),
                cascadingSubmenuExitStagger: Duration(milliseconds: 60),
              ),
            ),
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                submenuMode: ChatContextMenuSubmenuMode.cascading,
                animationConfig: const ChatContextMenuAnimationConfig(
                  animationStyle: ChatContextMenuAnimationStyle.scaleFade,
                  reverseDuration: Duration(milliseconds: 150),
                ),
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ChatContextMenuAction(
                    label: 'Forward',
                    subActions: <ChatContextMenuAction>[
                      ChatContextMenuAction(
                        label: 'Archive Targets',
                        subActions: <ChatContextMenuAction>[
                          ChatContextMenuAction(label: 'Cold Vault', onPressed: () {}),
                        ],
                      ),
                    ],
                  ),
                ],
                child: const SizedBox(
                  width: 140,
                  height: 44,
                  child: Center(child: Text('ClampedExitAnchor')),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('ClampedExitAnchor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Forward'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Targets'));
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pump();

        // Clamped total <= 0.85 * 150ms = 127.5ms; at 135ms both submenus are gone while root (150ms) remains.
        await tester.pump(const Duration(milliseconds: 135));
        expect(find.text('Cold Vault'), findsNothing);
        expect(find.text('Archive Targets'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ChatSelectableText cascading submenu exits cleanly ahead of or in sync with selection dismissal',
      (WidgetTester tester) async {
        final ChatSelectableTextController textController = ChatSelectableTextController();
        addTearDown(textController.dispose);

        await tester.pumpWidget(
          _TestHost(
            child: Center(
              child: ChatSelectableText(
                'Enterprise selectable text with cascading submenu actions.',
                controller: textController,
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                submenuMode: ChatContextMenuSubmenuMode.cascading,
                animationConfig: const ChatContextMenuAnimationConfig(
                  animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
                ),
                actionsBuilder: (BuildContext _, String _, VoidCallback _, VoidCallback _) =>
                    <ChatContextMenuAction>[
                      ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                      ChatContextMenuAction(
                        label: 'Share',
                        subActions: <ChatContextMenuAction>[
                          ChatContextMenuAction(label: 'Team Channel', onPressed: () {}),
                        ],
                      ),
                    ],
              ),
            ),
          ),
        );

        textController.selectAll();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();
        expect(find.text('Team Channel'), findsOneWidget);
        expect(find.byType(ChatContextMenuShell), findsNWidgets(2));

        // Tap outside barrier to dismiss selection + cascading submenu.
        await tester.tapAt(const Offset(10, 10));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.text('Team Channel'), findsNothing);

        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'leaf autoDismiss tap and sequential Escape keys unwind cascading submenus cleanly',
      (WidgetTester tester) async {
        int leafTaps = 0;

        await tester.pumpWidget(
          _TestHost(
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(requestFocus: true),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                submenuMode: ChatContextMenuSubmenuMode.cascading,
                animationConfig: const ChatContextMenuAnimationConfig(
                  animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
                ),
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ChatContextMenuAction(
                    label: 'Forward',
                    subActions: <ChatContextMenuAction>[
                      ChatContextMenuAction(
                        label: 'Archive Targets',
                        subActions: <ChatContextMenuAction>[
                          ChatContextMenuAction(
                            label: 'Cold Vault',
                            autoDismiss: true,
                            onPressed: () => leafTaps++,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                child: const SizedBox(
                  width: 140,
                  height: 44,
                  child: Center(child: Text('LeafAndEscapeAnchor')),
                ),
              ),
            ),
          ),
        );

        // Leaf tap with autoDismiss: true.
        await tester.tap(find.text('LeafAndEscapeAnchor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Forward'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Targets'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cold Vault'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 140));
        expect(leafTaps, 1);
        expect(find.text('Cold Vault'), findsNothing);
        expect(find.text('Archive Targets'), findsNothing);
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);

        // Sequential Escape closes deepest level first, then level 1, then root.
        await tester.tap(find.text('LeafAndEscapeAnchor'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Forward'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Targets'));
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNWidgets(3));

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Cold Vault'), findsNothing);
        expect(find.text('Archive Targets'), findsOneWidget);
        expect(find.byType(ChatContextMenuShell), findsNWidgets(2));

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Archive Targets'), findsNothing);
        expect(find.text('Copy'), findsOneWidget);
        expect(find.byType(ChatContextMenuShell), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Oversized bubble adaptive overlay and optional previewBuilder', () {
    testWidgets(
      '1600px bubble in 600px ListView stays within viewport bounds on programmatic show and tap, and dismisses on exposed bubble tap',
      (WidgetTester tester) async {
        final ChatContextMenuController controller = ChatContextMenuController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _TestHost(
            size: const Size(800, 600),
            child: ListView(
              children: <Widget>[
                ChatContextMenu(
                  controller: controller,
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  barrierStyle: const ChatContextMenuBarrierStyle(
                    barrierColor: Color(0x52000000),
                    excludeAnchorFromBarrier: true,
                    activeAnchorScale: 0.94,
                  ),
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                    ChatContextMenuAction(label: 'Delete', onPressed: () {}),
                  ],
                  child: const SizedBox(
                    width: 800,
                    height: 1600,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('OversizedBubbleBody'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        // 1. Programmatic show (no pointer coordinate).
        controller.show();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final Finder shellFinder = find.byType(ChatContextMenuShell);
        expect(shellFinder, findsOneWidget);
        final Rect shellRect = tester.getRect(shellFinder);
        expect(shellRect.top, greaterThanOrEqualTo(0.0));
        expect(shellRect.bottom, lessThanOrEqualTo(600.0));

        // Tapping the oversized bubble area outside the menu must dismiss (anti-deadlock).
        final Offset outsideMenuOnBubble = shellRect.top > 30
            ? const Offset(40, 12)
            : const Offset(40, 588);
        await tester.tapAt(outsideMenuOnBubble);
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);

        // 2. Pointer tap trigger.
        await tester.tapAt(const Offset(200, 260));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final Rect pointerShellRect = tester.getRect(shellFinder);
        expect(pointerShellRect.top, greaterThanOrEqualTo(0.0));
        expect(pointerShellRect.bottom, lessThanOrEqualTo(600.0));

        await tester.tapAt(
          pointerShellRect.top > 30 ? const Offset(40, 12) : const Offset(40, 588),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'short bubble with excludeAnchorFromBarrier keeps hole pass-through while oversized bubble activates previewBuilder',
      (WidgetTester tester) async {
        int shortPreviewCalls = 0;
        int shortInnerTaps = 0;
        int oversizedPreviewCalls = 0;

        // Part A: Short bubble should NOT call previewBuilder and should preserve cutout hole pass-through.
        await tester.pumpWidget(
          _TestHost(
            size: const Size(800, 600),
            child: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.chatDefault(),
                panelLayout: ChatContextMenuPanelLayout.verticalList,
                barrierStyle: const ChatContextMenuBarrierStyle(
                  barrierColor: Color(0x52000000),
                  excludeAnchorFromBarrier: true,
                ),
                previewBuilder: (BuildContext _) {
                  shortPreviewCalls++;
                  return const SizedBox(key: ValueKey<String>('short_preview'), height: 80);
                },
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                ],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => shortInnerTaps++,
                  child: const SizedBox(
                    width: 180,
                    height: 44,
                    child: Center(child: Text('ShortBubble')),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.longPress(find.text('ShortBubble'));
        await tester.pumpAndSettle();
        expect(shortPreviewCalls, 0);
        expect(find.text('Reply'), findsOneWidget);

        // Tapping the short bubble passes through the hole cutout instead of dismissing via barrier.
        await tester.tap(find.text('ShortBubble'));
        await tester.pumpAndSettle();
        expect(shortInnerTaps, 1);
        expect(find.text('Reply'), findsOneWidget);

        // Tapping outside barrier dismisses normally.
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.text('Reply'), findsNothing);

        // Part B: 1600px oversized bubble activates previewBuilder with height-capped scrollable preview.
        final ChatContextMenuController oversizedController = ChatContextMenuController();
        addTearDown(oversizedController.dispose);

        await tester.pumpWidget(
          _TestHost(
            key: const ValueKey<String>('oversized_preview_host'),
            size: const Size(800, 600),
            child: ListView(
              children: <Widget>[
                ChatContextMenu(
                  controller: oversizedController,
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  barrierStyle: const ChatContextMenuBarrierStyle(
                    barrierColor: Color(0x52000000),
                    excludeAnchorFromBarrier: true,
                  ),
                  previewBuilder: (BuildContext _) {
                    oversizedPreviewCalls++;
                    return const SizedBox(
                      key: ValueKey<String>('oversized_preview'),
                      width: 320,
                      height: 1200,
                      child: Align(alignment: Alignment.topLeft, child: Text('PreviewCardContent')),
                    );
                  },
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ],
                  child: const SizedBox(
                    width: 320,
                    height: 1600,
                    child: Text('OversizedSourceBubble'),
                  ),
                ),
              ],
            ),
          ),
        );

        oversizedController.show();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(oversizedPreviewCalls, greaterThanOrEqualTo(1));

        final Finder previewScrollFinder = find.ancestor(
          of: find.byKey(const ValueKey<String>('oversized_preview')),
          matching: find.byType(SingleChildScrollView),
        );
        expect(previewScrollFinder, findsOneWidget);

        final Rect previewViewportRect = tester.getRect(previewScrollFinder);
        expect(previewViewportRect.height, lessThan(600.0));
        expect(previewViewportRect.height, lessThanOrEqualTo(600.0 * 0.48 + 1));

        final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
        expect(menuRect.top, greaterThanOrEqualTo(0.0));
        expect(menuRect.bottom, lessThanOrEqualTo(600.0));

        // Tapping outside dismisses cleanly.
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(find.byType(ChatContextMenuShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Oversized ChatSelectableText viewport clipping and scroll sync', () {
    testWidgets(
      'selectAll on >1500px text keeps menu in viewport, repositions on scroll, and auto-hides offscreen',
      (WidgetTester tester) async {
        final ChatSelectableTextController textController = ChatSelectableTextController();
        final ScrollController scrollController = ScrollController();
        addTearDown(textController.dispose);
        addTearDown(scrollController.dispose);

        final String oversizedText = List<String>.generate(
          85,
          (int i) =>
              'Line ${i + 1}: Enterprise selectable text line for viewport clipping verification.',
        ).join('\n');

        await tester.pumpWidget(
          _TestHost(
            size: const Size(800, 600),
            child: ListView(
              controller: scrollController,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ChatSelectableText(
                    oversizedText,
                    controller: textController,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
                const SizedBox(height: 1400),
              ],
            ),
          ),
        );

        textController.selectAll();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final Finder shellFinder = find.byType(ChatContextMenuShell);
        expect(shellFinder, findsOneWidget);
        final Rect initialRect = tester.getRect(shellFinder);
        expect(initialRect.top, greaterThanOrEqualTo(0.0));
        expect(initialRect.bottom, lessThanOrEqualTo(600.0));

        // Scroll down 500px while selection remains active: menu stays inside [0, 600].
        scrollController.jumpTo(500);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(shellFinder, findsOneWidget);
        final Rect midScrollRect = tester.getRect(shellFinder);
        expect(midScrollRect.top, greaterThanOrEqualTo(0.0));
        expect(midScrollRect.bottom, lessThanOrEqualTo(600.0));

        // Scroll completely past the oversized selectable text: menu auto-hides.
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(shellFinder, findsNothing);
      },
    );
  });
}
