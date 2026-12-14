import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_hit_test_entry.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// 控制菜单触发器与子组件（如 Button）命中测试入场顺序、嵌套菜单自动让位及渲染层平滑中心缩放的底层代理渲染对象。
///
/// Low-level proxy render box controlling gesture-arena entry order, innermost nesting precedence, and zero-rebuild render-layer center scaling.
class RenderMenuTriggerBox extends RenderProxyBox {
  /// 创建一个菜单触发渲染代理对象。
  ///
  /// Creates a [RenderMenuTriggerBox].
  ///
  /// **参数 / Parameters:**
  /// - [childHitBehavior]: 菜单触发器与子组件的命中测试优先级策略 / Hit-test priority strategy relative to interactive children.
  /// - [behavior]: 底层命中测试透传行为 / Underlying [HitTestBehavior].
  /// - [onTriggerPointerDown]: 当本层未被更内层菜单接管且收到 `PointerDownEvent` 时的按需分发回调 / Pointer-down callback invoked when not superseded by a nested menu trigger.
  /// - [scaleAnimation]: 可选锚点渲染层中心缩放动画；为空或值为 `1.0` 时零 `TransformLayer` 分配 / Optional render-layer center scale animation; allocates zero `TransformLayer` when null or `1.0`.
  /// - [child]: 可选子渲染对象 / Optional child render box.
  RenderMenuTriggerBox({
    required this.childHitBehavior,
    required this.behavior,
    this.onTriggerPointerDown,
    this._scaleAnimation,
    RenderBox? child,
  }) : super(child);

  /// 当前命中测试递归栈中最内层的祖先菜单触发命中条目，用于实现嵌套菜单自动让位 / Enclosing ancestor menu trigger entry on the hit-test stack.
  static MenuTriggerHitTestEntry? _enclosingMenuEntry;

  /// 当前命中测试与手势竞技场优先级策略 / Current hit-test and gesture-arena priority strategy.
  ChatContextMenuChildHitBehavior childHitBehavior;

  /// 当前底层命中测试行为 / Current hit-test behavior.
  HitTestBehavior behavior;

  /// 收到未被后代菜单接管的按压事件时触发的回调 / Callback invoked on [PointerDownEvent] when not superseded by a descendant menu trigger.
  ValueChanged<PointerDownEvent>? onTriggerPointerDown;

  /// 驱动渲染层中心缩放的可选动画 / Optional animation driving render-layer center scaling.
  Animation<double>? _scaleAnimation;

  /// 获取当前绑定的渲染层中心缩放动画 / Returns the currently attached center scale animation.
  Animation<double>? get scaleAnimation => _scaleAnimation;

  /// 更新渲染层中心缩放动画并在附加态自动同步监听 / Updates the center scale animation and syncs listeners while attached.
  ///
  /// **参数 / Parameters:**
  /// - [value]: 新的缩放动画，传入 `null` 恢复原尺寸并解除监听 / New scale animation, or `null` to restore `1.0` and detach listeners.
  set scaleAnimation(Animation<double>? value) {
    if (identical(value, _scaleAnimation)) return;
    if (attached) {
      _scaleAnimation?.removeListener(_handleScaleTick);
    }
    _scaleAnimation = value;
    if (attached) {
      _scaleAnimation?.addListener(_handleScaleTick);
    }
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  /// 当前生效的中心缩放倍率 / Current effective scale factor (`1.0` when idle).
  double get _currentScale => _scaleAnimation?.value ?? 1.0;

  /// 响应缩放动画帧更新，仅触发重绘与语义更新而不触发布局 / Repaints and updates semantics on scale ticks without relayout.
  void _handleScaleTick() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  /// 以组件中心为原点构造等比缩放变换矩阵 / Builds a uniform center-origin scale matrix for [scale].
  ///
  /// **参数 / Parameters:**
  /// - [scale]: 缩放倍率 / Scale factor.
  ///
  /// **返回值 / Returns:**
  /// - 中心缩放变换矩阵 / Center-origin scale [Matrix4].
  Matrix4 _createCenterScaleMatrix(double scale) {
    final double cx = size.width * 0.5;
    final double cy = size.height * 0.5;
    return Matrix4.translationValues(cx, cy, 0.0)
      ..multiply(Matrix4.diagonal3Values(scale, scale, 1.0))
      ..multiply(Matrix4.translationValues(-cx, -cy, 0.0));
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scaleAnimation?.addListener(_handleScaleTick);
  }

  @override
  void detach() {
    _scaleAnimation?.removeListener(_handleScaleTick);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final double scale = _currentScale;
    if (scale == 1.0) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _createCenterScaleMatrix(scale),
      super.paint,
      oldLayer: layer is TransformLayer ? layer as TransformLayer : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final double scale = _currentScale;
    if (scale != 1.0) {
      transform.multiply(_createCenterScaleMatrix(scale));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final double scale = _currentScale;
    if (scale == 1.0) {
      return super.hitTestChildren(result, position: position);
    }
    return result.addWithPaintTransform(
      transform: _createCenterScaleMatrix(scale),
      position: position,
      hitTest: (BoxHitTestResult hitResult, Offset transformed) {
        return super.hitTestChildren(hitResult, position: transformed);
      },
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final double scale = _currentScale;
    final Offset boundsCheckPos;
    if (scale != 1.0 && scale > 0) {
      final double cx = size.width * 0.5;
      final double cy = size.height * 0.5;
      boundsCheckPos = Offset((position.dx - cx) / scale + cx, (position.dy - cy) / scale + cy);
    } else {
      boundsCheckPos = position;
    }
    if (!size.contains(boundsCheckPos)) {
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
    properties.add(DoubleProperty('currentScale', _currentScale, defaultValue: 1.0));
  }
}
