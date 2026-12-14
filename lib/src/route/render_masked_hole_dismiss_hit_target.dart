import 'package:flutter/rendering.dart';

/// 遮罩镂空命中拦截的底层渲染对象：点击镂空区域外部时拦截并触发关闭回调，点击镂空区域内部时返回 `false` 放行给下层锚点组件。
///
/// Low-level [RenderBox] for modal dismiss scrim hit-testing: intercepts pointer downs outside the cutout hole while passing hits inside the hole through to the anchor below.
class RenderMaskedHoleDismissHitTarget extends RenderBox {
  /// 创建一个遮罩镂空命中测试渲染对象。
  ///
  /// Creates a [RenderMaskedHoleDismissHitTarget].
  ///
  /// **参数 / Parameters:**
  /// - [viewport]: 视口局部矩形 / Viewport-local bounds rectangle.
  /// - [holeShape]: 放行点击的镂空圆角矩形 / Cutout [RRect] where hits pass through.
  /// - [onMaskedPointerDown]: 点击遮罩非镂空区域时的按压回调 / Callback invoked on pointer down outside [holeShape].
  RenderMaskedHoleDismissHitTarget({
    required this._viewport,
    required this._holeShape,
    required this.onMaskedPointerDown,
  });

  /// 视口局部矩形备份字段 / Backing field for [viewport].
  Rect _viewport;

  /// 镂空圆角矩形备份字段 / Backing field for [holeShape].
  RRect _holeShape;

  /// 点击镂空区域外时触发的回调 / Callback invoked on pointer down outside the hole.
  VoidCallback onMaskedPointerDown;

  /// 视口局部矩形 / Viewport-local rectangle.
  Rect get viewport => _viewport;

  /// 更新视口局部矩形并触发布局刷新 / Updates [viewport] and marks layout dirty.
  set viewport(Rect value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  /// 镂空圆角矩形 / Cutout rounded rectangle.
  RRect get holeShape => _holeShape;

  /// 更新镂空圆角矩形并触发布局刷新 / Updates [holeShape] and marks layout dirty.
  set holeShape(RRect value) {
    if (value == _holeShape) return;
    _holeShape = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (_holeShape.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    assert(debugHandleEvent(event, entry));
    if (event is PointerDownEvent) {
      onMaskedPointerDown();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Rect>('viewport', _viewport));
    properties.add(DiagnosticsProperty<RRect>('holeShape', _holeShape));
  }
}
