import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// 宫格面板宽度回归测试的最小宿主容器 / Minimal host widget for grid panel width regression tests.
class _GridWidthTestHost extends StatelessWidget {
  /// 创建宫格测试宿主容器 / Creates a [_GridWidthTestHost].
  ///
  /// **参数 / Parameters:**
  /// - [child]: 待测菜单面板组件 / Panel widget under test.
  const _GridWidthTestHost({required this.child});

  /// 待测子组件 / Child widget under test.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: const MediaQueryData(size: Size(800, 600)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ChatContextMenuTheme(
          data: ChatContextMenuThemeData.light(),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// 生成指定数量的宫格测试操作项 / Builds [count] synthetic grid actions for layout tests.
///
/// **参数 / Parameters:**
/// - [count]: 需要生成的操作项数量 / Number of actions to generate.
///
/// **返回值 / Returns:**
/// - 长度为 [count] 的 [ChatContextMenuAction] 列表 / A list of [count] actions.
List<ChatContextMenuAction> _buildGridActions(int count) {
  return List<ChatContextMenuAction>.generate(
    count,
    (int index) =>
        ChatContextMenuAction(id: 'action_$index', label: 'Action $index', onPressed: () {}),
  );
}

void main() {
  const double itemWidth = 64.0;

  testWidgets('gridCrossAxisCount: 5 with 2 actions shrinks panel width to 2 * gridItemWidth', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _GridWidthTestHost(
        child: ChatContextMenuPanel(
          layout: ChatContextMenuPanelLayout.grid,
          gridCrossAxisCount: 5,
          gridItemWidth: itemWidth,
          actions: _buildGridActions(2),
        ),
      ),
    );
    await tester.pump();

    final Size panelSize = tester.getSize(find.byType(ChatContextMenuPanel));
    expect(panelSize.width, equals(2 * itemWidth));

    final Iterable<SizedBox> emptyPlaceholders = tester
        .widgetList<SizedBox>(
          find.descendant(of: find.byType(ChatContextMenuPanel), matching: find.byType(SizedBox)),
        )
        .where((SizedBox box) => box.width == itemWidth && box.child == null);
    expect(emptyPlaceholders, isEmpty);
  });

  testWidgets('gridCrossAxisCount: 5 with 7 actions aligns 2 rows using 3 trailing placeholders', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _GridWidthTestHost(
        child: ChatContextMenuPanel(
          layout: ChatContextMenuPanelLayout.grid,
          gridCrossAxisCount: 5,
          gridItemWidth: itemWidth,
          actions: _buildGridActions(7),
        ),
      ),
    );
    await tester.pump();

    final Size panelSize = tester.getSize(find.byType(ChatContextMenuPanel));
    expect(panelSize.width, equals(5 * itemWidth));

    final Iterable<SizedBox> emptyPlaceholders = tester
        .widgetList<SizedBox>(
          find.descendant(of: find.byType(ChatContextMenuPanel), matching: find.byType(SizedBox)),
        )
        .where((SizedBox box) => box.width == itemWidth && box.child == null);
    expect(emptyPlaceholders.length, equals(3));

    final double col0Row0X = tester.getTopLeft(find.text('Action 0')).dx;
    final double col0Row1X = tester.getTopLeft(find.text('Action 5')).dx;
    final double col1Row0X = tester.getTopLeft(find.text('Action 1')).dx;
    final double col1Row1X = tester.getTopLeft(find.text('Action 6')).dx;
    expect(col0Row1X, closeTo(col0Row0X, 0.01));
    expect(col1Row1X, closeTo(col1Row0X, 0.01));
  });

  testWidgets('gridCrossAxisCount: 5 with 5 actions fills single row at 5 * gridItemWidth', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _GridWidthTestHost(
        child: ChatContextMenuPanel(
          layout: ChatContextMenuPanelLayout.grid,
          gridCrossAxisCount: 5,
          gridItemWidth: itemWidth,
          actions: _buildGridActions(5),
        ),
      ),
    );
    await tester.pump();

    final Size panelSize = tester.getSize(find.byType(ChatContextMenuPanel));
    expect(panelSize.width, equals(5 * itemWidth));

    final Iterable<SizedBox> emptyPlaceholders = tester
        .widgetList<SizedBox>(
          find.descendant(of: find.byType(ChatContextMenuPanel), matching: find.byType(SizedBox)),
        )
        .where((SizedBox box) => box.width == itemWidth && box.child == null);
    expect(emptyPlaceholders, isEmpty);
  });

  testWidgets('gridCrossAxisCount: 5 with 0 actions renders empty column with zero width', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const _GridWidthTestHost(
        child: ChatContextMenuPanel(
          layout: ChatContextMenuPanelLayout.grid,
          gridCrossAxisCount: 5,
          gridItemWidth: itemWidth,
          actions: <ChatContextMenuAction>[],
        ),
      ),
    );
    await tester.pump();

    final Size panelSize = tester.getSize(find.byType(ChatContextMenuPanel));
    expect(panelSize.width, equals(0.0));
  });
}
