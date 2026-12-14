import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_panel_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级预设菜单中的单个可交互操作项组件，支持宫格、纵向列表与横向工具栏三种排版、键盘聚焦激活、角标、快捷键提示、级联展开高亮与悬停事件透传。
///
/// Interactive action tile supporting grid, vertical list, and horizontal bar layouts with hover/focus/pressed/cascading-highlighted states, keyboard activation, badges, shortcut labels, and submenu indicators.
class ChatContextMenuActionTile extends StatefulWidget {
  /// 创建一个菜单操作项组件。
  ///
  /// Creates a [ChatContextMenuActionTile].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [action]: 操作项数据模型 / Action data model.
  /// - [layout]: 当前面板排版样式 / Layout mode of the enclosing panel.
  /// - [onActivate]: 点击或键盘确认激活该项时的回调 / Callback invoked when the tile is tapped or activated via keyboard.
  /// - [onActivateWithContext]: 可选带自身 [BuildContext] 的激活回调（用于级联子面板定位） / Optional activation callback providing this tile's [BuildContext] for cascading submenu anchoring.
  /// - [onHoverChanged]: 可选鼠标悬停状态变化回调（附带自身 [BuildContext]） / Optional hover state callback with this tile's [BuildContext].
  /// - [isHighlighted]: 是否保持高亮态（例如级联子面板已展开时的父行高亮） / Whether to keep this tile visually highlighted (e.g. while its cascading submenu is open).
  /// - [autofocus]: 是否默认获取初始键盘焦点 / Whether this tile requests autofocus on mount.
  const ChatContextMenuActionTile({
    super.key,
    required this.action,
    required this.layout,
    required this.onActivate,
    this.onActivateWithContext,
    this.onHoverChanged,
    this.isHighlighted = false,
    this.autofocus = false,
  });

  /// 操作项数据模型 / Action data model.
  final ChatContextMenuAction action;

  /// 当前面板的排版模式 / Layout mode of the enclosing panel.
  final ChatContextMenuPanelLayout layout;

  /// 激活该操作项时执行的回调 / Callback triggered when this tile is activated.
  final VoidCallback onActivate;

  /// 可选带当前操作项上下文的激活回调 / Optional activation callback providing the tile's [BuildContext].
  final ValueChanged<BuildContext>? onActivateWithContext;

  /// 可选鼠标悬停状态变化回调 / Optional hover state change callback with the tile's [BuildContext].
  final void Function(bool isHovered, BuildContext tileContext)? onHoverChanged;

  /// 是否保持外部驱动的高亮状态 / Whether an external highlight state (such as an open cascading submenu) is active.
  final bool isHighlighted;

  /// 是否请求初始键盘焦点 / Whether this tile should request autofocus.
  final bool autofocus;

  @override
  State<ChatContextMenuActionTile> createState() => _ChatContextMenuActionTileState();
}

/// [ChatContextMenuActionTile] 的状态实现，管理悬停、按压与焦点高亮状态。
///
/// State for [ChatContextMenuActionTile], managing hover, pressed, and focus highlights.
class _ChatContextMenuActionTileState extends State<ChatContextMenuActionTile> {
  /// 鼠标指针是否正悬停在操作项上 / Whether a pointer is currently hovering over this tile.
  bool _hovered = false;

  /// 操作项是否正处于按压态 / Whether this tile is currently pressed.
  bool _pressed = false;

  /// 操作项是否持有键盘焦点 / Whether this tile currently holds keyboard focus.
  bool _focused = false;

