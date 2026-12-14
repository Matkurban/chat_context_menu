import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_hit_test_entry.dart';
import 'package:flutter/rendering.dart';

/// 控制菜单触发器与子组件（如 Button）命中测试入场顺序及嵌套菜单自动让位的底层代理渲染对象。
///
/// Low-level proxy render box controlling gesture-arena entry order between the menu trigger and interactive descendants, with automatic innermost nesting precedence.
class RenderMenuTriggerBox extends RenderProxyBox {
  /// 创建一个菜单触发渲染代理对象。
  ///
  /// Creates a [RenderMenuTriggerBox].
  ///
  /// **参数 / Parameters:**
  /// - [childHitBehavior]: 菜单触发器与子组件的命中测试优先级策略 / Hit-test priority strategy relative to interactive children.
  /// - [behavior]: 底层命中测试透传行为 / Underlying [HitTestBehavior].
  /// - [onTriggerPointerDown]: 当本层未被更内层菜单接管且收到 `PointerDownEvent` 时的按需分发回调 / Pointer-down callback invoked when not superseded by a nested menu trigger.
  /// - [child]: 可选子渲染对象 / Optional child render box.
  RenderMenuTriggerBox({
    required this.childHitBehavior,
    required this.behavior,
    this.onTriggerPointerDown,
    RenderBox? child,
  }) : super(child);

  /// 当前命中测试递归栈中最内层的祖先菜单触发命中条目，用于实现嵌套菜单自动让位。
  ///
  /// Enclosing ancestor menu trigger hit-test entry on the current hit-test stack for nested menu precedence.
  static MenuTriggerHitTestEntry? _enclosingMenuEntry;

  /// 当前命中测试与手势竞技场优先级策略。
  ///
  /// Current hit-test and gesture-arena priority strategy.
  ChatContextMenuChildHitBehavior childHitBehavior;

  /// 当前底层命中测试行为。
  ///
  /// Current hit-test behavior.
  HitTestBehavior behavior;

  /// 收到未被后代菜单接管的按压事件时触发的回调。
  ///
  /// Callback invoked on [PointerDownEvent] when not superseded by a descendant menu trigger.
  ValueChanged<PointerDownEvent>? onTriggerPointerDown;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) {
      return false;
    }

    final MenuTriggerHitTestEntry? parentMenuEntry = _enclosingMenuEntry;
    final MenuTriggerHitTestEntry entry = MenuTriggerHitTestEntry(this, position);
    _enclosingMenuEntry = entry;

    try {
      if (childHitBehavior == ChatContextMenuChildHitBehavior.menuFirst) {
        if (behavior == HitTestBehavior.deferToChild) {
          final MenuTriggerHitTestEntry? savedEntry = _enclosingMenuEntry;
          _enclosingMenuEntry = null;
          final bool childWouldHit;
          try {
            childWouldHit = hitTestChildren(BoxHitTestResult(), position: position);
          } finally {
            _enclosingMenuEntry = savedEntry;
          }
          if (!childWouldHit) {
            return false;
          }
          parentMenuEntry?.supersededByDescendant = true;
          result.add(entry);
          hitTestChildren(result, position: position);
          return true;
        }

        parentMenuEntry?.supersededByDescendant = true;
        result.add(entry);
        final bool hitChild = hitTestChildren(result, position: position);
        return behavior == HitTestBehavior.opaque ||
            behavior == HitTestBehavior.translucent ||
            hitChild;
      }

      final bool hitChild = hitTestChildren(result, position: position);
      final bool hitSelf = behavior == HitTestBehavior.opaque;
      final bool hitTarget = hitChild || hitSelf;
      if (hitTarget || behavior == HitTestBehavior.translucent) {
        parentMenuEntry?.supersededByDescendant = true;
        result.add(entry);
      }
      return hitTarget;
    } finally {
      _enclosingMenuEntry = parentMenuEntry;
    }
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    assert(debugHandleEvent(event, entry));
    if (event is PointerDownEvent &&
        entry is MenuTriggerHitTestEntry &&
        !entry.supersededByDescendant) {
      onTriggerPointerDown?.call(event);
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<ChatContextMenuChildHitBehavior>('childHitBehavior', childHitBehavior),
    );
    properties.add(EnumProperty<HitTestBehavior>('behavior', behavior));
  }
}
