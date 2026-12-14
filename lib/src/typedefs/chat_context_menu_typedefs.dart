import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:flutter/widgets.dart';

/// 兼容老版本三参构建器的锚点子组件构建回调类型。
///
/// Anchor widget builder callback compatible with the legacy 3-argument builder pattern.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [showMenu]: 手动打开菜单的回调 / Callback to open the context menu programmatically.
/// - [hideMenu]: 手动关闭菜单的回调 / Callback to dismiss the context menu programmatically.
///
/// **返回值 / Returns:**
/// - 锚点子组件 / The anchor [Widget].
typedef ContextMenuAnchorBuilder = Widget Function(
  BuildContext context,
  VoidCallback showMenu,
  VoidCallback hideMenu,
);

/// 上下文菜单自定义内容构建回调类型。
///
/// Custom menu content builder callback for `ChatContextMenu`.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [hideMenu]: 关闭菜单并可选回传结果的回调 / Callback to dismiss the menu with an optional result.
///
/// **返回值 / Returns:**
/// - 菜单内容组件 / The custom menu content [Widget].
typedef ContextMenuBuilder = Widget Function(BuildContext context, VoidCallback hideMenu);

/// 超长锚点在视口空间不足时使用的限高可滚动预览卡片内容构建回调类型。
///
/// Preview card content builder callback invoked only when an oversized anchor lacks external viewport space for the menu.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
///
/// **返回值 / Returns:**
/// - 展示在限高滚动预览卡片内的组件 / The preview widget displayed inside the height-capped scrollable preview card.
typedef ContextMenuPreviewBuilder = Widget Function(BuildContext context);

/// 可选择文本的自定义菜单内容构建回调类型。
///
/// Custom menu content builder callback for `ChatSelectableText`.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [selectedText]: 当前选中的纯文本 / Currently selected plain text.
/// - [hideMenu]: 关闭选区与菜单的回调 / Callback to dismiss the selection and menu.
/// - [selectAll]: 选中全部文本的回调 / Callback to select all text.
///
/// **返回值 / Returns:**
/// - 菜单内容组件 / The custom menu content [Widget].
typedef SelectableTextMenuBuilder = Widget Function(
  BuildContext context,
  String selectedText,
  VoidCallback hideMenu,
  VoidCallback selectAll,
);

/// 可选择文本的结构化操作项动态构建回调类型。
///
/// Structured action list builder callback for `ChatSelectableText`.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [selectedText]: 当前选中的纯文本 / Currently selected plain text.
/// - [hideMenu]: 关闭选区与菜单的回调 / Callback to dismiss the selection and menu.
/// - [selectAll]: 选中全部文本的回调 / Callback to select all text.
///
/// **返回值 / Returns:**
/// - 当前选区对应的操作项列表 / The list of [ChatContextMenuAction] items for the current selection.
typedef SelectableTextActionsBuilder = List<ChatContextMenuAction> Function(
  BuildContext context,
  String selectedText,
  VoidCallback hideMenu,
  VoidCallback selectAll,
);

/// 统一的 6 参自定义菜单过渡动画构建回调类型（同时适用于路由菜单与可选择文本菜单）。
///
/// Unified 6-parameter custom transition builder callback shared by both route-based menus and selectable text menus.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [animation]: 菜单进入/退出主动画 / Primary entrance/exit animation.
/// - [secondaryAnimation]: 路由次级动画（可选择文本菜单中为恒定 0 动画） / Secondary route animation (always dismissed for selectable text menus).
/// - [centerOffset]: 菜单或锚点在所属 Overlay 坐标系中的中心点 / Center point in the hosting overlay coordinate space.
/// - [alignment]: 对应 Overlay 尺寸归一化后的对齐锚点 / Normalized alignment relative to the hosting overlay size.
/// - [child]: 待执行动画的菜单组件 / The menu widget to animate.
///
/// **返回值 / Returns:**
/// - 应用自定义过渡效果后的组件，返回 `null` 时回退到默认动画 / Animated widget, or `null` to fall back to the default transition.
typedef ChatContextMenuTransitionBuilder = Widget? Function(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Offset centerOffset,
  Alignment alignment,
  Widget child,
);

/// 二级子菜单层级切换自定义过渡动画构建器回调。
///
/// Custom transition builder callback for nested submenu level navigation.
///
/// **参数 / Parameters:**
/// - [context]: 构建上下文 / Build context.
/// - [animation]: 当前子组件驱动的进入或退出动画 / Primary entrance or exit animation driving [child].
/// - [isForward]: 是否正在向下钻取进入子菜单（`false` 表示返回上一级） / Whether navigating forward into a submenu (`false` when popping back).
/// - [isIncoming]: 当前 [child] 是否为新切入的层级组件 / Whether [child] is the incoming level widget.
/// - [child]: 待执行切换动画的层级内容组件 / The menu level widget to animate.
///
/// **返回值 / Returns:**
/// - 应用过渡效果后的组件 / The animated widget.
typedef ChatContextMenuSubmenuTransitionBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
  bool isForward,
  bool isIncoming,
  Widget child,
);
