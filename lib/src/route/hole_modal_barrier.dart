import 'package:chat_context_menu/src/route/hole_barrier_painter_layer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 仅负责绘制遮罩颜色、恒定半径毛玻璃与缩放同步锚点镂空洞的屏障组件（不参与命中测试，点击拦截由 `HoleModalDismissScrim` 负责）。
///
/// Paint-only modal barrier delegating animation ticks directly to [RenderHoleBarrierPainter]
/// with zero per-frame widget or layout rebuilds.
class HoleModalBarrier extends StatelessWidget {
  /// 创建一个锚点镂空屏障组件。
  ///
  /// Creates a [HoleModalBarrier].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [animation]: 遮罩颜色动画 / Animated barrier scrim color.
  /// - [progressAnimation]: 可选的路由进度动画，用于零帧及退场尾帧抑制模糊图层 / Optional route progress animation suppressing blur at progress `0.0`.
  /// - [blurSigma]: 恒定目标背景模糊半径（`<= 0` 关闭模糊） / Constant target backdrop blur sigma (`<= 0` disables blur).
  /// - [baseAnchorRectLogical]: 宿主 Overlay 坐标系中的原始未缩放锚点矩形（非镂空模式传 [Rect.zero]） / Unscaled base anchor rectangle in overlay coordinates (`Rect.zero` when cutout is disabled).
  /// - [barrierAnchorPadding]: 镂空洞相对缩放后锚点矩形的四边外扩留白 / Outward padding applied around the scaled anchor rectangle.
  /// - [anchorBorderRadius]: 与锚点气泡一致的可选镂空圆角 / Optional corner radii matching the anchor bubble.
  /// - [anchorScaleAnimation]: 可选锚点缩放同步动画，用于逐帧同步镂空洞矩形与圆角 / Optional anchor scale animation synchronizing hole rect and radii frame-by-frame.
  /// - [suppressHoleListenable]: 可选动态抑制镂空洞的监听源（为 `true` 时绘制全屏遮罩） / Optional listenable suppressing the cutout hole to paint a full-screen scrim when `true`.
  const HoleModalBarrier({
    super.key,
    required this.animation,
    this.progressAnimation,
    this.blurSigma = 0.0,
    required this.baseAnchorRectLogical,
    this.barrierAnchorPadding = EdgeInsets.zero,
    this.anchorBorderRadius,
    this.anchorScaleAnimation,
    this.suppressHoleListenable,
  });

  /// 遮罩颜色动画 / Barrier color animation.
  final Animation<Color?> animation;

  /// 可选的路由进度动画 / Optional route progress animation.
  final Animation<double>? progressAnimation;

  /// 恒定目标背景模糊半径 / Constant target barrier backdrop blur sigma.
  final double blurSigma;

  /// 宿主 Overlay 坐标系中的原始未缩放锚点矩形 / Unscaled base anchor rectangle in overlay coordinates.
  final Rect baseAnchorRectLogical;

  /// 镂空洞相对锚点矩形的四边外扩留白 / Outward cutout inflation padding around the anchor.
  final EdgeInsets barrierAnchorPadding;

  /// 镂空圆角配置 / Optional cutout border radius.
  final BorderRadius? anchorBorderRadius;

  /// 可选的锚点缩放同步动画 / Optional synchronized anchor scale animation.
  final Animation<double>? anchorScaleAnimation;

  /// 可选动态抑制镂空洞的监听源 / Optional listenable suppressing the cutout hole.
  final ValueListenable<bool>? suppressHoleListenable;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: HoleBarrierPainterLayer(
        colorAnimation: animation,
        progressAnimation: progressAnimation,
        blurSigma: blurSigma,
        baseAnchorRectLogical: baseAnchorRectLogical,
        barrierAnchorPadding: barrierAnchorPadding,
        anchorBorderRadius: anchorBorderRadius,
        anchorScaleAnimation: anchorScaleAnimation,
        suppressHoleListenable: suppressHoleListenable,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
    );
  }
}
