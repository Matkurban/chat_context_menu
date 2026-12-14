import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_panel_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_action_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级预设菜单操作面板，支持宫格（`grid`）、纵向列表（`verticalList`）与横向工具栏（`horizontalBar`）布局、键盘方向键导航、`Escape` 关闭以及带方向感知滑移淡变与平滑形变的二级 `subActions` 导航。
///
/// Enterprise built-in action panel supporting `grid`, `verticalList`, and `horizontalBar` layouts, keyboard traversal, `Escape` dismissal, and direction-aware animated drill-down with smooth size morphing for nested `subActions`.
class ChatContextMenuPanel extends StatefulWidget {
  /// 创建一个预设菜单操作面板。
  ///
  /// Creates a [ChatContextMenuPanel].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [actions]: 顶层操作项列表 / Top-level list of menu actions.
  /// - [layout]: 面板排版样式，默认 [ChatContextMenuPanelLayout.grid] / Layout mode, defaults to [ChatContextMenuPanelLayout.grid].
  /// - [gridCrossAxisCount]: 可选宫格每行列数；为空时继承 `panelTheme.gridCrossAxisCount` / Optional grid column count; inherits `panelTheme` when null.
  /// - [gridItemWidth]: 可选宫格单项宽度；为空时继承 `panelTheme.gridItemWidth` / Optional grid cell width; inherits `panelTheme` when null.
  /// - [listMinWidth]: 可选纵向列表最小宽度；为空时继承 `panelTheme.listMinWidth` / Optional vertical list minimum width; inherits `panelTheme` when null.
  /// - [listMaxWidth]: 可选纵向列表最大宽度；为空时继承 `panelTheme.listMaxWidth` / Optional vertical list maximum width; inherits `panelTheme` when null.
  /// - [backLabel]: 可选二级子菜单顶部返回按钮前缀文案；为空时继承 `panelTheme.backLabel` / Optional submenu back label; inherits `panelTheme` when null.
  /// - [sizeAlignment]: 容器形变与切换栈的锚点对齐基准，默认 [Alignment.topLeft] / Anchor alignment for container size morphing and switcher stacking.
  /// - [submenuTransitionBuilder]: 可选二级菜单切换自定义过渡构建器，优先于 `motionTheme.submenuTransitionBuilder` / Optional custom transition builder for submenu navigation.
  /// - [onDismiss]: 执行带 `autoDismiss: true` 的操作项或按 `Escape` 时调用的关闭回调 / Callback invoked to dismiss the menu on auto-dismiss actions or `Escape`.
  const ChatContextMenuPanel({
    super.key,
    required this.actions,
    this.layout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.gridItemWidth,
    this.listMinWidth,
    this.listMaxWidth,
    this.backLabel,
    this.sizeAlignment = Alignment.topLeft,
    this.submenuTransitionBuilder,
    this.onDismiss,
  });

  /// 顶层菜单操作项列表 / Top-level action items.
  final List<ChatContextMenuAction> actions;

  /// 菜单面板布局样式 / Panel layout style.
  final ChatContextMenuPanelLayout layout;

  /// 可选宫格布局每行列数 / Optional number of columns per row in grid layout.
  final int? gridCrossAxisCount;

  /// 可选宫格布局单项宽度 / Optional logical width of each grid cell.
  final double? gridItemWidth;

  /// 可选纵向列表布局最小宽度 / Optional minimum logical width of vertical list layout.
  final double? listMinWidth;

  /// 可选纵向列表布局最大宽度 / Optional maximum logical width of vertical list layout.
  final double? listMaxWidth;

  /// 可选二级子菜单返回项的文案前缀 / Optional back navigation label prefix inside nested submenus.
  final String? backLabel;

  /// 容器形变与切换栈的锚点对齐基准 / Anchor alignment for [AnimatedSize] and [AnimatedSwitcher] stack.
  final Alignment sizeAlignment;

  /// 单点覆盖的二级子菜单切换过渡构建器 / Per-panel custom transition builder for submenu level switching.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 关闭菜单回调 / Callback to dismiss the enclosing context menu.
  final VoidCallback? onDismiss;

  @override
  State<ChatContextMenuPanel> createState() => _ChatContextMenuPanelState();
}

/// [ChatContextMenuPanel] 的状态实现，维护二级子菜单导航栈、导航方向与键盘交互。
///
/// State for [ChatContextMenuPanel], managing nested submenu navigation stack, direction, and keyboard traversal.
class _ChatContextMenuPanelState extends State<ChatContextMenuPanel> {
  /// 当前已下钻的父级子菜单栈 / Stack of active parent submenu actions.
  final List<ChatContextMenuAction> _submenuStack = <ChatContextMenuAction>[];

  /// 最近一次层级切换是否为向前下钻（`false` 表示返回上一级） / Whether the latest level transition navigates forward into a submenu.
  bool _isNavigatingForward = true;

