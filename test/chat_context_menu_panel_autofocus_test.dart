import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _AutofocusPanelHost extends StatelessWidget {
  const _AutofocusPanelHost({required this.theme, required this.child});

  final ChatContextMenuThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: const MediaQueryData(size: Size(800, 600)),
      child: ChatContextMenuTheme(
        data: theme,
        child: WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
            return PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (BuildContext ctx, Animation<double> _, Animation<double> _) =>
                  builder(ctx),
            );
          },
          home: child,
        ),
      ),
    );
  }
}

Color? _tileBackgroundColor(WidgetTester tester, String label) {
  final Finder tileFinder = find.ancestor(
    of: find.text(label),
    matching: find.byType(DecoratedBox),
  );
  final DecoratedBox decoratedBox = tester.widget<DecoratedBox>(tileFinder.first);
  return (decoratedBox.decoration as BoxDecoration).color;
}

void main() {
  test('ChatContextMenuPanelThemeData copyWith, ==, and hashCode cover autofocusFirstItem', () {
    const ChatContextMenuPanelThemeData defaultTheme = ChatContextMenuPanelThemeData();
    expect(defaultTheme.autofocusFirstItem, isFalse);

    final ChatContextMenuPanelThemeData enabledA = defaultTheme.copyWith(autofocusFirstItem: true);
    final ChatContextMenuPanelThemeData enabledB = defaultTheme.copyWith(autofocusFirstItem: true);

    expect(enabledA.autofocusFirstItem, isTrue);
    expect(defaultTheme == enabledA, isFalse);
    expect(enabledA, equals(enabledB));
    expect(enabledA.hashCode, equals(enabledB.hashCode));
  });

  group('ChatContextMenuPanel autofocusFirstItem under traditional focus highlight', () {
    setUp(() {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    });

    tearDown(() {
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
    });

    testWidgets(
      'default autofocusFirstItem (false) does not highlight item 0 across verticalList, grid, and horizontalBar',
      (WidgetTester tester) async {
        final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light();

        for (final ChatContextMenuPanelLayout layout in const <ChatContextMenuPanelLayout>[
          ChatContextMenuPanelLayout.verticalList,
          ChatContextMenuPanelLayout.grid,
          ChatContextMenuPanelLayout.horizontalBar,
        ]) {
          await tester.pumpWidget(
            _AutofocusPanelHost(
              theme: theme,
              child: Center(
                child: ChatContextMenuPanel(
                  key: ValueKey<ChatContextMenuPanelLayout>(layout),
                  layout: layout,
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                    ChatContextMenuAction(label: 'Forward', onPressed: () {}),
                    ChatContextMenuAction(label: 'Delete', isDestructive: true, onPressed: () {}),
                  ],
                ),
              ),
            ),
          );
          await tester.pump();

          expect(
            _tileBackgroundColor(tester, 'Copy'),
            isNot(equals(theme.hoverColor)),
            reason:
                'Item 0 in ${layout.name} should not show hoverColor when autofocusFirstItem is false',
          );
        }
      },
    );

    testWidgets('default autofocusFirstItem (false) still dismisses immediately on Escape', (
      WidgetTester tester,
    ) async {
      final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light();
      bool dismissed = false;

      await tester.pumpWidget(
        _AutofocusPanelHost(
          theme: theme,
          child: Center(
            child: ChatContextMenuPanel(
              layout: ChatContextMenuPanelLayout.verticalList,
              onDismiss: () => dismissed = true,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(label: 'Forward', onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(_tileBackgroundColor(tester, 'Copy'), isNot(equals(theme.hoverColor)));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      expect(dismissed, isTrue);
    });

    testWidgets(
      'default autofocusFirstItem (false) focuses item 0 on ArrowDown and activates it on Enter',
      (WidgetTester tester) async {
        final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light();
        bool copyTriggered = false;
        bool dismissed = false;

        await tester.pumpWidget(
          _AutofocusPanelHost(
            theme: theme,
            child: Center(
              child: ChatContextMenuPanel(
                layout: ChatContextMenuPanelLayout.verticalList,
                onDismiss: () => dismissed = true,
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () => copyTriggered = true),
                  ChatContextMenuAction(label: 'Forward', onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(_tileBackgroundColor(tester, 'Copy'), isNot(equals(theme.hoverColor)));

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        expect(_tileBackgroundColor(tester, 'Copy'), equals(theme.hoverColor));

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();

        expect(copyTriggered, isTrue);
        expect(dismissed, isTrue);
      },
    );

    testWidgets('ChatContextMenuPanel(autofocusFirstItem: true) highlights item 0 on open', (
      WidgetTester tester,
    ) async {
      final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light();

      await tester.pumpWidget(
        _AutofocusPanelHost(
          theme: theme,
          child: Center(
            child: ChatContextMenuPanel(
              layout: ChatContextMenuPanelLayout.verticalList,
              autofocusFirstItem: true,
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                ChatContextMenuAction(label: 'Forward', onPressed: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(_tileBackgroundColor(tester, 'Copy'), equals(theme.hoverColor));
    });

    testWidgets(
      'ChatContextMenuPanelThemeData(autofocusFirstItem: true) globally highlights item 0 on open',
      (WidgetTester tester) async {
        final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light().copyWith(
          panelTheme: const ChatContextMenuPanelThemeData(autofocusFirstItem: true),
        );

        await tester.pumpWidget(
          _AutofocusPanelHost(
            theme: theme,
            child: Center(
              child: ChatContextMenuPanel(
                layout: ChatContextMenuPanelLayout.verticalList,
                actions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Copy', onPressed: () {}),
                  ChatContextMenuAction(label: 'Forward', onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        expect(_tileBackgroundColor(tester, 'Copy'), equals(theme.hoverColor));
      },
    );

    testWidgets(
      'ChatContextMenu with default requestFocus: false and custom menuBuilder does not steal focus',
      (WidgetTester tester) async {
        final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light();
        final FocusNode inputNode = FocusNode();
        addTearDown(inputNode.dispose);

        await tester.pumpWidget(
          _AutofocusPanelHost(
            theme: theme,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Focus(
                  focusNode: inputNode,
                  autofocus: true,
                  child: const SizedBox(width: 120, height: 32, child: Text('InputField')),
                ),
                const SizedBox(height: 24),
                ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  menuBuilder: (BuildContext _, VoidCallback _) => const Text('CustomMenuBody'),
                  child: const SizedBox(width: 120, height: 40, child: Text('OpenMenu')),
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        expect(inputNode.hasPrimaryFocus, isTrue);

        await tester.tap(find.text('OpenMenu'));
        await tester.pumpAndSettle();

        expect(find.text('CustomMenuBody'), findsOneWidget);
        expect(inputNode.hasPrimaryFocus, isTrue);
      },
    );
  });
}
