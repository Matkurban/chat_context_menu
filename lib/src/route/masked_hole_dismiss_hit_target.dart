import 'package:chat_context_menu/src/route/render_masked_hole_dismiss_hit_target.dart';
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
  /// - [holeShape]: 放行命中的镂空圆角矩形 / Cutout [RRect] where hits pass through.
  /// - [onMaskedPointerDown]: 点击镂空外区域时触发的回调 / Callback invoked on pointer down outside [holeShape].
  const MaskedHoleDismissHitTarget({
    super.key,
    required this.viewport,
    required this.holeShape,
    required this.onMaskedPointerDown,
  });

  /// 视口局部矩形。
  ///
  /// Viewport-local rectangle.
  final Rect viewport;

  /// 镂空圆角矩形。
  ///
  /// Cutout rounded rectangle.
  final RRect holeShape;

  /// 点击遮罩外部时的按压回调。
  ///
  /// Callback invoked on pointer down outside the hole.
  final VoidCallback onMaskedPointerDown;

  @override
  RenderMaskedHoleDismissHitTarget createRenderObject(BuildContext context) {
    return RenderMaskedHoleDismissHitTarget(
      viewport: viewport,
      holeShape: holeShape,
      onMaskedPointerDown: onMaskedPointerDown,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderMaskedHoleDismissHitTarget renderObject) {
    renderObject
      ..viewport = viewport
      ..holeShape = holeShape
      ..onMaskedPointerDown = onMaskedPointerDown;
  }
}