  /// 在操作项可用时触发激活回调 / Invokes activation callbacks when enabled.
  void _trigger() {
    if (!widget.action.isEnabled) return;
    widget.onActivateWithContext?.call(context);
    widget.onActivate();
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final ChatContextMenuAction action = widget.action;
    final bool enabled = action.isEnabled;

    final Color foregroundColor = !enabled
        ? theme.disabledColor
        : action.isDestructive
        ? theme.destructiveColor
        : theme.textColor;

    final Color iconColor = !enabled
        ? theme.disabledColor
        : action.isDestructive
        ? theme.destructiveColor
        : theme.iconColor;

    final Color backgroundColor = !enabled
        ? const Color(0x00000000)
        : _pressed
        ? theme.pressedColor
        : (_hovered || _focused || widget.isHighlighted)
        ? theme.hoverColor
        : const Color(0x00000000);

    final Widget? iconContent =
        action.iconWidget ??
        (action.icon != null ? Icon(action.icon, size: theme.iconSize, color: iconColor) : null);

    final TextStyle resolvedLabelStyle = theme.labelStyle.copyWith(color: foregroundColor);
    final TextStyle resolvedGridLabelStyle = theme.gridLabelStyle.copyWith(color: foregroundColor);
    final TextStyle resolvedBadgeStyle = theme.badgeTextStyle.copyWith(
      color: theme.badgeTextStyle.color ?? theme.badgeTextColor,
    );

    final Widget content = switch (widget.layout) {
      ChatContextMenuPanelLayout.grid => Padding(
        padding: panel.gridTilePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (iconContent != null)
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  iconContent,
                  if (action.badge != null && action.badge!.isNotEmpty)
                    Positioned(
                      right: panel.gridBadgeOffset.dx,
                      top: panel.gridBadgeOffset.dy,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.badgeBackgroundColor,
                          borderRadius: theme.badgeBorderRadius,
                        ),
                        child: Padding(
                          padding: panel.gridBadgePadding,
                          child: Text(action.badge!, style: resolvedBadgeStyle),
                        ),
                      ),
                    ),
                ],
              ),
            if (iconContent != null) SizedBox(height: panel.gridIconLabelSpacing),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: resolvedGridLabelStyle,
            ),
          ],
        ),
      ),
      ChatContextMenuPanelLayout.horizontalBar => Padding(
        padding: panel.horizontalTilePadding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (iconContent != null) ...<Widget>[
              iconContent,
              SizedBox(width: panel.horizontalIconLabelSpacing),
            ],
            Text(action.label, maxLines: 1, style: resolvedLabelStyle),
            if (action.hasSubActions) ...<Widget>[
              SizedBox(width: panel.horizontalSubmenuIndicatorSpacing),
              Icon(
                CupertinoIcons.chevron_right,
                size: theme.submenuIndicatorSize,
                color: theme.secondaryTextColor,
              ),
            ],
          ],
        ),
      ),
      ChatContextMenuPanelLayout.verticalList => Padding(
        padding: panel.verticalTilePadding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (iconContent != null) ...<Widget>[
              iconContent,
              SizedBox(width: panel.verticalIconLabelSpacing),
            ],
            Expanded(
              child: Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: resolvedLabelStyle,
              ),
            ),
            if (action.badge != null && action.badge!.isNotEmpty) ...<Widget>[
              SizedBox(width: panel.verticalBadgeSpacing),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.badgeBackgroundColor,
                  borderRadius: theme.badgeBorderRadius,
                ),
                child: Padding(
                  padding: panel.verticalBadgePadding,
                  child: Text(action.badge!, style: resolvedBadgeStyle),
                ),
              ),
            ],
            if (action.shortcutLabel != null && action.shortcutLabel!.isNotEmpty) ...<Widget>[
              SizedBox(width: panel.verticalShortcutSpacing),
              Text(
                action.shortcutLabel!,
                style: theme.shortcutStyle.copyWith(color: theme.secondaryTextColor),
              ),
            ],
            if (action.hasSubActions) ...<Widget>[
              SizedBox(width: panel.verticalSubmenuIndicatorSpacing),
              Icon(
                CupertinoIcons.chevron_right,
                size: theme.submenuIndicatorSize,
                color: theme.secondaryTextColor,
              ),
            ],
          ],
        ),
      ),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: action.label,
      child: FocusableActionDetector(
        enabled: enabled,
        autofocus: widget.autofocus,
        mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent _) => _trigger(),
          ),
        },
        child: MouseRegion(
          onEnter: enabled && widget.onHoverChanged != null
              ? (_) => widget.onHoverChanged!(true, context)
              : null,
          onExit: enabled && widget.onHoverChanged != null
              ? (_) => widget.onHoverChanged!(false, context)
              : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
            onTap: enabled ? _trigger : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: theme.tileBorderRadius,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
