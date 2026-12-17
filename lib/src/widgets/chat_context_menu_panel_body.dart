import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_panel_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_action_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

/// 菜单面板当前层级的操作项排版主体组件，按 `grid`、`horizontalBar` 或 `verticalList` 渲染操作项与分隔线。
///
/// Layout body widget for a single level of [ChatContextMenuPanel], rendering actions and dividers in `grid`, `horizontalBar`, or `verticalList` layout.
class ChatContextMenuPanelBody extends StatelessWidget {
  /// 创建一个菜单面板层级内容主体。
  ///
  /// Creates a [ChatContextMenuPanelBody].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 用于区分不同层级的稳定键 / Key identifying the active menu level.
  /// - [layout]: 当前层级实际排版样式 / Effective layout mode for this level.
  /// - [actions]: 当前层级待渲染的操作项列表 / Actions to render in this level.
  /// - [inSubmenu]: 是否处于内嵌二级子菜单中 / Whether currently inside an inline submenu.
  /// - [submenuTitle]: 内嵌子菜单父项标题 / Parent action title shown in the inline back row.
  /// - [backLabel]: 内嵌返回按钮前缀文案 / Prefix label for the inline back button.
  /// - [gridCrossAxisCount]: 宫格每行列数 / Number of columns per row in grid layout.
  /// - [gridItemWidth]: 宫格单项宽度 / Logical width of each grid cell.
  /// - [listMinWidth]: 纵向列表最小宽度 / Minimum logical width of vertical list layout.
  /// - [listMaxWidth]: 纵向列表最大宽度 / Maximum logical width of vertical list layout.
  /// - [autofocusFirstItem]: 是否自动聚焦首项（或内嵌子菜单返回项） / Whether to autofocus the first action tile (or inline submenu back tile).
  /// - [useCascading]: 是否处于独立侧边级联模式 / Whether cascading submenu mode is active.
  /// - [activeCascadingActionId]: 顶层当前展开级联子菜单的动作 ID / Active root action ID currently open in cascading mode.
  /// - [onPopSubmenu]: 内嵌返回按钮点击回调 / Callback invoked when tapping the inline back button.
  /// - [onActivateAction]: 操作项激活回调 / Callback invoked when an action tile is activated.
  /// - [onHoverAction]: 可选的桌面悬停状态回调 / Optional desktop hover callback for cascading mode.
  const ChatContextMenuPanelBody({
    super.key,
    required this.layout,
    required this.actions,
    required this.inSubmenu,
    this.submenuTitle,
    required this.backLabel,
    required this.gridCrossAxisCount,
    required this.gridItemWidth,
    required this.listMinWidth,
    required this.listMaxWidth,
    required this.autofocusFirstItem,
    required this.useCascading,
    this.activeCascadingActionId,
    required this.onPopSubmenu,
    required this.onActivateAction,
    this.onHoverAction,
  });

  /// 当前层级实际排版样式 / Effective layout mode for this level.
  final ChatContextMenuPanelLayout layout;

  /// 当前层级操作项列表 / Actions rendered in this level.
  final List<ChatContextMenuAction> actions;

  /// 是否处于内嵌二级子菜单 / Whether inside an inline submenu.
  final bool inSubmenu;

  /// 内嵌子菜单父项标题 / Parent action title shown in inline back row.
  final String? submenuTitle;

  /// 内嵌返回按钮前缀文案 / Back button label prefix.
  final String backLabel;

  /// 宫格每行列数 / Grid column count.
  final int gridCrossAxisCount;

  /// 宫格单项宽度 / Grid cell width.
  final double gridItemWidth;

  /// 纵向列表最小宽度 / Minimum width for vertical list.
  final double listMinWidth;

  /// 纵向列表最大宽度 / Maximum width for vertical list.
  final double listMaxWidth;

  /// 是否自动聚焦首项（或内嵌子菜单返回项） / Whether to autofocus the first action tile (or inline submenu back tile).
  final bool autofocusFirstItem;

  /// 是否启用独立侧边级联模式 / Whether cascading submenu mode is active.
  final bool useCascading;

  /// 当前顶层已展开级联子菜单的动作 ID / Active cascading action ID at level 0.
  final String? activeCascadingActionId;

  /// 内嵌返回按钮回调 / Inline back button callback.
  final VoidCallback onPopSubmenu;

  /// 操作项激活回调 / Callback when an action tile is activated.
  final void Function(ChatContextMenuAction action, BuildContext tileContext) onActivateAction;

