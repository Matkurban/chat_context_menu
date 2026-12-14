import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:flutter/rendering.dart';

/// 菜单触发手势、竞技场优先级与路由行为配置。
///
/// Trigger gesture, gesture-arena priority, haptic feedback, and navigator routing configuration.
class ChatContextMenuTriggerConfig {
  /// 创建自定义菜单触发配置。
  ///
  /// Creates a custom context menu trigger configuration.
  ///
  /// **参数 / Parameters:**
  /// - [enableLongPress]: 是否允许长按触发菜单，默认 `true` / Whether long press triggers the menu, defaults to `true`.
  /// - [enableSecondaryTap]: 是否允许鼠标右键触发菜单，默认 `true` / Whether secondary click triggers the menu, defaults to `true`.
  /// - [enableTap]: 是否允许单击触发菜单，默认 `false` / Whether single tap triggers the menu, defaults to `false`.
  /// - [enableDoubleTap]: 是否允许双击触发菜单，默认 `false` / Whether double tap triggers the menu, defaults to `false`.
  /// - [childHitBehavior]: 菜单触发器与子组件的命中入场顺序，默认 [ChatContextMenuChildHitBehavior.menuFirst] / Arena entry priority relative to interactive children, defaults to [ChatContextMenuChildHitBehavior.menuFirst].
  /// - [hitTestBehavior]: 底层命中测试行为，默认 [HitTestBehavior.translucent] / Underlying render-box hit-test behavior, defaults to [HitTestBehavior.translucent].
  /// - [enableHapticFeedback]: 触发打开时是否提供轻触觉反馈，默认 `true` / Whether haptic feedback plays on activation, defaults to `true`.
  /// - [closeOthersOnOpen]: 打开前是否通过全局协调器关闭其他已打开菜单或选区，默认 `true` / Whether opening dismisses any other active menu or text selection, defaults to `true`.
  /// - [requestFocus]: 弹出路由时是否请求焦点，默认 `false` / Whether the menu route requests focus upon opening, defaults to `false`.
  /// - [useRootNavigator]: 是否推入根 Navigator（适用于嵌套多栏布局），默认 `false` / Whether to push the menu route onto the root navigator, defaults to `false`.
  const ChatContextMenuTriggerConfig({
    this.enableLongPress = true,
    this.enableSecondaryTap = true,
    this.enableTap = false,
    this.enableDoubleTap = false,
    this.childHitBehavior = ChatContextMenuChildHitBehavior.menuFirst,
    this.hitTestBehavior = HitTestBehavior.translucent,
    this.enableHapticFeedback = true,
    this.closeOthersOnOpen = true,
    this.requestFocus = false,
    this.useRootNavigator = false,
  });

  /// 聊天消息气泡推荐默认配置：启用长按与鼠标右键，放行单击给内部子按钮。
  ///
  /// Recommended chat bubble default: enables long-press and secondary click while letting single taps reach child buttons.
  ///
  /// **参数 / Parameters:**
  /// - [childHitBehavior]: 命中入场顺序，默认 [ChatContextMenuChildHitBehavior.menuFirst] / Arena entry priority.
  /// - [hitTestBehavior]: 命中测试行为，默认 [HitTestBehavior.translucent] / Hit-test behavior.
  /// - [enableHapticFeedback]: 是否启用触感反馈 / Whether haptic feedback is enabled.
  /// - [closeOthersOnOpen]: 打开时是否互斥关闭其他菜单 / Whether opening closes other active menus.
  /// - [requestFocus]: 是否请求焦点 / Whether the route requests focus.
  /// - [useRootNavigator]: 是否推入根 Navigator / Whether to use the root navigator.
  const ChatContextMenuTriggerConfig.chatDefault({
    this.childHitBehavior = ChatContextMenuChildHitBehavior.menuFirst,
    this.hitTestBehavior = HitTestBehavior.translucent,
    this.enableHapticFeedback = true,
    this.closeOthersOnOpen = true,
    this.requestFocus = false,
    this.useRootNavigator = false,
  }) : enableLongPress = true,
       enableSecondaryTap = true,
       enableTap = false,
       enableDoubleTap = false;

  /// 按钮单击弹菜单快捷配置：直接包裹 `IconButton`/`ElevatedButton` 等按钮时，单击直接弹出菜单且自动取消子按钮误触。
  ///
  /// Convenience preset for tap-triggered buttons: wrapping an `IconButton` or `ElevatedButton` opens the menu on single tap while cancelling child misfires.
  ///
  /// **参数 / Parameters:**
  /// - [enableSecondaryTap]: 是否同时响应右键，默认 `false` / Whether secondary click also opens the menu, defaults to `false`.
  /// - [childHitBehavior]: 命中入场顺序，默认 [ChatContextMenuChildHitBehavior.menuFirst] / Arena entry priority.
  /// - [hitTestBehavior]: 命中测试行为，默认 [HitTestBehavior.translucent] / Hit-test behavior.
  /// - [enableHapticFeedback]: 是否启用触感反馈，默认 `false` / Whether haptic feedback is enabled, defaults to `false`.
  /// - [closeOthersOnOpen]: 打开时是否互斥关闭其他菜单 / Whether opening closes other active menus.
  /// - [requestFocus]: 是否请求焦点 / Whether the route requests focus.
  /// - [useRootNavigator]: 是否推入根 Navigator / Whether to use the root navigator.
  const ChatContextMenuTriggerConfig.tap({
    this.enableSecondaryTap = false,
    this.childHitBehavior = ChatContextMenuChildHitBehavior.menuFirst,
    this.hitTestBehavior = HitTestBehavior.translucent,
    this.enableHapticFeedback = false,
    this.closeOthersOnOpen = true,
    this.requestFocus = false,
    this.useRootNavigator = false,
  }) : enableLongPress = false,
       enableTap = true,
       enableDoubleTap = false;

