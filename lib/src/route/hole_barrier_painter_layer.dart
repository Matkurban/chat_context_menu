import 'package:chat_context_menu/src/route/render_hole_barrier_painter.dart';
import 'package:flutter/widgets.dart';

/// 承载 [RenderHoleBarrierPainter] 的叶子渲染组件。
///
/// Leaf render-object widget hosting [RenderHoleBarrierPainter].
class HoleBarrierPainterLayer extends LeafRenderObjectWidget {
  /// 创建一个镂空遮罩绘制层组件。
  ///
  /// Creates a [HoleBarrierPainterLayer].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [viewport]: 视口局部矩形 / Viewport-local bounds rectangle.
  /// - [holeShape]: 锚点镂空圆角矩形 / Cutout [RRect] excluded from the scrim.
  /// - [color]: 遮罩颜色 / Barrier overlay color.
  /// - [blurSigma]: 遮罩背景模糊半径，默认 `0.0` / Barrier backdrop blur sigma, defaults to `0.0`.
  const HoleBarrierPainterLayer({
    super.key,
    required this.viewport,
    required this.holeShape,
    required this.color,
    this.blurSigma = 0.0,
  });

  /// 视口局部矩形。
  ///
  /// Viewport-local rectangle.
  final Rect viewport;

  /// 锚点镂空形状。
  ///
  /// Cutout rounded rectangle.
  final RRect holeShape;

  /// 遮罩颜色。
  ///
  /// Scrim color.
  final Color color;

  /// 背景模糊强度。
  ///
  /// Backdrop blur sigma.
  final double blurSigma;

  @override
  RenderHoleBarrierPainter createRenderObject(BuildContext context) {
    return RenderHoleBarrierPainter(
      viewport: viewport,
      holeShape: holeShape,
      color: color,
      blurSigma: blurSigma,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderHoleBarrierPainter renderObject) {
    renderObject
      ..viewport = viewport
      ..holeShape = holeShape
      ..color = color
      ..blurSigma = blurSigma;
  }
}
