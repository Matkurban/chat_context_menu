import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_action_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级预设菜单操作面板，支持宫格（`grid`）、纵向列表（`verticalList`）与横向工具栏（`horizontalBar`）布局、键盘方向键导航、`Escape` 关闭以及二级 `subActions` 平滑下钻与返回。
///
/// Enterprise built-in action panel supporting `grid`, `verticalList`, and `horizontalBar` layouts, keyboard focus traversal, `Escape` dismissal, and animated drill-down navigation for nested `subActions`.
class ChatContextMenuPanel extends StatefulWidget {
  /// 创建一个预设菜单操作面板。
  ///
  /// Creates a [ChatContextMenuPanel].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [actions]: 顶层操作项列表 / Top-level list of menu actions.
  /// - [layout]: 面板排版样式，默认 [ChatContextMenuPanelLayout.grid] / Layout mode, defaults to [ChatContextMenuPanelLayout.grid].
  /// - [gridCrossAxisCount]: 宫格布局每行列数，默认 `4` / Number of columns per row in grid layout, defaults to `4`.
  /// - [gridItemWidth]: 宫格单项宽度，默认 `64.0` / Logical width of each grid item, defaults to `64.0`.
  /// - [listMinWidth]: 纵向列表最小宽度，默认 `184.0` / Minimum logical width of vertical list layout, defaults to `184.0`.
  /// - [backLabel]: 二级子菜单顶部返回按钮默认文案，默认 `'Back'` / Back button label in nested submenus, defaults to `'Back'`.
  /// - [onDismiss]: 执行带 `autoDismiss: true` 的操作项或按 `Escape` 时调用的关闭回调 / Callback invoked to dismiss the menu on auto-dismiss actions or `Escape`.
  const ChatContextMenuPanel({
    super.key,
    required this.actions,
    this.layout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount = 4,
    this.gridItemWidth = 64.0,
    this.listMinWidth = 184.0,
    this.backLabel = 'Back',
    this.onDismiss,
  });

  /// 顶层菜单操作项列表。
  ///
  /// Top-level action items.
  final List<ChatContextMenuAction> actions;

  /// 菜单面板布局样式。
  ///
  /// Panel layout style.
  final ChatContextMenuPanelLayout layout;

  /// 宫格布局每行列数。
  ///
  /// Number of columns per row when [layout] is [ChatContextMenuPanelLayout.grid].
  final int gridCrossAxisCount;

  /// 宫格布局单项宽度。
  ///
  /// Logical width of each grid cell.
  final double gridItemWidth;

  /// 纵向列表布局最小宽度。
  ///
  /// Minimum logical width of the panel in vertical list layout.
  final double listMinWidth;

  /// 二级子菜单返回项的文案前缀。
  ///
  /// Label shown on the back navigation item inside nested submenus.
  final String backLabel;

  /// 关闭菜单回调。
  ///
  /// Callback to dismiss the enclosing context menu.
  final VoidCallback? onDismiss;

  @override
  State<ChatContextMenuPanel> createState() => _ChatContextMenuPanelState();
}

/// [ChatContextMenuPanel] 的状态实现，维护二级子菜单导航栈与键盘交互。
///
/// State for [ChatContextMenuPanel], managing the nested submenu stack and keyboard navigation.
class _ChatContextMenuPanelState extends State<ChatContextMenuPanel> {
  /// 当前已下钻的父级子菜单栈。
  ///
  /// Stack of active parent submenu actions.
  final List<ChatContextMenuAction> _submenuStack = <ChatContextMenuAction>[];

  /// 返回当前层级应展示的操作项列表。
  ///
  /// Returns the action list for the currently visible submenu level.
  List<ChatContextMenuAction> get _currentActions {
    if (_submenuStack.isEmpty) return widget.actions;
    return _submenuStack.last.subActions ?? const <ChatContextMenuAction>[];
  }

  /// 处理操作项激活：有子菜单则下钻入栈，否则执行回调并按配置自动关闭菜单。
  ///
  /// Handles activating [action], drilling into submenus or invoking its callback.
  ///
  /// **参数 / Parameters:**
  /// - [action]: 被激活的操作项 / The activated menu action.
  void _handleActionActivate(ChatContextMenuAction action) {
    if (action.hasSubActions) {
      setState(() {
        _submenuStack.add(action);
      });
      return;
    }
    action.onPressed?.call();
    if (action.autoDismiss) {
      widget.onDismiss?.call();
    }
  }

