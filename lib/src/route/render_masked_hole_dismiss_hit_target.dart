import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// 遮罩镂空命中拦截的底层渲染对象：默认放行镂空洞内点击给下层锚点组件；当开启 `dismissOnHoleTap` 或监听源为 `true` 时拦截全屏点击防止超长镂空关闭死锁。
///
/// Low-level [RenderBox] for modal dismiss scrim hit-testing: passes hits inside the hole through by default, or intercepts all hits when `dismissOnHoleTap` is enabled to prevent oversized cutout dismissal deadlocks.
class RenderMaskedHoleDismissHitTarget extends RenderBox {
  /// 创建一个遮罩镂空命中测试渲染对象。
  ///
  /// Creates a [RenderMaskedHoleDismissHitTarget].
  ///
  /// **参数 / Parameters:**
  /// - [viewport]: 视口局部矩形 / Viewport-local bounds rectangle.
  /// - [holeShape]: 放行点击的镂空圆角矩形 / Cutout [RRect] where hits pass through by default.
  /// - [dismissOnHoleTap]: 是否直接拦截镂空洞内点击触发关闭 / Whether taps inside the hole also trigger dismissal.
  /// - [dismissOnHoleTapListenable]: 动态控制是否拦截洞内点击的监听源 / Optional listenable dynamically enabling hole-tap dismissal.
  /// - [onMaskedPointerDown]: 点击拦截区域时的按压回调 / Callback invoked on intercepted pointer down.
  RenderMaskedHoleDismissHitTarget({
    required this._viewport,
    required this._holeShape,
    this._dismissOnHoleTap = false,
    this._dismissOnHoleTapListenable,
    required this.onMaskedPointerDown,
  });

  /// 视口局部矩形备份字段 / Backing field for [viewport].
  Rect _viewport;

  /// 镂空圆角矩形备份字段 / Backing field for [holeShape].
  RRect _holeShape;

  /// 洞内点击关闭开关备份字段 / Backing field for [dismissOnHoleTap].
  bool _dismissOnHoleTap;

  /// 洞内点击关闭动态监听源备份字段 / Backing field for [dismissOnHoleTapListenable].
  ValueListenable<bool>? _dismissOnHoleTapListenable;

  /// 点击拦截区域时触发的回调 / Callback invoked on intercepted pointer down.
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

  /// 是否允许点击镂空洞内直接触发关闭 / Whether taps inside the hole trigger dismissal.
  bool get dismissOnHoleTap => _dismissOnHoleTap;

  /// 更新洞内点击关闭开关 / Updates [dismissOnHoleTap].
  set dismissOnHoleTap(bool value) {
    if (value == _dismissOnHoleTap) return;
    _dismissOnHoleTap = value;
  }

  /// 动态允许洞内点击关闭的监听源 / Optional listenable dynamically toggling hole-tap dismissal.
  ValueListenable<bool>? get dismissOnHoleTapListenable => _dismissOnHoleTapListenable;

  /// 更新动态洞内点击关闭监听源 / Updates [dismissOnHoleTapListenable].
  set dismissOnHoleTapListenable(ValueListenable<bool>? value) {
    if (identical(value, _dismissOnHoleTapListenable)) return;
    _dismissOnHoleTapListenable = value;
  }

  @override
  void performLayout() {
    size = constraints.biggest;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final bool allowDismissOnHoleTap =
        _dismissOnHoleTap || (_dismissOnHoleTapListenable?.value ?? false);
    if (!allowDismissOnHoleTap && _holeShape.contains(position)) return false;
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
    properties.add(
      FlagProperty('dismissOnHoleTap', value: _dismissOnHoleTap, ifTrue: 'dismissOnHoleTap'),
    );
  }
}
