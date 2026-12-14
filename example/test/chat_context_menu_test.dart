import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 动画样式测试宿主组件。
///
/// Harness widget for animation style tests.
class _AnimationHarness extends StatelessWidget {
  const _AnimationHarness({
    this.style = ChatContextMenuAnimationStyle.scaleFade,
    this.axis = Axis.vertical,
    this.duration,
    this.transitionsBuilder,
  });

  final ChatContextMenuAnimationStyle style;
  final Axis axis;
  final Duration? duration;
  final ChatContextMenuTransitionBuilder? transitionsBuilder;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ChatContextMenu(
            style: ChatContextMenuStyle(axis: axis),
            animationConfig: ChatContextMenuAnimationConfig(
              animationStyle: style,
              duration: duration,
              transitionsBuilder: transitionsBuilder,
            ),
            menuBuilder: (BuildContext context, VoidCallback hideMenu) {
              return const Text('Copy');
            },
            child: const Text('Long press me'),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('ChatContextMenu builds and shows menu on long press', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatContextMenu(
              menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('Copy'),
                    const Text('Delete'),
                    const Icon(Icons.copy),
                    const Icon(Icons.delete),
                    ElevatedButton(
                      onPressed: hideMenu,
                      child: const Text('Close'),
                    ),
                  ],
                );
              },
              child: const Text('Long press me'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Long press me'), findsOneWidget);

    await tester.longPress(find.text('Long press me'));
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byIcon(Icons.copy), findsOneWidget);
    expect(find.byIcon(Icons.delete), findsOneWidget);
  });

  testWidgets(
    'Anchor stays tappable when barrier uses cutout (excludeAnchorFromBarrier)',
    (WidgetTester tester) async {
      const Key anchorKey = Key('anchor');
      int anchorTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: ChatContextMenu(
                  barrierStyle: const ChatContextMenuBarrierStyle(
                    barrierColor: Colors.black54,
                    excludeAnchorFromBarrier: true,
                  ),
                  menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text('Action'),
                        ElevatedButton(
                          onPressed: hideMenu,
                          child: const Text('Close'),
                        ),
                      ],
                    );
                  },
                  child: GestureDetector(
                    key: anchorKey,
                    onTap: () => anchorTaps++,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox(
                      width: 160,
                      height: 56,
                      child: Center(child: Text('anchor')),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.longPress(find.byKey(anchorKey));
      await tester.pumpAndSettle();

      expect(find.text('Action'), findsOneWidget);

      await tester.tap(find.byKey(anchorKey));
      await tester.pump();

      expect(anchorTaps, 1);
    },
  );

  testWidgets('hideMenu from ChatContextMenu.builder closes menu when open', (
    WidgetTester tester,
  ) async {
    VoidCallback? hideMenuFromAnchor;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatContextMenu.builder(
              menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                return const Text('Menu open');
              },
              anchorBuilder:
                  (
                    BuildContext context,
                    VoidCallback showMenu,
                    VoidCallback hideMenu,
                  ) {
                    hideMenuFromAnchor = hideMenu;
                    return GestureDetector(
                      onLongPress: showMenu,
                      child: const Text('Open menu'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    hideMenuFromAnchor!();
    await tester.pumpAndSettle();
    expect(find.text('Menu open'), findsNothing);

    await tester.longPress(find.text('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Menu open'), findsOneWidget);

    hideMenuFromAnchor!();
    await tester.pumpAndSettle();
    expect(find.text('Menu open'), findsNothing);
  });

  testWidgets('Tapping shaded area closes menu when barrier has cutout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatContextMenu(
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Colors.black54,
                excludeAnchorFromBarrier: true,
                barrierAnchorBorderRadius: BorderRadius.all(
                  Radius.circular(12),
                ),
              ),
              menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[Text('Copy scrim dismiss')],
                );
              },
              child: const Text('Hold me'),
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Hold me'));
    await tester.pumpAndSettle();
    expect(find.text('Copy scrim dismiss'), findsOneWidget);

    await tester.tapAt(const Offset(40, 40));
    await tester.pumpAndSettle();

    expect(find.text('Copy scrim dismiss'), findsNothing);
  });

  group('ChatContextMenuAnimationStyle', () {
    test(
      'scaleFade defaults to 150ms, cupertinoSheet to 335ms, none to 0ms',
      () {
        expect(
          ChatContextMenuAnimationStyle.scaleFade.resolveDuration(null),
          const Duration(milliseconds: 150),
        );
        expect(
          ChatContextMenuAnimationStyle.cupertinoSheet.resolveDuration(null),
          const Duration(milliseconds: 335),
        );
        expect(
          ChatContextMenuAnimationStyle.none.resolveDuration(null),
          Duration.zero,
        );
        expect(
          ChatContextMenuAnimationStyle.cupertinoSheet.resolveDuration(
            const Duration(milliseconds: 400),
          ),
          const Duration(milliseconds: 400),
        );
      },
    );

    testWidgets('scaleFade shows menu with 150ms transitionDuration', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _AnimationHarness());

      await tester.longPress(find.text('Long press me'));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.text('Copy')))!.transitionDuration,
        const Duration(milliseconds: 150),
      );
    });

    testWidgets(
      'cupertinoSheet uses 335ms and works for vertical & horizontal',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const _AnimationHarness(
            style: ChatContextMenuAnimationStyle.cupertinoSheet,
          ),
        );

        await tester.longPress(find.text('Long press me'));
        await tester.pumpAndSettle();

        expect(find.text('Copy'), findsOneWidget);
        expect(
          ModalRoute.of(tester.element(find.text('Copy')))!.transitionDuration,
          const Duration(milliseconds: 335),
        );

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          const _AnimationHarness(
            style: ChatContextMenuAnimationStyle.cupertinoSheet,
            axis: Axis.horizontal,
          ),
        );
        await tester.longPress(find.text('Long press me'));
        await tester.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
      },
    );

    testWidgets('transitionsBuilder overrides built-in animation style', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _AnimationHarness(
          style: ChatContextMenuAnimationStyle.cupertinoSheet,
          transitionsBuilder:
              (
                BuildContext context,
                Animation<double> animation,
                Animation<double> secondary,
                Offset center,
                Alignment alignment,
                Widget child,
              ) {
                return FadeTransition(
                  key: const Key('custom-transition'),
                  opacity: animation,
                  child: child,
                );
              },
        ),
      );

      await tester.longPress(find.text('Long press me'));
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);
      expect(find.byKey(const Key('custom-transition')), findsOneWidget);
    });

    testWidgets('explicit duration overrides style default', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const _AnimationHarness(
          style: ChatContextMenuAnimationStyle.cupertinoSheet,
          duration: Duration(milliseconds: 400),
        ),
      );

      await tester.longPress(find.text('Long press me'));
      await tester.pumpAndSettle();

      expect(
        ModalRoute.of(tester.element(find.text('Copy')))!.transitionDuration,
        const Duration(milliseconds: 400),
      );
    });
  });

  group('ChatContextMenuPositionMode.pointer', () {
    testWidgets('vertical menu anchors at pointer click position', (
      WidgetTester tester,
    ) async {
      const Key anchorKey = Key('pointer-vertical-anchor');
      const double spacing = 6.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                style: const ChatContextMenuStyle(
                  positionMode: ChatContextMenuPositionMode.pointer,
                  axis: Axis.vertical,
                  spacing: spacing,
                ),
                menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                  return const SizedBox(
                    width: 80,
                    height: 32,
                    child: Text('Copy'),
                  );
                },
                child: const SizedBox(key: anchorKey, width: 300, height: 160),
              ),
            ),
          ),
        ),
      );

      final Rect anchorRect = tester.getRect(find.byKey(anchorKey));
      final Offset tapPoint = anchorRect.topLeft + const Offset(40, 30);

      await tester.tapAt(tapPoint);
      await tester.pumpAndSettle();

      final Finder shellFinder = find.byType(ChatContextMenuShell);
      expect(shellFinder, findsOneWidget);

      final Rect menuRect = tester.getRect(shellFinder);
      expect(menuRect.top, closeTo(tapPoint.dy + 0.5 + spacing, 2.0));
      expect(menuRect.top, lessThan(anchorRect.bottom));
    });

    testWidgets('horizontal menu anchors at pointer click position', (
      WidgetTester tester,
    ) async {
      const Key anchorKey = Key('pointer-horizontal-anchor');
      const double spacing = 6.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ChatContextMenu(
                triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                style: const ChatContextMenuStyle(
                  positionMode: ChatContextMenuPositionMode.pointer,
                  axis: Axis.horizontal,
                  spacing: spacing,
                ),
                menuBuilder: (BuildContext context, VoidCallback hideMenu) {
                  return const SizedBox(
                    width: 80,
                    height: 40,
                    child: Text('Copy'),
                  );
                },
                child: const SizedBox(key: anchorKey, width: 300, height: 160),
              ),
            ),
          ),
        ),
      );

      final Rect anchorRect = tester.getRect(find.byKey(anchorKey));
      final Offset tapPoint = anchorRect.topLeft + const Offset(50, 40);

      await tester.tapAt(tapPoint);
      await tester.pumpAndSettle();

      final Finder shellFinder = find.byType(ChatContextMenuShell);
      expect(shellFinder, findsOneWidget);

      final Rect menuRect = tester.getRect(shellFinder);
      expect(menuRect.left, closeTo(tapPoint.dx + 0.5 + spacing, 2.0));
      expect(menuRect.left, lessThan(anchorRect.right));
    });
  });
}
