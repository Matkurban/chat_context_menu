import 'package:flutter/rendering.dart';

/// 菜单触发器的自定义命中测试条目，用于支持嵌套菜单自动让位给最内层触发器。
///
/// Custom [BoxHitTestEntry] used by menu triggers so outer nested triggers automatically yield to the innermost descendant trigger.
class MenuTriggerHitTestEntry extends BoxHitTestEntry {
  /// 创建一个菜单触发器命中测试条目。
  ///
  /// Creates a [MenuTriggerHitTestEntry] for [target] at [localPosition].
  ///
  /// **参数 / Parameters:**
  /// - [target]: 命中的渲染对象 / The [RenderBox] target that was hit.
  /// - [localPosition]: 命中点在渲染对象局部坐标系中的位置 / The hit position in [target]'s local coordinate space.
  MenuTriggerHitTestEntry(super.target, super.localPosition);

  /// 标记该命中条目是否已被后代子树中的更内层菜单触发器接管；为 `true` 时外层触发器自动跳过本次按压事件。
  ///
  /// Indicates whether a descendant menu trigger superseded this entry; when `true`, the enclosing trigger ignores this pointer down event.
  bool supersededByDescendant = false;
}
