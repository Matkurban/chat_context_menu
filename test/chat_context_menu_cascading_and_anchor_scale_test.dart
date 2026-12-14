import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _CascadingTestHost extends StatelessWidget {
  const _CascadingTestHost({this.size = const Size(800, 600), required this.child});

  final Size size;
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
        data: MediaQueryData(size: size),
        child: nav,
      ),
    );
  }
}

class _StatefulAnchorBox extends StatefulWidget {
  const _StatefulAnchorBox({required this.onInitState});

  final VoidCallback onInitState;

  @override
  State<_StatefulAnchorBox> createState() => _StatefulAnchorBoxState();
}

class _StatefulAnchorBoxState extends State<_StatefulAnchorBox> {
  @override
  void initState() {
    super.initState();
    widget.onInitState();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 160, height: 50, child: Center(child: Text('StatefulAnchor')));
  }
}

class _AdaptiveSubmenuCase extends StatelessWidget {
  const _AdaptiveSubmenuCase({required this.viewportSize});

  final Size viewportSize;

  @override
  Widget build(BuildContext context) {
    return _CascadingTestHost(
      size: viewportSize,
      child: Center(
        child: ChatContextMenu(
          triggerConfig: const ChatContextMenuTriggerConfig.tap(),
          panelLayout: ChatContextMenuPanelLayout.verticalList,
          actions: <ChatContextMenuAction>[
            ChatContextMenuAction(label: 'Copy', onPressed: () {}),
            ChatContextMenuAction(
              label: 'Forward',
              subActions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Engineering Team', onPressed: () {}),
              ],
            ),
          ],
          child: const SizedBox(width: 120, height: 40, child: Text('AdaptiveAnchor')),
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'render-layer activeAnchorScale preserves child State, avoids AnimatedScale, scales smoothly, and restores 1.0',
    (WidgetTester tester) async {
      int initStateCount = 0;

      await tester.pumpWidget(
        _CascadingTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x52000000),
                excludeAnchorFromBarrier: true,
                barrierAnchorBorderRadius: BorderRadius.all(Radius.circular(14)),
                activeAnchorScale: 0.94,
              ),
              actions: const <ChatContextMenuAction>[ChatContextMenuAction(label: 'Copy')],
              child: _StatefulAnchorBox(onInitState: () => initStateCount++),
            ),
          ),
        ),
      );

      expect(initStateCount, equals(1));
      expect(find.byType(AnimatedScale), findsNothing);

      final RenderBox anchorBox = tester.renderObject<RenderBox>(find.byType(_StatefulAnchorBox));
      final Matrix4 beforeTransform = anchorBox.getTransformTo(null);
      expect(beforeTransform.storage[0], closeTo(1.0, 0.001));
      expect(beforeTransform.storage[5], closeTo(1.0, 0.001));

      await tester.tap(find.text('StatefulAnchor'));
      await tester.pumpAndSettle();

      expect(initStateCount, equals(1));
      expect(find.byType(AnimatedScale), findsNothing);
      expect(find.text('Copy'), findsOneWidget);

      final Matrix4 scaledTransform = anchorBox.getTransformTo(null);
      expect(scaledTransform.storage[0], closeTo(0.94, 0.01));
      expect(scaledTransform.storage[5], closeTo(0.94, 0.01));

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(initStateCount, equals(1));
      expect(find.text('Copy'), findsNothing);
      final Matrix4 restoredTransform = anchorBox.getTransformTo(null);
      expect(restoredTransform.storage[0], closeTo(1.0, 0.001));
      expect(restoredTransform.storage[5], closeTo(1.0, 0.001));
    },
  );

  testWidgets(
    'cascading mode keeps parent menu visible with two shells, zero Back button, and zero ClipRect',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _CascadingTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              submenuMode: ChatContextMenuSubmenuMode.cascading,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(
                  label: 'Forward',
                  subActions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Engineering Team', onPressed: () {}),
                    ChatContextMenuAction(label: 'Saved Messages', onPressed: () {}),
                  ],
                ),
              ],
              child: const SizedBox(width: 120, height: 40, child: Text('CascadeAnchor')),
            ),
          ),
        ),
      );

      await tester.tap(find.text('CascadeAnchor'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatContextMenuShell), findsOneWidget);

      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Engineering Team'), findsOneWidget);
      expect(find.byType(ChatContextMenuShell), findsNWidgets(2));
      expect(find.textContaining('Back ·'), findsNothing);
      expect(find.byType(ClipRect), findsNothing);
    },
  );

  testWidgets(
    'cascading mode supports 3-level nesting, sequential Escape closing, and barrier tap closing all',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _CascadingTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(requestFocus: true),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              submenuMode: ChatContextMenuSubmenuMode.cascading,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(
                  label: 'Forward',
                  subActions: <ChatContextMenuAction>[
                    ChatContextMenuAction(
                      label: 'Engineering Team',
                      subActions: <ChatContextMenuAction>[
                        ChatContextMenuAction(label: 'Frontend Guild', onPressed: () {}),
                        ChatContextMenuAction(label: 'Core Infra', onPressed: () {}),
                      ],
                    ),
                    ChatContextMenuAction(label: 'Saved Messages', onPressed: () {}),
                  ],
                ),
              ],
              child: const SizedBox(width: 120, height: 40, child: Text('NestAnchor')),
            ),
          ),
        ),
      );

      await tester.tap(find.text('NestAnchor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engineering Team'));
      await tester.pumpAndSettle();

      expect(find.text('Frontend Guild'), findsOneWidget);
      expect(find.byType(ChatContextMenuShell), findsNWidgets(3));

      // First Escape closes Level 2 only.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Frontend Guild'), findsNothing);
      expect(find.text('Engineering Team'), findsOneWidget);
      expect(find.byType(ChatContextMenuShell), findsNWidgets(2));

      // Second Escape closes Level 1 only.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Engineering Team'), findsNothing);
      expect(find.text('Forward'), findsOneWidget);
      expect(find.byType(ChatContextMenuShell), findsOneWidget);

      // Re-open 3 levels and tap barrier to close all at once.
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engineering Team'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatContextMenuShell), findsNWidgets(3));

      await tester.tapAt(const Offset(6, 6));
      await tester.pumpAndSettle();
      expect(find.byType(ChatContextMenuShell), findsNothing);
    },
  );

  testWidgets(
    'cascading mode opens submenu on desktop mouse hover and closes on hovering sibling leaf action',
    (WidgetTester tester) async {
      final TestGesture mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await tester.pumpWidget(
        _CascadingTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              submenuMode: ChatContextMenuSubmenuMode.cascading,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(
                  label: 'Forward',
                  subActions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Engineering Team', onPressed: () {}),
                  ],
                ),
              ],
              child: const SizedBox(width: 120, height: 40, child: Text('HoverAnchor')),
            ),
          ),
        ),
      );

      await tester.tap(find.text('HoverAnchor'));
      await tester.pumpAndSettle();

      await mouse.moveTo(tester.getCenter(find.text('Forward')));
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();

      expect(find.text('Engineering Team'), findsOneWidget);
      expect(find.byType(ChatContextMenuShell), findsNWidgets(2));

      await mouse.moveTo(tester.getCenter(find.text('Copy')));
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pumpAndSettle();

      expect(find.text('Engineering Team'), findsNothing);
      expect(find.byType(ChatContextMenuShell), findsOneWidget);
    },
  );

  testWidgets(
    'cascading submenu flips to the left side when parent menu sits near the right viewport edge',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _CascadingTestHost(
          child: Stack(
            children: <Widget>[
              Positioned(
                right: 16,
                top: 120,
                child: ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  submenuMode: ChatContextMenuSubmenuMode.cascading,
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                    ChatContextMenuAction(
                      label: 'Forward',
                      subActions: <ChatContextMenuAction>[
                        ChatContextMenuAction(label: 'Engineering Team', onPressed: () {}),
                        ChatContextMenuAction(label: 'Saved Messages', onPressed: () {}),
                      ],
                    ),
                  ],
                  child: const SizedBox(width: 120, height: 40, child: Text('RightEdgeAnchor')),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('RightEdgeAnchor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      final Finder parentShellFinder = find.ancestor(
        of: find.text('Forward'),
        matching: find.byType(ChatContextMenuShell),
      );
      final Finder subShellFinder = find.ancestor(
        of: find.text('Engineering Team'),
        matching: find.byType(ChatContextMenuShell),
      );

      final Rect parentRect = tester.getRect(parentShellFinder.first);
      final Rect subRect = tester.getRect(subShellFinder.first);

      expect(subRect.right, lessThanOrEqualTo(parentRect.left + 0.01));
      expect(subRect.left, greaterThanOrEqualTo(0.0));
    },
  );

  testWidgets(
    'adaptive submenuMode selects cascading on 800x600 desktop and inline on 390x844 mobile',
    (WidgetTester tester) async {
      // Desktop 800x600 -> cascading
      await tester.pumpWidget(const _AdaptiveSubmenuCase(viewportSize: Size(800, 600)));
      await tester.tap(find.text('AdaptiveAnchor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatContextMenuShell), findsNWidgets(2));
      expect(find.textContaining('Back ·'), findsNothing);

      // Dismiss and switch to mobile 390x844 -> inline
      await tester.tapAt(const Offset(6, 6));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const _AdaptiveSubmenuCase(viewportSize: Size(390, 844)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AdaptiveAnchor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatContextMenuShell), findsOneWidget);
      expect(find.text('Back · Forward'), findsOneWidget);
    },
  );

  testWidgets(
    'resizing adaptive viewport from desktop to mobile while cascading submenu is open closes safely without build-phase setState',
    (WidgetTester tester) async {
      final ValueNotifier<Size> viewportSize = ValueNotifier<Size>(const Size(800, 600));
      addTearDown(viewportSize.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<Size>(
          valueListenable: viewportSize,
          builder: (BuildContext _, Size size, Widget? child) {
            return Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: MediaQueryData(size: size),
                child: child!,
              ),
            );
          },
          child: Navigator(
            onGenerateRoute: (RouteSettings settings) {
              return PageRouteBuilder<void>(
                pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) {
                  return Center(
                    child: ChatContextMenu(
                      triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                      panelLayout: ChatContextMenuPanelLayout.verticalList,
                      actions: <ChatContextMenuAction>[
                        ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                        ChatContextMenuAction(
                          label: 'Forward',
                          subActions: <ChatContextMenuAction>[
                            ChatContextMenuAction(label: 'Engineering Team', onPressed: () {}),
                          ],
                        ),
                      ],
                      child: const SizedBox(
                        width: 120,
                        height: 40,
                        child: Text('LiveResizeAnchor'),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('LiveResizeAnchor'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatContextMenuShell), findsNWidgets(2));
      expect(find.text('Engineering Team'), findsOneWidget);

      // Narrow viewport across adaptive breakpoint while menu & cascading submenu stay open.
      viewportSize.value = const Size(420, 600);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ChatContextMenuShell), findsOneWidget);
      expect(find.text('Engineering Team'), findsNothing);

      // Tapping parent action again now drills down inline.
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatContextMenuShell), findsOneWidget);
      expect(find.text('Back · Forward'), findsOneWidget);
      expect(find.text('Engineering Team'), findsOneWidget);
    },
  );
}
