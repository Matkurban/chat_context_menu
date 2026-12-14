import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:chat_context_menu/src/gesture/render_menu_trigger_box.dart';
import 'package:flutter/widgets.dart';

/// 挂载 [RenderMenuTriggerBox] 的极轻量触发监听组件，在闲置状态下零额外渲染层或手势识别器分配。
///
/// Lightweight single-child render-object widget hosting [RenderMenuTriggerBox] with zero idle gesture-recognizer or layer allocations.
class MenuTriggerListener extends SingleChildRenderObjectWidget {
  /// 创建一个菜单触发监听组件。
  ///
  /// Creates a [MenuTriggerListener].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [childHitBehavior]: 菜单触发器与子组件的命中测试入场优先级，默认 [ChatContextMenuChildHitBehavior.menuFirst] / Hit-test arena entry priority relative to children.
  /// - [behavior]: 底层命中测试行为，默认 [HitTestBehavior.translucent] / Underlying hit-test behavior.
  /// - [scaleAnimation]: 可选的锚点渲染层中心缩放动画 / Optional render-layer center scale animation.
  /// - [onTriggerPointerDown]: 未被内层菜单接管的按压事件回调 / Callback invoked on pointer down when not superseded by a nested menu.
  /// - [child]: 被包裹的子组件 / The wrapped child widget.
  const MenuTriggerListener({
    super.key,
    this.childHitBehavior = ChatContextMenuChildHitBehavior.menuFirst,
    this.behavior = HitTestBehavior.translucent,
    this.scaleAnimation,
    this.onTriggerPointerDown,
    required super.child,
  });

  /// 菜单触发器与子组件之间的命中测试优先级 / Hit-test priority between the menu trigger and interactive descendants.
  final ChatContextMenuChildHitBehavior childHitBehavior;

  /// 底层渲染盒命中测试行为 / Underlying render-box hit-test behavior.
  final HitTestBehavior behavior;

  /// 可选的锚点渲染层中心缩放动画 / Optional render-layer center scale animation.
  final Animation<double>? scaleAnimation;

  /// 收到有效按压事件时用于按需懒投递手势识别器的回调 / Callback invoked on valid pointer-down events for lazy gesture dispatch.
  final ValueChanged<PointerDownEvent>? onTriggerPointerDown;

  @override
  RenderMenuTriggerBox createRenderObject(BuildContext context) {
    return RenderMenuTriggerBox(
      childHitBehavior: childHitBehavior,
      behavior: behavior,
      scaleAnimation: scaleAnimation,
      onTriggerPointerDown: onTriggerPointerDown,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderMenuTriggerBox renderObject) {
    renderObject
      ..childHitBehavior = childHitBehavior
      ..behavior = behavior
      ..scaleAnimation = scaleAnimation
      ..onTriggerPointerDown = onTriggerPointerDown;
  }
}
