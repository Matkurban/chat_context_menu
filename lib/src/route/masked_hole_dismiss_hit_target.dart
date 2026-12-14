import 'package:chat_context_menu/src/route/render_masked_hole_dismiss_hit_target.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 承载 [RenderMaskedHoleDismissHitTarget] 的叶子渲染组件。
///
/// Leaf render-object widget hosting [RenderMaskedHoleDismissHitTarget].
class MaskedHoleDismissHitTarget extends LeafRenderObjectWidget {
  /// 创建一个遮罩镂空命中目标组件。
  ///
  /// Creates a [MaskedHoleDismissHitTarget].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [viewport]: 视口局部矩形 / Viewport-local bounds rectangle.
  /// - [holeShape]: 放行命中的镂空圆角矩形 / Cutout [RRect] where hits pass through by default.
  /// - [dismissOnHoleTap]: 是否直接拦截镂空洞内的点击以触发关闭 / Whether taps inside [holeShape] also dismiss.
  /// - [dismissOnHoleTapListenable]: 动态控制是否拦截洞内点击的监听源 / Optional listenable dynamically toggling hole-tap dismissal.
  /// - [onMaskedPointerDown]: 点击拦截区域时触发的回调 / Callback invoked on intercepted pointer down.
  const MaskedHoleDismissHitTarget({
    super.key,
    required this.viewport,
    required this.holeShape,
    this.dismissOnHoleTap = false,
    this.dismissOnHoleTapListenable,
    required this.onMaskedPointerDown,
  });

  /// 视口局部矩形 / Viewport-local rectangle.
  final Rect viewport;

  /// 镂空圆角矩形 / Cutout rounded rectangle.
  final RRect holeShape;

  /// 是否允许点击洞内直接触发关闭 / Whether taps inside the hole dismiss the menu.
  final bool dismissOnHoleTap;

  /// 动态允许点击洞内直接关闭的监听源 / Optional listenable dynamically toggling hole-tap dismissal.
  final ValueListenable<bool>? dismissOnHoleTapListenable;

  /// 点击遮罩拦截区域时的按压回调 / Callback invoked on intercepted pointer down.
  final VoidCallback onMaskedPointerDown;

  @override
  RenderMaskedHoleDismissHitTarget createRenderObject(BuildContext context) {
    return RenderMaskedHoleDismissHitTarget(
      viewport: viewport,
      holeShape: holeShape,
      dismissOnHoleTap: dismissOnHoleTap,
      dismissOnHoleTapListenable: dismissOnHoleTapListenable,
      onMaskedPointerDown: onMaskedPointerDown,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderMaskedHoleDismissHitTarget renderObject) {
    renderObject
      ..viewport = viewport
      ..holeShape = holeShape
      ..dismissOnHoleTap = dismissOnHoleTap
      ..dismissOnHoleTapListenable = dismissOnHoleTapListenable
      ..onMaskedPointerDown = onMaskedPointerDown;
  }
}
