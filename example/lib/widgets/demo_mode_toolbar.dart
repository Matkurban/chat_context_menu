import 'package:material_ui/material_ui.dart';

/// 跨多个演示页面复用的顶部配置选项条组件。
///
/// Reusable top configuration toolbar widget shared across multiple example pages.
class DemoModeToolbar extends StatelessWidget {
  /// 创建一个顶部演示配置栏。
  ///
  /// Creates a [DemoModeToolbar].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [children]: 工具栏内横向排列的控件列表 / Child controls laid out in a wrapping row.
  const DemoModeToolbar({super.key, required this.children});

  /// 工具栏子控件列表。
  ///
  /// Child controls inside the toolbar.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: children,
        ),
      ),
    );
  }
}
