import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _SubThemeTestHost extends StatelessWidget {
  const _SubThemeTestHost({required this.theme, required this.child});

  final ChatContextMenuThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: ChatContextMenuTheme(
          data: theme,
          child: Navigator(
            onGenerateRoute: (RouteSettings settings) {
              return PageRouteBuilder<void>(
                pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) => child,
              );
            },
          ),
        ),
      ),
    );
  }
}

void main() {
  test('all 5 sub-themes support copyWith, equality, and hashCode', () {
    const ChatContextMenuShellThemeData shellA = ChatContextMenuShellThemeData();
    final ChatContextMenuShellThemeData shellB = shellA.copyWith(
      padding: const EdgeInsets.all(14),
      arrowWidth: 16.0,
      backdropBlurSigma: 10.0,
    );
    expect(shellA == shellB, isFalse);
    expect(
      shellB,
      equals(
        shellA.copyWith(
          padding: const EdgeInsets.all(14),
          arrowWidth: 16.0,
          backdropBlurSigma: 10.0,
        ),
      ),
    );
    expect(
      shellB.hashCode,
      equals(
        shellA
            .copyWith(padding: const EdgeInsets.all(14), arrowWidth: 16.0, backdropBlurSigma: 10.0)
            .hashCode,
      ),
    );

    const ChatContextMenuPanelThemeData panelA = ChatContextMenuPanelThemeData();
    final ChatContextMenuPanelThemeData panelB = panelA.copyWith(
      gridCrossAxisCount: 3,
      backLabel: '返回',
    );
    expect(panelA == panelB, isFalse);
    expect(panelB, equals(panelA.copyWith(gridCrossAxisCount: 3, backLabel: '返回')));
    expect(
      panelB.hashCode,
      equals(panelA.copyWith(gridCrossAxisCount: 3, backLabel: '返回').hashCode),
    );

    const ChatContextMenuReactionThemeData reactionA = ChatContextMenuReactionThemeData();
    final ChatContextMenuReactionThemeData reactionB = reactionA.copyWith(
      moreButtonSize: 34.0,
      moreButtonSemanticLabel: '更多回应',
    );
    expect(reactionA == reactionB, isFalse);
    expect(
      reactionB,
      equals(reactionA.copyWith(moreButtonSize: 34.0, moreButtonSemanticLabel: '更多回应')),
    );

    const ChatContextMenuMotionThemeData motionA = ChatContextMenuMotionThemeData();
    final ChatContextMenuMotionThemeData motionB = motionA.copyWith(
      submenuTransitionDuration: const Duration(milliseconds: 300),
      submenuSlideOffset: 0.12,
    );
    expect(motionA == motionB, isFalse);
    expect(
      motionB,
      equals(
        motionA.copyWith(
          submenuTransitionDuration: const Duration(milliseconds: 300),
          submenuSlideOffset: 0.12,
        ),
      ),
    );

    const ChatContextMenuSelectionThemeData selectionA = ChatContextMenuSelectionThemeData();
    final ChatContextMenuSelectionThemeData selectionB = selectionA.copyWith(
      handleSize: 20.0,
      copyLabel: '复制',
      selectAllLabel: '全选',
    );
    expect(selectionA == selectionB, isFalse);
    expect(
      selectionB,
      equals(selectionA.copyWith(handleSize: 20.0, copyLabel: '复制', selectAllLabel: '全选')),
    );

    final ChatContextMenuThemeData themeA = ChatContextMenuThemeData.light();
    final ChatContextMenuThemeData themeB = themeA.copyWith(
      shellTheme: shellB,
      panelTheme: panelB,
      reactionTheme: reactionB,
      motionTheme: motionB,
      selectionTheme: selectionB,
    );
    expect(themeA == themeB, isFalse);
    expect(themeB.shellTheme, equals(shellB));
    expect(themeB.panelTheme, equals(panelB));
    expect(themeB.reactionTheme, equals(reactionB));
    expect(themeB.motionTheme, equals(motionB));
    expect(themeB.selectionTheme, equals(selectionB));
  });

  testWidgets('global sub-themes apply to panel backLabel, reaction bar, and shell padding', (
    WidgetTester tester,
  ) async {
    final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light().copyWith(
      shellTheme: const ChatContextMenuShellThemeData(padding: EdgeInsets.all(16)),
      panelTheme: const ChatContextMenuPanelThemeData(gridCrossAxisCount: 2, backLabel: '返回上级'),
      reactionTheme: const ChatContextMenuReactionThemeData(moreButtonSemanticLabel: '更多表情'),
    );

    await tester.pumpWidget(
      _SubThemeTestHost(
        theme: theme,
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            panelLayout: ChatContextMenuPanelLayout.grid,
            submenuMode: ChatContextMenuSubmenuMode.inline,
            onMoreReactionsTap: () {},
            reactions: <ChatContextMenuReaction>[
              ChatContextMenuReaction(id: 'like', emoji: '👍', onTap: () {}),
            ],
            actions: <ChatContextMenuAction>[
              ChatContextMenuAction(label: 'A', onPressed: () {}),
              ChatContextMenuAction(label: 'B', onPressed: () {}),
              ChatContextMenuAction(
                label: 'More',
                subActions: <ChatContextMenuAction>[
                  ChatContextMenuAction(label: 'Sub 1', onPressed: () {}),
                ],
              ),
            ],
            child: const SizedBox(width: 100, height: 40, child: Text('Anchor')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Anchor'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('更多表情'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('返回上级 · More'), findsOneWidget);
    expect(find.text('Sub 1'), findsOneWidget);
  });

  testWidgets('single-point widget parameters override global sub-theme defaults', (
    WidgetTester tester,
  ) async {
    final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light().copyWith(
      shellTheme: const ChatContextMenuShellThemeData(padding: EdgeInsets.all(20)),
      panelTheme: const ChatContextMenuPanelThemeData(gridCrossAxisCount: 4),
    );

    await tester.pumpWidget(
      _SubThemeTestHost(
        theme: theme,
        child: Center(
          child: ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            gridCrossAxisCount: 2,
            style: const ChatContextMenuStyle(padding: EdgeInsets.all(4)),
            actions: <ChatContextMenuAction>[
              ChatContextMenuAction(label: 'Item 1', onPressed: () {}),
              ChatContextMenuAction(label: 'Item 2', onPressed: () {}),
              ChatContextMenuAction(label: 'Item 3', onPressed: () {}),
            ],
            child: const SizedBox(width: 100, height: 40, child: Text('OverrideAnchor')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OverrideAnchor'));
    await tester.pumpAndSettle();

    final ChatContextMenuShell shell = tester.widget<ChatContextMenuShell>(
      find.byType(ChatContextMenuShell),
    );
    expect(shell.padding, equals(const EdgeInsets.all(4)));

    final ChatContextMenuPanel panel = tester.widget<ChatContextMenuPanel>(
      find.byType(ChatContextMenuPanel),
    );
    expect(panel.gridCrossAxisCount, equals(2));
  });

  testWidgets('selectionTheme customizes ChatSelectableText default Copy and Select All labels', (
    WidgetTester tester,
  ) async {
    final ChatContextMenuThemeData theme = ChatContextMenuThemeData.light().copyWith(
      selectionTheme: const ChatContextMenuSelectionThemeData(
        copyLabel: '复制文案',
        selectAllLabel: '全选内容',
      ),
    );

    await tester.pumpWidget(
      _SubThemeTestHost(
        theme: theme,
        child: const Center(
          child: SizedBox(
            width: 300,
            child: ChatSelectableText(
              'Hello Flutter World',
              selectionStyle: ChatSelectableSelectionStyle(selectAllOnActivate: false),
            ),
          ),
        ),
      ),
    );

    await tester.longPressAt(
      tester.getTopLeft(find.byType(ChatSelectableText)) + const Offset(12, 8),
    );
    await tester.pumpAndSettle();

    expect(find.text('复制文案'), findsOneWidget);
    expect(find.text('全选内容'), findsOneWidget);
  });
}
