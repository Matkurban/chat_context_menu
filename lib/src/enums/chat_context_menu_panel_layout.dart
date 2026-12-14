/// 企业级预设菜单面板的排版布局样式。
///
/// Layout style of the built-in enterprise context menu action panel.
enum ChatContextMenuPanelLayout {
  /// 多行宫格布局（适合微信/飞书等 IM 气泡多操作图标矩阵）。
  ///
  /// Multi-row grid layout suited for IM message bubbles with icon-and-label actions.
  grid,

  /// 纵向列表布局（适合 iOS/Telegram 风格，支持分割线、快捷键提示、角标与二级子菜单下钻）。
  ///
  /// Vertical list layout suited for iOS/Telegram style with dividers, shortcut hints, badges, and drill-down submenus.
  verticalList,

  /// 紧凑横向工具栏布局（适合选中文本后的单行快捷操作条）。
  ///
  /// Compact horizontal bar layout suited for single-row text selection toolbars.
  horizontalBar,
}
