import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/route/hole_barrier_painter_layer.dart';
import 'package:flutter/widgets.dart';

/// 仅负责绘制遮罩颜色与可选毛玻璃模糊的锚点镂空屏障组件（不参与命中测试，点击拦截由 `HoleModalDismissScrim` 负责）。
///
/// Paint-only modal barrier with an anchor cutout hole and optional backdrop blur; hit-testing is delegated to `HoleModalDismissScrim`.
class HoleModalBarrier extends StatelessWidget {
  /// 创建一个锚点镂空屏障组件。
  ///
  /// Creates a [HoleModalBarrier].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [animation]: 遮罩颜色动画 / Animated barrier scrim color.
  /// - [blurAnimation]: 可选的背景模糊半径动画 / Optional animated backdrop blur sigma.
  /// - [holeRectLogical]: 宿主 Overlay 坐标系中的镂空矩形 / Cutout rectangle in the hosting overlay coordinate space.
  /// - [anchorBorderRadius]: 与锚点气泡一致的可选镂空圆角 / Optional corner radii matching the anchor bubble.
  const HoleModalBarrier({
    super.key,
    required this.animation,
    this.blurAnimation,
    required this.holeRectLogical,
    this.anchorBorderRadius,
  });

  /// 遮罩颜色动画。
  ///
  /// Barrier color animation.
  final Animation<Color?> animation;

  /// 可选的遮罩毛玻璃模糊强度动画。
  ///
  /// Optional barrier backdrop blur sigma animation.
  final Animation<double>? blurAnimation;

  /// 宿主 Overlay 坐标系中的镂空矩形。
  ///
  /// Cutout rectangle in overlay coordinates.
  final Rect holeRectLogical;

  /// 镂空圆角配置。
  ///
  /// Optional cutout border radius.
  final BorderRadius? anchorBorderRadius;

  @override
  Widget build(BuildContext context) {
    final Listenable listenable = blurAnimation == null
        ? animation
        : Listenable.merge(<Listenable>[animation, blurAnimation!]);

    return SizedBox.expand(
      child: AnimatedBuilder(
        animation: listenable,
        builder: (BuildContext animatedContext, Widget? _) {
          return LayoutBuilder(
            builder: (BuildContext layoutContext, BoxConstraints constraints) {
              final Rect viewportLocal = Offset.zero & constraints.biggest;
              final Rect holeRectOverlay = holeRectLogical.intersect(viewportLocal);
              final TextDirection textDirection =
                  Directionality.maybeOf(layoutContext) ?? TextDirection.ltr;
              final RRect holeShape = HoleCutoutCalculator.anchoredHoleShape(
                holeLocalIntersectedViewport: holeRectOverlay,
                borderRadius: anchorBorderRadius,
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
