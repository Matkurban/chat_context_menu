import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:flutter/widgets.dart';

/// 操作面板与三态操作项的全部默认尺寸、内边距、间距、二级子菜单模式与文案子主题。
///
/// Sub-theme defining default layout dimensions, paddings, spacings, submenu presentation mode, and labels for menu panels and action tiles.
class ChatContextMenuPanelThemeData {
  /// 创建操作面板子主题数据。
  ///
  /// Creates a [ChatContextMenuPanelThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [gridCrossAxisCount]: 宫格默认列数 / Default number of grid columns.
  /// - [gridItemWidth]: 宫格单项默认宽度 / Default logical width of each grid cell.
  /// - [listMinWidth]: 纵向列表最小宽度 / Minimum logical width of vertical list layout.
  /// - [listMaxWidth]: 纵向列表最大宽度 / Maximum logical width of vertical list layout.
  /// - [backLabel]: 二级子菜单返回按钮默认前缀文案 / Default prefix label for submenu back navigation.
  /// - [autofocusFirstItem]: 面板打开时是否自动聚焦第 1 个菜单项（或内嵌子菜单返回项），默认 `false` / Whether to autofocus the first action tile (or inline submenu back tile) when the panel opens, defaults to `false`.
  /// - [submenuMode]: 二级子菜单默认呈现模式，默认 [ChatContextMenuSubmenuMode.adaptive] / Default submenu presentation mode, defaults to [ChatContextMenuSubmenuMode.adaptive].
  /// - [adaptiveSubmenuBreakpoint]: `adaptive` 模式下切换级联与内嵌的视口宽度阈值 / Viewport width threshold switching between cascading and inline in `adaptive` mode.
  /// - [cascadingSubmenuGap]: 父面板与独立侧边级联子面板之间的间距 / Spacing gap between parent panel and cascading submenu overlay.
  /// - [cascadingSubmenuVerticalOffset]: 级联子面板顶边相对触发行顶边的垂直对齐偏移 / Vertical offset aligning cascading submenu top edge relative to the trigger row.
  /// - [gridTilePadding]: 宫格操作项内边距 / Inner padding of grid action tiles.
  /// - [gridIconLabelSpacing]: 宫格图标与文字垂直间距 / Vertical gap between icon and label in grid tiles.
  /// - [gridBadgeOffset]: 宫格角标偏移（对应 `Positioned(right: dx, top: dy)`） / Grid badge position offset (`right: dx, top: dy`).
  /// - [gridBadgePadding]: 宫格角标内边距 / Inner padding of grid badges.
  /// - [horizontalTilePadding]: 横向工具栏操作项内边距 / Inner padding of horizontal bar tiles.
  /// - [horizontalIconLabelSpacing]: 横向栏图标与文字间距 / Gap between icon and label in horizontal bar tiles.
  /// - [horizontalSubmenuIndicatorSpacing]: 横向栏子菜单箭头间距 / Gap before submenu chevron in horizontal bar tiles.
  /// - [horizontalDividerHeight]: 横向栏分割线高度 / Height of vertical dividers in horizontal bar layout.
  /// - [horizontalDividerMargin]: 横向栏分割线外边距 / Margin around dividers in horizontal bar layout.
  /// - [verticalTilePadding]: 纵向列表操作项内边距 / Inner padding of vertical list tiles.
  /// - [verticalIconLabelSpacing]: 纵向列表图标与文字间距 / Gap between icon and label in vertical list tiles.
  /// - [verticalBadgeSpacing]: 纵向列表角标前间距 / Leading gap before badges in vertical list tiles.
  /// - [verticalBadgePadding]: 纵向列表角标内边距 / Inner padding of vertical list badges.
  /// - [verticalShortcutSpacing]: 纵向列表快捷键提示前间距 / Leading gap before shortcut hints in vertical list tiles.
  /// - [verticalSubmenuIndicatorSpacing]: 纵向列表子菜单箭头前间距 / Leading gap before submenu chevrons in vertical list tiles.
  /// - [verticalDividerMargin]: 纵向列表分割线外边距 / Margin around horizontal dividers in vertical list layout.
  const ChatContextMenuPanelThemeData({
    this.gridCrossAxisCount = 4,
    this.gridItemWidth = 64.0,
    this.listMinWidth = 184.0,
    this.listMaxWidth = 260.0,
    this.backLabel = 'Back',
    this.autofocusFirstItem = false,
    this.submenuMode = ChatContextMenuSubmenuMode.adaptive,
    this.adaptiveSubmenuBreakpoint = 600.0,
    this.cascadingSubmenuGap = 6.0,
    this.cascadingSubmenuVerticalOffset = -8.0,
    this.gridTilePadding = const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    this.gridIconLabelSpacing = 5.0,
    this.gridBadgeOffset = const Offset(-10, -6),
    this.gridBadgePadding = const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    this.horizontalTilePadding = const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    this.horizontalIconLabelSpacing = 5.0,
    this.horizontalSubmenuIndicatorSpacing = 4.0,
    this.horizontalDividerHeight = 16.0,
    this.horizontalDividerMargin = const EdgeInsets.symmetric(horizontal: 2),
    this.verticalTilePadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    this.verticalIconLabelSpacing = 10.0,
    this.verticalBadgeSpacing = 8.0,
    this.verticalBadgePadding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    this.verticalShortcutSpacing = 12.0,
    this.verticalSubmenuIndicatorSpacing = 8.0,
    this.verticalDividerMargin = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  });

