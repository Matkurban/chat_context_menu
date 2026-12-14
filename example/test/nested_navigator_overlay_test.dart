import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 桌面多栏滑动窗格壳组件。
///
/// Shell widget for a single pane in the sliding-window multi-pane harness.
class _PaneShell extends StatelessWidget {
  const _PaneShell({required this.child});

  static const double paneWidth = 400;
  static const double paneHeight = 600;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: paneWidth,
      height: paneHeight,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

/// 最小化桌面多栏嵌套 Navigator 测试宿主组件。
///
/// Minimal desktop sliding-window strip hosting a nested [Navigator] inside a translated, clipped pane.
class _SlidingPaneApp extends StatelessWidget {
  const _SlidingPaneApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: _PaneShell.paneWidth * 3,
            maxWidth: _PaneShell.paneWidth * 3,
            minHeight: _PaneShell.paneHeight,
            maxHeight: _PaneShell.paneHeight,
            child: Transform.translate(
              offset: const Offset(-_PaneShell.paneWidth, 0),
              child: Row(
                children: <Widget>[
                  const _PaneShell(child: ColoredBox(color: Colors.grey)),
                  _PaneShell(
                    child: Navigator(
                      onGenerateRoute: (RouteSettings settings) {
                        return MaterialPageRoute<void>(
                          settings: settings,
                          builder: (BuildContext _) => Center(child: child),
                        );
                      },
                    ),
                  ),
                  const _PaneShell(child: ColoredBox(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 嵌套菜单锚点包装组件。
///
/// Reusable menu anchor widget for nested navigator tests.
class _NestedMenuAnchor extends StatelessWidget {
  const _NestedMenuAnchor({
    required this.anchorKey,
    required this.useRootNavigator,
    this.excludeAnchorFromBarrier = false,
    this.onAnchorTap,
  });

  final Key anchorKey;
  final bool useRootNavigator;
  final bool excludeAnchorFromBarrier;
  final VoidCallback? onAnchorTap;

  @override
  Widget build(BuildContext context) {
    return ChatContextMenu(
      triggerConfig: ChatContextMenuTriggerConfig(
        useRootNavigator: useRootNavigator,
      ),
      barrierStyle: ChatContextMenuBarrierStyle(
        barrierColor: excludeAnchorFromBarrier
            ? Colors.black54
            : Colors.transparent,
        excludeAnchorFromBarrier: excludeAnchorFromBarrier,
      ),
      menuBuilder: (BuildContext context, VoidCallback hideMenu) {
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[Text('Copy')],
        );
      },
      child: GestureDetector(
        key: anchorKey,
        onTap: onAnchorTap,
        behavior: HitTestBehavior.opaque,
        child: const SizedBox(
          width: 120,
          height: 40,
          child: Center(child: Text('anchor')),
        ),
      ),
    );
  }
}

void main() {
  const Key anchorKey = Key('anchor');

  testWidgets(
    'useRootNavigator: menu aligns with anchor inside translated, clipped nested pane',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const _SlidingPaneApp(
          child: _NestedMenuAnchor(
            anchorKey: anchorKey,
            useRootNavigator: true,
          ),
        ),
      );

      final Rect anchorRect = tester.getRect(find.byKey(anchorKey));
      expect(anchorRect.center.dx, closeTo(200, 1));

      await tester.longPress(find.byKey(anchorKey));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);

      final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
      expect(menuRect.center.dx, closeTo(anchorRect.center.dx, 2));
      expect(menuRect.top, closeTo(anchorRect.bottom + 6, 2));
    },
  );

  testWidgets(
    'default nearest Navigator: menu still aligns with anchor (pane overlay coords)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const _SlidingPaneApp(
          child: _NestedMenuAnchor(
            anchorKey: anchorKey,
            useRootNavigator: false,
          ),
        ),
      );

      final Rect anchorRect = tester.getRect(find.byKey(anchorKey));

      await tester.longPress(find.byKey(anchorKey));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);

      final Rect menuRect = tester.getRect(find.byType(ChatContextMenuShell));
      expect(menuRect.center.dx, closeTo(anchorRect.center.dx, 2));
      expect(menuRect.top, closeTo(anchorRect.bottom + 6, 2));
    },
  );

  testWidgets(
    'hole barrier: anchor stays tappable and shaded taps dismiss across panes',
    (WidgetTester tester) async {
      int anchorTaps = 0;

      await tester.pumpWidget(
        _SlidingPaneApp(
          child: _NestedMenuAnchor(
            anchorKey: anchorKey,
            useRootNavigator: true,
            excludeAnchorFromBarrier: true,
            onAnchorTap: () => anchorTaps++,
          ),
        ),
      );

      await tester.longPress(find.byKey(anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);

      await tester.tap(find.byKey(anchorKey));
      await tester.pump();
      expect(anchorTaps, 1);
      expect(find.text('Copy'), findsOneWidget);

      await tester.tapAt(const Offset(700, 60));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
    },
  );

  testWidgets(
    'ChatSelectableText useRootOverlay: menu aligns with text inside nested pane',
    (WidgetTester tester) async {
      const Key textKey = Key('selectable');

      await tester.pumpWidget(
        _SlidingPaneApp(
          child: ChatSelectableText(
            'Select me please',
            key: textKey,
            selectionStyle: const ChatSelectableSelectionStyle(
              useRootOverlay: true,
            ),
            style: const TextStyle(fontSize: 16),
            menuStyle: const ChatContextMenuStyle(
              backgroundColor: Colors.white,
            ),
            menuBuilder:
                (
                  BuildContext context,
                  String selectedText,
                  VoidCallback hideMenu,
                  VoidCallback selectAll,
                ) {
                  return const Text('CopyItem');
                },
          ),
        ),
      );

      await tester.longPress(find.byKey(textKey));
      await tester.pumpAndSettle();

      expect(find.text('CopyItem'), findsOneWidget);

      final Rect textRect = tester.getRect(find.byKey(textKey));
      final Rect menuItemRect = tester.getRect(find.text('CopyItem'));

      expect(menuItemRect.center.dx, closeTo(textRect.center.dx, 30));
      expect(menuItemRect.bottom, lessThanOrEqualTo(textRect.top + 1));
      expect(menuItemRect.bottom, greaterThanOrEqualTo(textRect.top - 80));
    },
  );
}