  /// 是否启用长按触发。
  ///
  /// Whether long-press activation is enabled.
  final bool enableLongPress;

  /// 是否启用鼠标右键（次键）触发。
  ///
  /// Whether secondary-button (right-click) activation is enabled.
  final bool enableSecondaryTap;

  /// 是否启用主按键单击触发。
  ///
  /// Whether primary single-tap activation is enabled.
  final bool enableTap;

  /// 是否启用主按键双击触发。
  ///
  /// Whether primary double-tap activation is enabled.
  final bool enableDoubleTap;

  /// 触发器与子组件的命中测试及竞技场优先级策略。
  ///
  /// Hit-test and gesture-arena priority policy relative to interactive children.
  final ChatContextMenuChildHitBehavior childHitBehavior;

  /// 底层命中测试行为。
  ///
  /// Hit-test behavior of the underlying trigger render box.
  final HitTestBehavior hitTestBehavior;

  /// 打开菜单时是否触发触感反馈。
  ///
  /// Whether haptic feedback is triggered when the menu opens.
  final bool enableHapticFeedback;

  /// 打开新菜单时是否自动关闭全局其他激活中的菜单或文本选区。
  ///
  /// Whether opening this menu dismisses any other active menu or text selection globally.
  final bool closeOthersOnOpen;

  /// 弹出路由时是否获取焦点。
  ///
  /// Whether the modal route requests focus when pushed.
  final bool requestFocus;

  /// 是否把菜单路由推到根 Navigator。
  ///
  /// Whether to push the menu route onto the root [Navigator].
  final bool useRootNavigator;

  /// 当前是否至少启用了一种自动触发手势。
  ///
  /// Whether at least one automatic gesture trigger is enabled.
  bool get hasAnyGestureTrigger =>
      enableLongPress || enableSecondaryTap || enableTap || enableDoubleTap;

  /// 复制并覆盖部分字段生成新的触发配置。
  ///
  /// Returns a copy of this configuration with selected fields overridden.
  ///
  /// **参数 / Parameters:**
  /// - [enableLongPress]: 新的长按开关 / New long-press flag.
  /// - [enableSecondaryTap]: 新的右键开关 / New secondary-tap flag.
  /// - [enableTap]: 新的单击开关 / New single-tap flag.
  /// - [enableDoubleTap]: 新的双击开关 / New double-tap flag.
  /// - [childHitBehavior]: 新的子组件命中优先级 / New child hit behavior.
  /// - [hitTestBehavior]: 新的命中测试行为 / New hit-test behavior.
  /// - [enableHapticFeedback]: 新的触感反馈开关 / New haptic feedback flag.
  /// - [closeOthersOnOpen]: 新的全局互斥开关 / New close-others flag.
  /// - [requestFocus]: 新的焦点请求开关 / New request-focus flag.
  /// - [useRootNavigator]: 新的根路由开关 / New root-navigator flag.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuTriggerConfig] 实例 / A new [ChatContextMenuTriggerConfig] instance.
  ChatContextMenuTriggerConfig copyWith({
    bool? enableLongPress,
    bool? enableSecondaryTap,
    bool? enableTap,
    bool? enableDoubleTap,
    ChatContextMenuChildHitBehavior? childHitBehavior,
    HitTestBehavior? hitTestBehavior,
    bool? enableHapticFeedback,
    bool? closeOthersOnOpen,
    bool? requestFocus,
    bool? useRootNavigator,
  }) {
    return ChatContextMenuTriggerConfig(
      enableLongPress: enableLongPress ?? this.enableLongPress,
      enableSecondaryTap: enableSecondaryTap ?? this.enableSecondaryTap,
      enableTap: enableTap ?? this.enableTap,
      enableDoubleTap: enableDoubleTap ?? this.enableDoubleTap,
      childHitBehavior: childHitBehavior ?? this.childHitBehavior,
      hitTestBehavior: hitTestBehavior ?? this.hitTestBehavior,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      closeOthersOnOpen: closeOthersOnOpen ?? this.closeOthersOnOpen,
      requestFocus: requestFocus ?? this.requestFocus,
      useRootNavigator: useRootNavigator ?? this.useRootNavigator,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuTriggerConfig &&
        other.enableLongPress == enableLongPress &&
        other.enableSecondaryTap == enableSecondaryTap &&
        other.enableTap == enableTap &&
        other.enableDoubleTap == enableDoubleTap &&
        other.childHitBehavior == childHitBehavior &&
        other.hitTestBehavior == hitTestBehavior &&
        other.enableHapticFeedback == enableHapticFeedback &&
        other.closeOthersOnOpen == closeOthersOnOpen &&
        other.requestFocus == requestFocus &&
        other.useRootNavigator == useRootNavigator;
  }

  @override
  int get hashCode => Object.hash(
    enableLongPress,
    enableSecondaryTap,
    enableTap,
    enableDoubleTap,
    childHitBehavior,
    hitTestBehavior,
    enableHapticFeedback,
    closeOthersOnOpen,
    requestFocus,
    useRootNavigator,
  );
}