  /// 宫格默认列数 / Default number of columns in grid layout.
  final int gridCrossAxisCount;

  /// 宫格单项默认宽度 / Default width of each grid item.
  final double gridItemWidth;

  /// 纵向列表最小宽度 / Minimum width of vertical list layout.
  final double listMinWidth;

  /// 纵向列表最大宽度 / Maximum width of vertical list layout.
  final double listMaxWidth;

  /// 二级子菜单返回按钮默认前缀文案 / Default back button label in nested submenus.
  final String backLabel;

  /// 面板打开时是否自动聚焦首项（默认 `false`，避免桌面端默认高亮第 1 项） / Whether to autofocus the first item on open (defaults to `false` to avoid desktop initial focus highlight).
  final bool autofocusFirstItem;

  /// 二级子菜单默认呈现模式 / Default submenu presentation mode.
  final ChatContextMenuSubmenuMode submenuMode;

  /// `adaptive` 模式下切换级联与内嵌的视口宽度阈值 / Viewport width breakpoint for `adaptive` submenu mode.
  final double adaptiveSubmenuBreakpoint;

  /// 父面板与独立侧边级联子面板之间的间距 / Gap between parent panel and cascading submenu overlay.
  final double cascadingSubmenuGap;

  /// 级联子面板顶边相对触发行顶边的垂直对齐偏移 / Vertical alignment offset of cascading submenu relative to trigger tile top.
  final double cascadingSubmenuVerticalOffset;

  /// 宫格操作项内边距 / Inner padding for grid action tiles.
  final EdgeInsets gridTilePadding;

  /// 宫格图标与文字垂直间距 / Vertical gap between icon and label in grid tiles.
  final double gridIconLabelSpacing;

  /// 宫格角标偏移 / Badge offset in grid tiles (`right: dx, top: dy`).
  final Offset gridBadgeOffset;

  /// 宫格角标内边距 / Inner padding for badges in grid tiles.
  final EdgeInsets gridBadgePadding;

  /// 横向工具栏操作项内边距 / Inner padding for horizontal bar tiles.
  final EdgeInsets horizontalTilePadding;

  /// 横向栏图标与文字间距 / Gap between icon and label in horizontal bar tiles.
  final double horizontalIconLabelSpacing;

  /// 横向栏子菜单指示器间距 / Gap before submenu chevron in horizontal bar tiles.
  final double horizontalSubmenuIndicatorSpacing;

  /// 横向栏分割线高度 / Height of dividers in horizontal bar layout.
  final double horizontalDividerHeight;

  /// 横向栏分割线外边距 / Margin around dividers in horizontal bar layout.
  final EdgeInsets horizontalDividerMargin;

  /// 纵向列表操作项内边距 / Inner padding for vertical list tiles.
  final EdgeInsets verticalTilePadding;

  /// 纵向列表图标与文字间距 / Gap between icon and label in vertical list tiles.
  final double verticalIconLabelSpacing;

  /// 纵向列表角标前间距 / Leading gap before badges in vertical list tiles.
  final double verticalBadgeSpacing;

  /// 纵向列表角标内边距 / Inner padding for badges in vertical list tiles.
  final EdgeInsets verticalBadgePadding;

  /// 纵向列表快捷键提示前间距 / Leading gap before shortcut hints in vertical list tiles.
  final double verticalShortcutSpacing;