  /// 可选的悬停变更回调 / Optional hover state callback.
  final void Function(ChatContextMenuAction action, bool isHovered, BuildContext tileContext)?
  onHoverAction;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final int safeColumns = gridCrossAxisCount < 1 ? 1 : gridCrossAxisCount;
    final int effectiveColumns = actions.length < safeColumns
        ? (actions.isEmpty ? 1 : actions.length)
        : safeColumns;
    final int rowCount = actions.isEmpty ? 0 : (actions.length / effectiveColumns).ceil();

    return switch (layout) {
      ChatContextMenuPanelLayout.grid => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int rowIndex = 0; rowIndex < rowCount; rowIndex++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int colIndex = 0; colIndex < effectiveColumns; colIndex++)
                  if (rowIndex * effectiveColumns + colIndex < actions.length)
                    SizedBox(
                      width: gridItemWidth,
                      child: ChatContextMenuActionTile(
                        action: actions[rowIndex * effectiveColumns + colIndex],
                        layout: ChatContextMenuPanelLayout.grid,
                        autofocus: autofocusFirstItem && rowIndex == 0 && colIndex == 0,
                        isHighlighted:
                            useCascading &&
                            activeCascadingActionId ==
                                (actions[rowIndex * effectiveColumns + colIndex].id ??
                                    actions[rowIndex * effectiveColumns + colIndex].label),
                        onActivate: () {},
                        onActivateWithContext: (BuildContext tileCtx) => onActivateAction(
                          actions[rowIndex * effectiveColumns + colIndex],
                          tileCtx,
                        ),
                        onHoverChanged: onHoverAction == null
                            ? null
                            : (bool h, BuildContext tileCtx) => onHoverAction!(
                                actions[rowIndex * effectiveColumns + colIndex],
                                h,
                                tileCtx,
                              ),
                      ),
                    )
                  else if (rowCount > 1)
                    SizedBox(width: gridItemWidth),
              ],
            ),
        ],
      ),
      ChatContextMenuPanelLayout.horizontalBar => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < actions.length; i++) ...<Widget>[
              if (i > 0)
                Container(
                  width: theme.dividerThickness,
                  height: panel.horizontalDividerHeight,
                  margin: panel.horizontalDividerMargin,
                  color: theme.dividerColor,
                ),
              ChatContextMenuActionTile(
                action: actions[i],
                layout: ChatContextMenuPanelLayout.horizontalBar,
                autofocus: autofocusFirstItem && i == 0,
                isHighlighted:
                    useCascading && activeCascadingActionId == (actions[i].id ?? actions[i].label),
                onActivate: () {},
                onActivateWithContext: (BuildContext tileCtx) =>
                    onActivateAction(actions[i], tileCtx),
                onHoverChanged: onHoverAction == null
                    ? null
                    : (bool h, BuildContext tileCtx) => onHoverAction!(actions[i], h, tileCtx),
              ),
            ],
          ],
        ),
      ),
      ChatContextMenuPanelLayout.verticalList => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: listMinWidth,
          maxWidth: listMaxWidth >= listMinWidth ? listMaxWidth : listMinWidth,
        ),
        child: SingleChildScrollView(
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (inSubmenu) ...<Widget>[
                  ChatContextMenuActionTile(
                    action: ChatContextMenuAction(
                      id: '__back__',
                      label: '$backLabel · ${submenuTitle ?? ''}',
                      icon: CupertinoIcons.chevron_left,
                      autoDismiss: false,
                    ),
                    layout: ChatContextMenuPanelLayout.verticalList,
                    autofocus: autofocusFirstItem,
                    onActivate: onPopSubmenu,
                  ),
                  Container(
                    height: theme.dividerThickness,
                    margin: panel.verticalDividerMargin,
                    color: theme.dividerColor,
                  ),
                ],
                for (int i = 0; i < actions.length; i++) ...<Widget>[
                  if (i > 0 && actions[i].isDestructive && !actions[i - 1].isDestructive)
                    Container(
                      height: theme.dividerThickness,
                      margin: panel.verticalDividerMargin,
                      color: theme.dividerColor,
                    ),
                  ChatContextMenuActionTile(
                    action: actions[i],
                    layout: ChatContextMenuPanelLayout.verticalList,
                    autofocus: autofocusFirstItem && !inSubmenu && i == 0,
                    isHighlighted:
                        useCascading &&
                        activeCascadingActionId == (actions[i].id ?? actions[i].label),
                    onActivate: () {},
                    onActivateWithContext: (BuildContext tileCtx) =>
                        onActivateAction(actions[i], tileCtx),
                    onHoverChanged: onHoverAction == null
                        ? null
                        : (bool h, BuildContext tileCtx) => onHoverAction!(actions[i], h, tileCtx),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    };
  }
}
