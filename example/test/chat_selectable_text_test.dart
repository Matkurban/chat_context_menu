import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 菜单操作项测试组件。
///
/// Reusable menu action tile for selectable text tests.
class _MenuActionTile extends StatelessWidget {
  const _MenuActionTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.circle_outlined, size: 20),
            Text(label),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets('ChatSelectableText menu stays within screen horizontal bounds', (
    WidgetTester tester,
  ) async {
    const double horizontalMargin = 10.0;
    const String text = 'And the custom menu looks great too!';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ChatSelectableText(
                  text,
                  menuStyle: const ChatContextMenuStyle(
                    horizontalMargin: horizontalMargin,
                  ),
                  menuBuilder:
                      (
                        BuildContext context,
                        String selectedText,
                        VoidCallback hideMenu,
                        VoidCallback selectAll,
                      ) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _MenuActionTile(label: 'Copy', onTap: hideMenu),
                            _MenuActionTile(
                              label: 'Select All',
                              onTap: selectAll,
                            ),
                            _MenuActionTile(label: 'Search', onTap: hideMenu),
                            _MenuActionTile(label: 'Share', onTap: hideMenu),
                          ],
                        );
                      },
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.byType(ChatSelectableText));
    await tester.pumpAndSettle();

    expect(find.text('Share'), findsOneWidget);

    final Finder shellFinder = find.byType(ChatContextMenuShell);
    expect(shellFinder, findsOneWidget);

    final Rect menuRect = tester.getRect(shellFinder);
    final double screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;

    expect(menuRect.left, greaterThanOrEqualTo(horizontalMargin - 1));
    expect(
      menuRect.right,
      lessThanOrEqualTo(screenWidth - horizontalMargin + 1),
    );
  });

  testWidgets('cupertinoSheet opens selection menu cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatSelectableText(
              'Select this text to open the menu.',
              animationConfig: const ChatContextMenuAnimationConfig(
                animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
              ),
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.byType(ChatSelectableText));
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
    expect(find.byType(ChatContextMenuShell), findsOneWidget);
  });

  testWidgets('right click activates selection and shows the menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatSelectableText(
              'Right click to open the menu.',
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    await tester.tap(
      find.byType(ChatSelectableText),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('axis horizontal places the menu beside the selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.centerLeft,
            child: ChatSelectableText(
              'Short',
              menuStyle: const ChatContextMenuStyle(
                axis: Axis.horizontal,
                spacing: 0.0,
              ),
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.byType(ChatSelectableText));
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);

    final Rect textRect = tester.getRect(find.byType(ChatSelectableText));
    final Rect menuRect = tester.getRect(find.text('Copy'));

    expect(menuRect.left, greaterThan(textRect.right));
    expect(
      menuRect.center.dy,
      moreOrLessEquals(textRect.center.dy, epsilon: 30),
    );
  });

  testWidgets('mouse drag selects text and shows the menu on release', (
    WidgetTester tester,
  ) async {
    String lastSelection = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatSelectableText(
              'Drag with the mouse to select this text.',
              onSelectionChanged: (String text) => lastSelection = text,
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    final Offset topLeft = tester.getTopLeft(find.byType(ChatSelectableText));
    final TestGesture gesture = await tester.startGesture(
      topLeft + const Offset(2, 8),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(50, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('Copy'), findsOneWidget);
    expect(lastSelection, isNotEmpty);
    expect(lastSelection, startsWith('Drag with'));
  });

  testWidgets('double click selects the word under the pointer', (
    WidgetTester tester,
  ) async {
    String lastSelection = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatSelectableText(
              'Hello world',
              onSelectionChanged: (String text) => lastSelection = text,
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    final Offset firstChar =
        tester.getTopLeft(find.byType(ChatSelectableText)) + const Offset(2, 8);
    await tester.tapAt(firstChar);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(firstChar);
    await tester.pumpAndSettle();

    expect(lastSelection, 'Hello');
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('triple click selects the whole paragraph', (
    WidgetTester tester,
  ) async {
    String lastSelection = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ChatSelectableText(
              'First paragraph line\nSecond paragraph line',
              onSelectionChanged: (String text) => lastSelection = text,
              menuBuilder:
                  (
                    BuildContext context,
                    String selectedText,
                    VoidCallback hideMenu,
                    VoidCallback selectAll,
                  ) {
                    return TextButton(
                      onPressed: hideMenu,
                      child: const Text('Copy'),
                    );
                  },
            ),
          ),
        ),
      ),
    );

    final Offset tapPoint =
        tester.getTopLeft(find.byType(ChatSelectableText)) +
        const Offset(147, 8);
    await tester.tapAt(tapPoint);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tapPoint);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tapPoint);
    await tester.pumpAndSettle();

    expect(lastSelection, 'First paragraph line');
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets(
    'ChatSelectableText vertical pointer mode anchors menu at click position',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: ChatSelectableText(
                  'Line one of a multi-line selectable text block\n'
                  'Line two of a multi-line selectable text block\n'
                  'Line three of a multi-line selectable text block\n'
                  'Line four of a multi-line selectable text block',
                  menuStyle: const ChatContextMenuStyle(
                    positionMode: ChatContextMenuPositionMode.pointer,
                    axis: Axis.vertical,
                    spacing: 4.0,
                  ),
                  menuBuilder:
                      (
                        BuildContext context,
                        String selectedText,
                        VoidCallback hideMenu,
                        VoidCallback selectAll,
                      ) {
                        return const SizedBox(
                          width: 80,
                          height: 32,
                          child: Text('Copy'),
                        );
                      },
                ),
              ),
            ),
          ),
        ),
      );

      final Rect textRect = tester.getRect(find.byType(ChatSelectableText));
      final Offset tapPoint = textRect.topLeft + const Offset(40, 36);

      await tester.tapAt(tapPoint, buttons: kSecondaryButton);
      await tester.pumpAndSettle();

      final Finder shellFinder = find.byType(ChatContextMenuShell);
      expect(shellFinder, findsOneWidget);

      final Rect menuRect = tester.getRect(shellFinder);
      expect(menuRect.center.dx, closeTo(tapPoint.dx, 2.0));
      expect(menuRect.bottom, closeTo(tapPoint.dy - 4.0, 2.0));
    },
  );

  testWidgets(
    'ChatSelectableText horizontal pointer mode anchors menu at click position',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: ChatSelectableText(
                  'A wide selectable text block that spans across the container width',
                  menuStyle: const ChatContextMenuStyle(
                    positionMode: ChatContextMenuPositionMode.pointer,
                    axis: Axis.horizontal,
                    spacing: 4.0,
                  ),
                  menuBuilder:
                      (
                        BuildContext context,
                        String selectedText,
                        VoidCallback hideMenu,
                        VoidCallback selectAll,
                      ) {
                        return const SizedBox(
                          width: 80,
                          height: 32,
                          child: Text('Copy'),
                        );
                      },
                ),
              ),
            ),
          ),
        ),
      );

      final Rect textRect = tester.getRect(find.byType(ChatSelectableText));
      final Offset tapPoint = textRect.topLeft + const Offset(30, 12);

      await tester.tapAt(tapPoint, buttons: kSecondaryButton);
      await tester.pumpAndSettle();

      final Finder shellFinder = find.byType(ChatContextMenuShell);
      expect(shellFinder, findsOneWidget);

      final Rect menuRect = tester.getRect(shellFinder);
      expect(menuRect.left, closeTo(tapPoint.dx + 0.5 + 4.0, 2.0));
      expect(menuRect.left, lessThan(textRect.right));
      expect(menuRect.center.dy, closeTo(tapPoint.dy, 2.0));
    },
  );
}