  /// 纵向列表子菜单指示器前间距 / Leading gap before submenu chevrons in vertical list tiles.
  final double verticalSubmenuIndicatorSpacing;

  /// 纵向列表分割线外边距 / Margin around dividers in vertical list layout.
  final EdgeInsets verticalDividerMargin;

  /// 复制并覆盖部分字段生成新的操作面板子主题。
  ///
  /// Returns a copy of this panel theme with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [gridCrossAxisCount]: 覆盖宫格列数 / Overrides [gridCrossAxisCount].
  /// - [gridItemWidth]: 覆盖宫格项宽 / Overrides [gridItemWidth].
  /// - [listMinWidth]: 覆盖列表最小宽度 / Overrides [listMinWidth].
  /// - [listMaxWidth]: 覆盖列表最大宽度 / Overrides [listMaxWidth].
  /// - [backLabel]: 覆盖返回按钮前缀文案 / Overrides [backLabel].
  /// - [autofocusFirstItem]: 覆盖首项自动聚焦开关 / Overrides [autofocusFirstItem].
  /// - [submenuMode]: 覆盖二级子菜单呈现模式 / Overrides [submenuMode].
  /// - [adaptiveSubmenuBreakpoint]: 覆盖自适应切换宽度阈值 / Overrides [adaptiveSubmenuBreakpoint].
  /// - [cascadingSubmenuGap]: 覆盖级联子面板间距 / Overrides [cascadingSubmenuGap].
  /// - [cascadingSubmenuVerticalOffset]: 覆盖级联子面板垂直对齐偏移 / Overrides [cascadingSubmenuVerticalOffset].
  /// - [gridTilePadding], [gridIconLabelSpacing], [gridBadgeOffset], [gridBadgePadding]: 宫格布局令牌覆盖 / Grid tile token overrides.
  /// - [horizontalTilePadding], [horizontalIconLabelSpacing], [horizontalSubmenuIndicatorSpacing], [horizontalDividerHeight], [horizontalDividerMargin]: 横向栏布局令牌覆盖 / Horizontal bar token overrides.
  /// - [verticalTilePadding], [verticalIconLabelSpacing], [verticalBadgeSpacing], [verticalBadgePadding], [verticalShortcutSpacing], [verticalSubmenuIndicatorSpacing], [verticalDividerMargin]: 纵向列表布局令牌覆盖 / Vertical list token overrides.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuPanelThemeData] 实例 / A new [ChatContextMenuPanelThemeData] instance.
  ChatContextMenuPanelThemeData copyWith({
    int? gridCrossAxisCount,
    double? gridItemWidth,
    double? listMinWidth,
    double? listMaxWidth,
    String? backLabel,
    bool? autofocusFirstItem,
    ChatContextMenuSubmenuMode? submenuMode,
    double? adaptiveSubmenuBreakpoint,
    double? cascadingSubmenuGap,
    double? cascadingSubmenuVerticalOffset,
    EdgeInsets? gridTilePadding,
    double? gridIconLabelSpacing,
    Offset? gridBadgeOffset,
    EdgeInsets? gridBadgePadding,
    EdgeInsets? horizontalTilePadding,
    double? horizontalIconLabelSpacing,
    double? horizontalSubmenuIndicatorSpacing,
    double? horizontalDividerHeight,
    EdgeInsets? horizontalDividerMargin,
    EdgeInsets? verticalTilePadding,
    double? verticalIconLabelSpacing,
    double? verticalBadgeSpacing,
    EdgeInsets? verticalBadgePadding,
    double? verticalShortcutSpacing,
    double? verticalSubmenuIndicatorSpacing,
    EdgeInsets? verticalDividerMargin,
  }) {
    return ChatContextMenuPanelThemeData(
      gridCrossAxisCount: gridCrossAxisCount ?? this.gridCrossAxisCount,
      gridItemWidth: gridItemWidth ?? this.gridItemWidth,
      listMinWidth: listMinWidth ?? this.listMinWidth,
      listMaxWidth: listMaxWidth ?? this.listMaxWidth,
      backLabel: backLabel ?? this.backLabel,
      autofocusFirstItem: autofocusFirstItem ?? this.autofocusFirstItem,
      submenuMode: submenuMode ?? this.submenuMode,
      adaptiveSubmenuBreakpoint: adaptiveSubmenuBreakpoint ?? this.adaptiveSubmenuBreakpoint,
      cascadingSubmenuGap: cascadingSubmenuGap ?? this.cascadingSubmenuGap,
      cascadingSubmenuVerticalOffset:
          cascadingSubmenuVerticalOffset ?? this.cascadingSubmenuVerticalOffset,
      gridTilePadding: gridTilePadding ?? this.gridTilePadding,
      gridIconLabelSpacing: gridIconLabelSpacing ?? this.gridIconLabelSpacing,
      gridBadgeOffset: gridBadgeOffset ?? this.gridBadgeOffset,
      gridBadgePadding: gridBadgePadding ?? this.gridBadgePadding,
      horizontalTilePadding: horizontalTilePadding ?? this.horizontalTilePadding,
      horizontalIconLabelSpacing: horizontalIconLabelSpacing ?? this.horizontalIconLabelSpacing,
      horizontalSubmenuIndicatorSpacing:
          horizontalSubmenuIndicatorSpacing ?? this.horizontalSubmenuIndicatorSpacing,
      horizontalDividerHeight: horizontalDividerHeight ?? this.horizontalDividerHeight,
      horizontalDividerMargin: horizontalDividerMargin ?? this.horizontalDividerMargin,
      verticalTilePadding: verticalTilePadding ?? this.verticalTilePadding,
      verticalIconLabelSpacing: verticalIconLabelSpacing ?? this.verticalIconLabelSpacing,
      verticalBadgeSpacing: verticalBadgeSpacing ?? this.verticalBadgeSpacing,
      verticalBadgePadding: verticalBadgePadding ?? this.verticalBadgePadding,
      verticalShortcutSpacing: verticalShortcutSpacing ?? this.verticalShortcutSpacing,
      verticalSubmenuIndicatorSpacing:
          verticalSubmenuIndicatorSpacing ?? this.verticalSubmenuIndicatorSpacing,
      verticalDividerMargin: verticalDividerMargin ?? this.verticalDividerMargin,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuPanelThemeData &&
        other.gridCrossAxisCount == gridCrossAxisCount &&
        other.gridItemWidth == gridItemWidth &&
        other.listMinWidth == listMinWidth &&
        other.listMaxWidth == listMaxWidth &&
        other.backLabel == backLabel &&
        other.autofocusFirstItem == autofocusFirstItem &&
        other.submenuMode == submenuMode &&
        other.adaptiveSubmenuBreakpoint == adaptiveSubmenuBreakpoint &&
        other.cascadingSubmenuGap == cascadingSubmenuGap &&
        other.cascadingSubmenuVerticalOffset == cascadingSubmenuVerticalOffset &&
        other.gridTilePadding == gridTilePadding &&
        other.gridIconLabelSpacing == gridIconLabelSpacing &&
        other.gridBadgeOffset == gridBadgeOffset &&
        other.gridBadgePadding == gridBadgePadding &&
        other.horizontalTilePadding == horizontalTilePadding &&
        other.horizontalIconLabelSpacing == horizontalIconLabelSpacing &&
        other.horizontalSubmenuIndicatorSpacing == horizontalSubmenuIndicatorSpacing &&
        other.horizontalDividerHeight == horizontalDividerHeight &&
        other.horizontalDividerMargin == horizontalDividerMargin &&
        other.verticalTilePadding == verticalTilePadding &&
        other.verticalIconLabelSpacing == verticalIconLabelSpacing &&
        other.verticalBadgeSpacing == verticalBadgeSpacing &&
        other.verticalBadgePadding == verticalBadgePadding &&
        other.verticalShortcutSpacing == verticalShortcutSpacing &&
        other.verticalSubmenuIndicatorSpacing == verticalSubmenuIndicatorSpacing &&
        other.verticalDividerMargin == verticalDividerMargin;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    gridCrossAxisCount,
    gridItemWidth,
    listMinWidth,
    listMaxWidth,
    backLabel,
    autofocusFirstItem,
    submenuMode,
    adaptiveSubmenuBreakpoint,
    cascadingSubmenuGap,
    cascadingSubmenuVerticalOffset,
    gridTilePadding,
    gridIconLabelSpacing,
    gridBadgeOffset,
    gridBadgePadding,
    horizontalTilePadding,
    horizontalIconLabelSpacing,
    horizontalSubmenuIndicatorSpacing,
    horizontalDividerHeight,
    horizontalDividerMargin,
    verticalTilePadding,
    verticalIconLabelSpacing,
    verticalBadgeSpacing,
    verticalBadgePadding,
    verticalShortcutSpacing,
    verticalSubmenuIndicatorSpacing,
    verticalDividerMargin,
  ]);
}
