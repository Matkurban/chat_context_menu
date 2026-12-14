import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/route/hole_barrier_painter_layer.dart';
import 'package:flutter/widgets.dart';

/// 仅负责绘制遮罩颜色、可选毛玻璃模糊与缩放同步锚点镂空洞的屏障组件（不参与命中测试，点击拦截由 `HoleModalDismissScrim` 负责）。
///
/// Paint-only modal barrier with a scale-synchronized anchor cutout hole and optional backdrop blur; hit-testing is delegated to `HoleModalDismissScrim`.
class HoleModalBarrier extends StatelessWidget {
  /// 创建一个锚点镂空屏障组件。
  ///
  /// Creates a [HoleModalBarrier].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [animation]: 遮罩颜色动画 / Animated barrier scrim color.
  /// - [blurAnimation]: 可选的背景模糊半径动画 / Optional animated backdrop blur sigma.
  /// - [baseAnchorRectLogical]: 宿主 Overlay 坐标系中的原始未缩放锚点矩形（非镂空模式传 [Rect.zero]） / Unscaled base anchor rectangle in overlay coordinates (`Rect.zero` when cutout is disabled).
  /// - [barrierAnchorPadding]: 镂空洞相对缩放后锚点矩形的四边外扩留白 / Outward padding applied around the scaled anchor rectangle.
  /// - [anchorBorderRadius]: 与锚点气泡一致的可选镂空圆角 / Optional corner radii matching the anchor bubble.
  /// - [anchorScaleAnimation]: 可选锚点缩放同步动画，用于逐帧同步镂空洞矩形与圆角 / Optional anchor scale animation synchronizing hole rect and radii frame-by-frame.
  const HoleModalBarrier({
    super.key,
    required this.animation,
    this.blurAnimation,
    required this.baseAnchorRectLogical,
    this.barrierAnchorPadding = EdgeInsets.zero,
    this.anchorBorderRadius,
    this.anchorScaleAnimation,
  });

  /// 遮罩颜色动画 / Barrier color animation.
  final Animation<Color?> animation;

  /// 可选的遮罩毛玻璃模糊强度动画 / Optional barrier backdrop blur sigma animation.
  final Animation<double>? blurAnimation;

  /// 宿主 Overlay 坐标系中的原始未缩放锚点矩形 / Unscaled base anchor rectangle in overlay coordinates.
  final Rect baseAnchorRectLogical;

  /// 镂空洞相对锚点矩形的四边外扩留白 / Outward cutout inflation padding around the anchor.
  final EdgeInsets barrierAnchorPadding;

  /// 镂空圆角配置 / Optional cutout border radius.
  final BorderRadius? anchorBorderRadius;

  /// 可选的锚点缩放同步动画 / Optional synchronized anchor scale animation.
  final Animation<double>? anchorScaleAnimation;

  @override
  Widget build(BuildContext context) {
    final List<Listenable> listenables = <Listenable>[
      animation,
      ?blurAnimation,
      ?anchorScaleAnimation,
    ];
    final Listenable listenable = listenables.length == 1
        ? animation
        : Listenable.merge(listenables);

    return SizedBox.expand(
      child: AnimatedBuilder(
        animation: listenable,
        builder: (BuildContext animatedContext, Widget? _) {
          return LayoutBuilder(
            builder: (BuildContext layoutContext, BoxConstraints constraints) {
              final Rect viewportLocal = Offset.zero & constraints.biggest;
              final double scale = anchorScaleAnimation?.value ?? 1.0;
              final Rect holeRectOverlay;
              final BorderRadius? scaledRadius;
              if (baseAnchorRectLogical == Rect.zero) {
                holeRectOverlay = Rect.zero;
                scaledRadius = null;
              } else {
                final Rect scaledBase = HoleCutoutCalculator.scaleRectFromCenter(
                  rect: baseAnchorRectLogical,
                  scale: scale,
                );
                holeRectOverlay = HoleCutoutCalculator.inflateRect(
                  scaledBase,
                  barrierAnchorPadding,
                ).intersect(viewportLocal);
                scaledRadius = anchorBorderRadius == null ? null : anchorBorderRadius! * scale;
              }
              final TextDirection textDirection =
                  Directionality.maybeOf(layoutContext) ?? TextDirection.ltr;
              final RRect holeShape = HoleCutoutCalculator.anchoredHoleShape(
                holeLocalIntersectedViewport: holeRectOverlay,
                borderRadius: scaledRadius,
                textDirection: textDirection,
              );

              return HoleBarrierPainterLayer(
                viewport: viewportLocal,
                holeShape: holeShape,
                color: animation.value ?? const Color(0x00000000),
                blurSigma: blurAnimation?.value ?? 0.0,
              );
            },
          );
        },
      ),
    );
  }
}
