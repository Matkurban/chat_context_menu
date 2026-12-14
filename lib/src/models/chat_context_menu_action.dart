import 'package:flutter/widgets.dart';

/// 企业级预设菜单中的单个操作项数据模型。
///
/// Immutable data model representing a single action item inside the built-in context menu panel.
class ChatContextMenuAction {
  /// 创建一个菜单操作项。
  ///
  /// Creates a context menu action item.
  ///
  /// **参数 / Parameters:**
  /// - [id]: 可选的唯一业务标识 / Optional unique business identifier.
  /// - [label]: 操作项显示文案 / Display label for the action.
  /// - [icon]: 可选的图标数据 / Optional [IconData] glyph.
  /// - [iconWidget]: 可选的自定义图标组件（优先于 [icon]） / Optional custom icon widget (takes precedence over [icon]).
  /// - [shortcutLabel]: 可选的桌面快捷键提示文本（如 `⌘C`） / Optional desktop shortcut hint label (e.g. `⌘C`).
  /// - [badge]: 可选的右侧角标文本（如 `NEW` 或未读数字） / Optional trailing badge label.
  /// - [isDestructive]: 是否为危险操作（如删除、撤回，启用危险高亮色） / Whether this action is destructive and styled with destructive emphasis.
  /// - [isEnabled]: 是否可交互，默认 `true` / Whether this action is enabled, defaults to `true`.
  /// - [autoDismiss]: 点击执行后是否自动关闭菜单，默认 `true` / Whether tapping this action automatically dismisses the menu, defaults to `true`.
  /// - [onPressed]: 点击回调 / Tap callback invoked when the action is triggered.
  /// - [subActions]: 可选的二级子菜单操作项列表，非空时支持平滑下钻 / Optional nested submenu actions supporting drill-down navigation.
  const ChatContextMenuAction({
    this.id,
    required this.label,
    this.icon,
    this.iconWidget,
    this.shortcutLabel,
    this.badge,
    this.isDestructive = false,
    this.isEnabled = true,
    this.autoDismiss = true,
    this.onPressed,
    this.subActions,
  });

  /// 操作项可选唯一标识。
  ///
  /// Optional unique identifier of the action.
  final String? id;

  /// 操作项显示文案。
  ///
  /// Visible label text of the action.
  final String label;

  /// 可选的矢量图标数据。
  ///
  /// Optional icon glyph data.
  final IconData? icon;

  /// 可选的自定义图标组件（设置时优先于 [icon] 渲染）。
  ///
  /// Optional custom icon widget rendered instead of [icon] when provided.
  final Widget? iconWidget;

  /// 可选的快捷键提示文案（在纵向列表布局右侧展示）。
  ///
  /// Optional keyboard shortcut hint shown on the trailing side in vertical list layout.
  final String? shortcutLabel;

  /// 可选的角标文案（如数字提示或新功能标签）。
  ///
  /// Optional badge text rendered beside the action.
  final String? badge;

  /// 是否标记为危险操作（如删除、举报），将以主题危险色高亮显示。
  ///
  /// Whether this action is destructive (e.g. delete or report) and rendered with the theme's destructive color.
  final bool isDestructive;

  /// 操作项是否启用；为 `false` 时呈禁用态且不可点击。
  ///
  /// Whether this action is enabled; disabled actions are visually dimmed and ignore taps.
  final bool isEnabled;

  /// 点击该操作项后是否自动关闭菜单；有二级子菜单时仅执行下钻而不关闭。
  ///
  /// Whether invoking this action automatically dismisses the menu; actions with [subActions] drill down instead of dismissing.
  final bool autoDismiss;

  /// 操作项被点击或通过键盘激活时触发的回调。
  ///
  /// Callback invoked when this action is tapped or activated via keyboard.
  final VoidCallback? onPressed;

  /// 可选的二级子菜单操作项列表；非空时在面板中可点击下钻并支持返回上级。
  ///
  /// Optional nested submenu actions; when non-empty, tapping drills down into the submenu with a back control.
  final List<ChatContextMenuAction>? subActions;

  /// 当前操作项是否包含非空的二级子菜单。
  ///
  /// Whether this action has a non-empty list of nested [subActions].
  bool get hasSubActions => subActions != null && subActions!.isNotEmpty;

  /// 复制并覆盖部分字段生成新的操作项实例。
  ///
  /// Returns a copy of this action with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [id]: 新的唯一标识 / New identifier.
  /// - [label]: 新的显示文案 / New label.
  /// - [icon]: 新的图标数据 / New icon data.
  /// - [iconWidget]: 新的自定义图标组件 / New custom icon widget.
  /// - [shortcutLabel]: 新的快捷键提示 / New shortcut label.
  /// - [badge]: 新的角标文案 / New badge text.
  /// - [isDestructive]: 新的危险态标记 / New destructive flag.
  /// - [isEnabled]: 新的启用状态 / New enabled state.
  /// - [autoDismiss]: 新的自动关闭配置 / New auto-dismiss flag.
  /// - [onPressed]: 新的点击回调 / New tap callback.
  /// - [subActions]: 新的二级子菜单列表 / New submenu actions list.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuAction] 实例 / A new [ChatContextMenuAction] instance.
  ChatContextMenuAction copyWith({
    String? id,
    String? label,
    IconData? icon,
    Widget? iconWidget,
    String? shortcutLabel,
    String? badge,
    bool? isDestructive,
    bool? isEnabled,
    bool? autoDismiss,
    VoidCallback? onPressed,
    List<ChatContextMenuAction>? subActions,
  }) {
    return ChatContextMenuAction(
      id: id ?? this.id,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      iconWidget: iconWidget ?? this.iconWidget,
      shortcutLabel: shortcutLabel ?? this.shortcutLabel,
      badge: badge ?? this.badge,
      isDestructive: isDestructive ?? this.isDestructive,
      isEnabled: isEnabled ?? this.isEnabled,
      autoDismiss: autoDismiss ?? this.autoDismiss,
      onPressed: onPressed ?? this.onPressed,
      subActions: subActions ?? this.subActions,
    );
  }
}