  /// 返回上一级菜单；若已在顶层则关闭整个菜单。
  ///
  /// Pops the top submenu level, or dismisses the menu when already at the root level.
  void _popSubmenu() {
    if (_submenuStack.isEmpty) {
      widget.onDismiss?.call();
      return;
    }
    setState(() {
      _submenuStack.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final List<ChatContextMenuAction> actions = _currentActions;
    final bool inSubmenu = _submenuStack.isNotEmpty;
    final ChatContextMenuPanelLayout effectiveLayout = inSubmenu
        ? ChatContextMenuPanelLayout.verticalList
        : widget.layout;
    final int safeColumns = widget.gridCrossAxisCount < 1 ? 1 : widget.gridCrossAxisCount;
    final int rowCount = (actions.length / safeColumns).ceil();

    final Widget activeBody = switch (effectiveLayout) {
      ChatContextMenuPanelLayout.grid => Column(
        key: ValueKey<String>('grid_${_submenuStack.length}'),
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int rowIndex = 0; rowIndex < rowCount; rowIndex++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int colIndex = 0; colIndex < safeColumns; colIndex++)
                  if (rowIndex * safeColumns + colIndex < actions.length)
                    SizedBox(
                      width: widget.gridItemWidth,
                      child: ChatContextMenuActionTile(
                        action: actions[rowIndex * safeColumns + colIndex],
                        layout: ChatContextMenuPanelLayout.grid,
                        autofocus: rowIndex == 0 && colIndex == 0,
                        onActivate: () =>
                            _handleActionActivate(actions[rowIndex * safeColumns + colIndex]),
                      ),
                    )
                  else
                    SizedBox(width: widget.gridItemWidth),
              ],
            ),
        ],
      ),
      ChatContextMenuPanelLayout.horizontalBar => SingleChildScrollView(
        key: ValueKey<String>('bar_${_submenuStack.length}'),
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < actions.length; i++) ...<Widget>[
              if (i > 0)
                Container(
                  width: theme.dividerThickness,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: theme.dividerColor,
                ),
              ChatContextMenuActionTile(
                action: actions[i],
                layout: ChatContextMenuPanelLayout.horizontalBar,
                autofocus: i == 0,
                onActivate: () => _handleActionActivate(actions[i]),
              ),
            ],
          ],
        ),
      ),
      ChatContextMenuPanelLayout.verticalList => ConstrainedBox(
        key: ValueKey<String>('list_${_submenuStack.length}'),
        constraints: BoxConstraints(minWidth: widget.listMinWidth, maxWidth: 260),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (inSubmenu) ...<Widget>[
                ChatContextMenuActionTile(
                  action: ChatContextMenuAction(
                    id: '__back__',
                    label: '${widget.backLabel} · ${_submenuStack.last.label}',
                    icon: CupertinoIcons.chevron_left,
                    autoDismiss: false,
                  ),
                  layout: ChatContextMenuPanelLayout.verticalList,
                  autofocus: true,
                  onActivate: _popSubmenu,
                ),
                Container(
                  height: theme.dividerThickness,
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  color: theme.dividerColor,
                ),
              ],
              for (int i = 0; i < actions.length; i++) ...<Widget>[
                if (i > 0 && actions[i].isDestructive && !actions[i - 1].isDestructive)
                  Container(
                    height: theme.dividerThickness,
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    color: theme.dividerColor,
                  ),
                ChatContextMenuActionTile(
                  action: actions[i],
                  layout: ChatContextMenuPanelLayout.verticalList,
                  autofocus: !inSubmenu && i == 0,
                  onActivate: () => _handleActionActivate(actions[i]),
                ),
              ],
            ],
          ),
        ),
      ),
    };

    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowRight): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowLeft): PreviousFocusIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (DismissIntent _) {
                if (_submenuStack.isNotEmpty) {
                  _popSubmenu();
                } else {
                  widget.onDismiss?.call();
                }
                return null;
              },
            ),
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: activeBody,
          ),
        ),
      ),
    );
  }
}