  /// 返回当前层级应展示的操作项列表 / Returns the action list for the currently visible submenu level.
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
        _isNavigatingForward = true;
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
      _isNavigatingForward = false;
      _submenuStack.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final ChatContextMenuMotionThemeData motion = theme.motionTheme;

    final List<ChatContextMenuAction> actions = _currentActions;
    final bool inSubmenu = _submenuStack.isNotEmpty;
    final ChatContextMenuPanelLayout effectiveLayout = inSubmenu
        ? ChatContextMenuPanelLayout.verticalList
        : widget.layout;
    final int resolvedColumns = widget.gridCrossAxisCount ?? panel.gridCrossAxisCount;
    final int safeColumns = resolvedColumns < 1 ? 1 : resolvedColumns;
    final double resolvedGridItemWidth = widget.gridItemWidth ?? panel.gridItemWidth;
    final double resolvedListMinWidth = widget.listMinWidth ?? panel.listMinWidth;
    final double resolvedListMaxWidth = widget.listMaxWidth ?? panel.listMaxWidth;
    final String resolvedBackLabel = widget.backLabel ?? panel.backLabel;
    final int rowCount = (actions.length / safeColumns).ceil();

    final ValueKey<String> activeKey = ValueKey<String>(
      '${effectiveLayout.name}_${_submenuStack.map((ChatContextMenuAction a) => a.id).join('/')}',
    );

    final Widget activeBody = switch (effectiveLayout) {
      ChatContextMenuPanelLayout.grid => Column(
        key: activeKey,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int rowIndex = 0; rowIndex < rowCount; rowIndex++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (int colIndex = 0; colIndex < safeColumns; colIndex++)
                  if (rowIndex * safeColumns + colIndex < actions.length)
                    SizedBox(
                      width: resolvedGridItemWidth,
                      child: ChatContextMenuActionTile(
                        action: actions[rowIndex * safeColumns + colIndex],
                        layout: ChatContextMenuPanelLayout.grid,
                        autofocus: rowIndex == 0 && colIndex == 0,
                        onActivate: () =>
                            _handleActionActivate(actions[rowIndex * safeColumns + colIndex]),
                      ),
                    )
                  else
                    SizedBox(width: resolvedGridItemWidth),
              ],
            ),
        ],
      ),
      ChatContextMenuPanelLayout.horizontalBar => SingleChildScrollView(
        key: activeKey,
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
                autofocus: i == 0,
                onActivate: () => _handleActionActivate(actions[i]),
              ),
            ],
          ],
        ),
      ),
      ChatContextMenuPanelLayout.verticalList => ConstrainedBox(
        key: activeKey,
        constraints: BoxConstraints(
          minWidth: resolvedListMinWidth,
          maxWidth: resolvedListMaxWidth >= resolvedListMinWidth
              ? resolvedListMaxWidth
              : resolvedListMinWidth,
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
                      label: '$resolvedBackLabel · ${_submenuStack.last.label}',
                      icon: CupertinoIcons.chevron_left,
                      autoDismiss: false,
                    ),
                    layout: ChatContextMenuPanelLayout.verticalList,
                    autofocus: true,
                    onActivate: _popSubmenu,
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
                    autofocus: !inSubmenu && i == 0,
                    onActivate: () => _handleActionActivate(actions[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    };

    final ChatContextMenuSubmenuTransitionBuilder? effectiveTransitionBuilder =
        widget.submenuTransitionBuilder ?? motion.submenuTransitionBuilder;
    final double rtlSign =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) == TextDirection.rtl ? -1.0 : 1.0;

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
          child: AnimatedSize(
            duration: motion.submenuSizeDuration,
            reverseDuration: motion.submenuSizeDuration,
            curve: motion.submenuSizeCurve,
            alignment: widget.sizeAlignment,
            clipBehavior: Clip.hardEdge,
            child: AnimatedSwitcher(
              duration: motion.submenuTransitionDuration,
              reverseDuration:
                  motion.submenuReverseTransitionDuration ?? motion.submenuTransitionDuration,
              switchInCurve: motion.submenuInCurve,
              switchOutCurve: motion.submenuOutCurve,
              layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                return Stack(
                  alignment: widget.sizeAlignment,
                  clipBehavior: Clip.none,
                  children: <Widget>[...previousChildren, ?currentChild],
                );
              },
              transitionBuilder: (Widget child, Animation<double> animation) {
                final bool isIncoming = child.key == activeKey;
                if (effectiveTransitionBuilder != null) {
                  return effectiveTransitionBuilder(
                    context,
                    animation,
                    _isNavigatingForward,
                    isIncoming,
                    child,
                  );
                }
                final double forwardSign = (_isNavigatingForward ? 1.0 : -1.0) * rtlSign;
                final double slide = motion.submenuSlideOffset;
                final double beginDx = isIncoming ? forwardSign * slide : -forwardSign * slide;
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(beginDx, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: activeBody,
            ),
          ),
        ),
      ),
    );
  }
}
