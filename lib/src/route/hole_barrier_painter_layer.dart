import 'package:chat_context_menu/src/route/render_hole_barrier_painter.dart';
import 'package:flutter/widgets.dart';

/// 承载 [RenderHoleBarrierPainter] 的叶子渲染组件，直接透传动画与几何参数以消除每帧 Widget 重建。
///
/// Leaf render-object widget hosting [RenderHoleBarrierPainter], forwarding animations and geometry
/// directly without per-frame widget rebuilds.
class HoleBarrierPainterLayer extends LeafRenderObjectWidget {
  /// 创建一个镂空遮罩绘制层组件。
  ///
  /// Creates a [HoleBarrierPainterLayer].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [colorAnimation]: 遮罩颜色动画 / Animated barrier scrim color.
  /// - [blurSigma]: 恒定背景模糊半径，默认 `0.0` / Constant backdrop blur sigma, defaults to `0.0`.
  /// - [baseAnchorRectLogical]: 原始未缩放锚点矩形（非镂空模式传 [Rect.zero]） / Unscaled base anchor rectangle (`Rect.zero` when cutout is disabled).
  /// - [barrierAnchorPadding]: 镂空洞相对锚点的四边外扩留白 / Outward padding around the scaled anchor rect.
  /// - [anchorBorderRadius]: 可选锚点镂空圆角 / Optional corner radii for the anchor cutout.
  /// - [anchorScaleAnimation]: 可选锚点缩放同步动画 / Optional synchronized anchor scale animation.
  /// - [textDirection]: 文本方向 / Text direction used to resolve border radii.
  const HoleBarrierPainterLayer({
    super.key,
    required this.colorAnimation,
    this.blurSigma = 0.0,
    required this.baseAnchorRectLogical,
    this.barrierAnchorPadding = EdgeInsets.zero,
    this.anchorBorderRadius,
    this.anchorScaleAnimation,
    this.textDirection = TextDirection.ltr,
  });

  /// 遮罩颜色动画 / Animated barrier scrim color.
  final Animation<Color?> colorAnimation;

  /// 恒定背景模糊半径 / Constant backdrop blur sigma.
  final double blurSigma;

  /// 原始未缩放锚点矩形 / Unscaled base anchor rectangle in overlay coordinates.
  final Rect baseAnchorRectLogical;

  /// 镂空洞外扩留白 / Outward cutout inflation padding.
  final EdgeInsets barrierAnchorPadding;

  /// 可选锚点镂空圆角 / Optional anchor cutout border radius.
  final BorderRadius? anchorBorderRadius;

  /// 可选锚点缩放同步动画 / Optional synchronized anchor scale animation.
  final Animation<double>? anchorScaleAnimation;

  /// 文本方向 / Text direction used to resolve border radii.
  final TextDirection textDirection;

  @override
  RenderHoleBarrierPainter createRenderObject(BuildContext context) {
    return RenderHoleBarrierPainter(
      colorAnimation: colorAnimation,
      blurSigma: blurSigma,
      baseAnchorRectLogical: baseAnchorRectLogical,
      barrierAnchorPadding: barrierAnchorPadding,
      anchorBorderRadius: anchorBorderRadius,
      anchorScaleAnimation: anchorScaleAnimation,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderHoleBarrierPainter renderObject) {
    renderObject
      ..colorAnimation = colorAnimation
      ..blurSigma = blurSigma
      ..baseAnchorRectLogical = baseAnchorRectLogical
      ..barrierAnchorPadding = barrierAnchorPadding
      ..anchorBorderRadius = anchorBorderRadius
      ..anchorScaleAnimation = anchorScaleAnimation
      ..textDirection = textDirection;
  }
}
