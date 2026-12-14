import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// 纯 `WidgetsApp` 测试宿主组件（不含 Material/Cupertino，用于验证纯净排版与交互）。
///
/// Pure `WidgetsApp` test harness widget without Material/Cupertino dependencies.
class _PureWidgetsTestApp extends StatelessWidget {
  /// 创建一个纯 `WidgetsApp` 测试宿主。
  ///
  /// Creates a [_PureWidgetsTestApp].
  const _PureWidgetsTestApp({required this.child});

  /// 被测子组件。
  ///
  /// Child widget under test.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF007AFF),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (BuildContext ctx, Animation<double> a, Animation<double> b) => builder(ctx),
        );
      },
      home: Directionality(textDirection: TextDirection.ltr, child: child),
    );
  }
}

void main() {
  testWidgets('ChatSelectableText.rich extracts rich selection and preserves inline link tap', (
    WidgetTester tester,
  ) async {
    bool linkTapped = false;
    String selectedText = '';
    final TapGestureRecognizer linkRecognizer = TapGestureRecognizer()
      ..onTap = () => linkTapped = true;
    addTearDown(linkRecognizer.dispose);

    await tester.pumpWidget(
      _PureWidgetsTestApp(
        child: Center(
          child: SizedBox(
            width: 320,
            child: ChatSelectableText.rich(
              TextSpan(
                style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
                children: <InlineSpan>[
                  const TextSpan(text: 'Hello '),
                  TextSpan(
                    text: 'https://flutter.dev',
                    recognizer: linkRecognizer,
                    style: const TextStyle(color: Color(0xFF007AFF)),
                  ),
                  const TextSpan(text: ' world'),
                ],
              ),
              onSelectionChanged: (String text) => selectedText = text,
            ),
          ),
        ),
      ),
    );

    // Single tap on the inline link span should fire TapGestureRecognizer.
    final Rect box = tester.getRect(find.byType(ChatSelectableText));
    await tester.tapAt(Offset(box.left + 110, box.center.dy));
    await tester.pumpAndSettle();
    expect(linkTapped, isTrue);

    // Advance past kDoubleTapTimeout so the next gesture is a fresh long-press.
    await tester.pump(const Duration(milliseconds: 500));

    // Long-press activates selection and extracts full rich plain text.
    await tester.longPress(find.byType(ChatSelectableText));
    await tester.pumpAndSettle();
    expect(selectedText, 'Hello https://flutter.dev world');
  });

  testWidgets(
    'ChatSelectableText mounts RawMagnifier during handle drag and removes it on release',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const _PureWidgetsTestApp(
          child: Center(
            child: SizedBox(
              width: 280,
              child: ChatSelectableText(
                'Drag the selection handle to inspect the live RawMagnifier loupe.',
                style: TextStyle(fontSize: 16, color: Color(0xFF111111)),
                selectionStyle: ChatSelectableSelectionStyle(enableMagnifier: true, handleSize: 20),
              ),
            ),
          ),
        ),
      );

      await tester.longPress(find.byType(ChatSelectableText));
      await tester.pumpAndSettle();
      expect(find.byType(RawMagnifier), findsNothing);

      // Locate the first selection handle GestureDetector inside the overlay.
      final Finder followers = find.byType(CompositedTransformFollower);
      expect(followers, findsAtLeastNWidgets(2));
      final Finder startHandle = find.descendant(
        of: followers.first,
        matching: find.byType(GestureDetector),
      );
      expect(startHandle, findsOneWidget);

      final Offset handleCenter = tester.getCenter(startHandle);
      final TestGesture drag = await tester.startGesture(handleCenter);
      await tester.pump();
      await drag.moveBy(const Offset(24, 0));
      await tester.pump();

      expect(find.byType(RawMagnifier), findsOneWidget);

      await drag.up();
      await tester.pumpAndSettle();
      expect(find.byType(RawMagnifier), findsNothing);
    },
  );

  testWidgets('ChatSelectableText handles Cmd/Ctrl+A, Cmd/Ctrl+C, and Escape shortcuts', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          final Map<Object?, Object?> args = call.arguments as Map<Object?, Object?>;
          copiedText = args['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    final ChatSelectableTextController controller = ChatSelectableTextController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _PureWidgetsTestApp(
        child: Center(
          child: SizedBox(
            width: 280,
            child: ChatSelectableText(
              'Shortcut test message',
              controller: controller,
              style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
              selectionStyle: const ChatSelectableSelectionStyle(
                selectAllOnActivate: false,
                enableKeyboardShortcuts: true,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.longPress(find.byType(ChatSelectableText));
    await tester.pumpAndSettle();
    expect(controller.isActive, isTrue);

    // Ctrl+A selects all text.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(controller.selectedText, 'Shortcut test message');

    // Ctrl+C copies selected text and closes selection.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(copiedText, 'Shortcut test message');
    expect(controller.isActive, isFalse);

    // Re-open via controller and dismiss with Escape.
    controller.selectAll();
    await tester.pumpAndSettle();
    expect(controller.isActive, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(controller.isActive, isFalse);
  });

  testWidgets(
    'Pure WidgetsApp menu overlays never inherit 48pt yellow double-underline DefaultTextStyle',
    (WidgetTester tester) async {
      TextStyle? contextMenuTextStyle;
      TextStyle? selectableMenuTextStyle;

      await tester.pumpWidget(
        _PureWidgetsTestApp(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  menuBuilder: (BuildContext menuContext, VoidCallback hideMenu) {
                    contextMenuTextStyle = DefaultTextStyle.of(menuContext).style;
                    return const Text('Plain Menu Item');
                  },
                  child: const SizedBox(
                    width: 140,
                    height: 40,
                    child: Center(
                      child: Text(
                        'Open Context Menu',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF111111),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ChatSelectableText(
                  'Selectable Regression Target',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111111),
                    decoration: TextDecoration.none,
                  ),
                  menuBuilder:
                      (
                        BuildContext menuContext,
                        String selectedText,
                        VoidCallback hideMenu,
                        VoidCallback selectAll,
                      ) {
                        selectableMenuTextStyle = DefaultTextStyle.of(menuContext).style;
                        return const Text('Selectable Menu Item');
                      },
                ),
              ],
            ),
          ),
        ),
      );

      // Verify ChatContextMenu route DefaultTextStyle.
      await tester.tap(find.text('Open Context Menu'));
      await tester.pumpAndSettle();
      expect(contextMenuTextStyle, isNotNull);
      expect(contextMenuTextStyle!.decoration, TextDecoration.none);
      expect(contextMenuTextStyle!.fontSize ?? 0, lessThan(24));

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Verify ChatSelectableText overlay DefaultTextStyle.
      await tester.longPress(find.byType(ChatSelectableText));
      await tester.pumpAndSettle();
      expect(selectableMenuTextStyle, isNotNull);
      expect(selectableMenuTextStyle!.decoration, TextDecoration.none);
      expect(selectableMenuTextStyle!.fontSize ?? 0, lessThan(24));
    },
  );
}
