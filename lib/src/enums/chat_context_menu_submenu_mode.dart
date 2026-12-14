/// 二级子菜单（`subActions`）的呈现与交互模式。
///
/// Presentation and interaction mode for nested submenus (`subActions`).
enum ChatContextMenuSubmenuMode {
  /// 内嵌替换式下钻：在同一菜单外壳内通过容器平滑形变与方向滑移淡变切换层级，顶部展示返回按钮。
  ///
  /// Inline drill-down replacing content inside the same menu shell with smooth size morphing, directional slide/fade, and a top Back action.
  inline,

  /// 独立侧边级联模式：保留父面板常驻，在触发操作项旁弹出无箭头圆角独立浮层卡片，支持多级级联、视口边缘智能翻转以及桌面悬停/全端点击展开。
  ///
  /// Independent cascading overlay submenus keeping parent panels visible while opening arrowless rounded floating cards beside trigger tiles, with multi-level nesting, viewport edge flipping, and hover/tap triggers.
  cascading,

  /// 自适应模式：视口宽度 `>= theme.panelTheme.adaptiveSubmenuBreakpoint`（默认 `600.0`）时使用 [cascading]，窄屏自动切换为 [inline]。
  ///
  /// Adaptive mode using [cascading] when viewport width is `>= theme.panelTheme.adaptiveSubmenuBreakpoint` (default `600.0`) and [inline] on narrow viewports.
  adaptive,
}
