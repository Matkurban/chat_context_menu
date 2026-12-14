import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/route/masked_hole_dismiss_hit_target.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 位于浮动菜单之下的全屏命中拦截层：点击镂空区域外部时关闭路由，点击镂空区域内部时放行给下层锚点组件，并支持逐帧同步锚点缩放动画。
///
/// Full-screen hit-test scrim beneath the floating menu that dismisses the route on pointer downs outside the cutout hole while passing hits inside the hole through to the anchor, synchronized with optional anchor scaling.
class HoleModalDismissScrim extends StatelessWidget {
  /// 创建一个镂空遮罩命中拦截层。
  ///
  /// Creates a [HoleModalDismissScrim].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [baseAnchorRectLocal]: 宿主 Overlay 坐标系中的原始未缩放锚点矩形（非镂空模式传 [Rect.zero]） / Unscaled base anchor rect in overlay coordinates (`Rect.zero` when cutout is disabled).
  /// - [barrierAnchorPadding]: 镂空热区相对锚点矩形的四边外扩留白 / Outward padding applied around the scaled anchor rect.
  /// - [anchorBorderRadius]: 可选的镂空圆角 / Optional border radius of the cutout hole.
  /// - [anchorScaleAnimation]: 可选锚点缩放同步动画；为空时零 `AnimatedBuilder` 开销 / Optional synchronized anchor scale animation; zero `AnimatedBuilder` overhead when null.
  /// - [dismissible]: 点击遮罩外部时是否关闭路由 / Whether tapping outside the hole dismisses the route.
  const HoleModalDismissScrim({
    super.key,
    required this.baseAnchorRectLocal,
    this.barrierAnchorPadding = EdgeInsets.zero,
    this.anchorBorderRadius,
    this.anchorScaleAnimation,
    required this.dismissible,
  });

  /// 宿主 Overlay 坐标系中的原始未缩放锚点矩形 / Unscaled base anchor rectangle in overlay coordinates.
  final Rect baseAnchorRectLocal;

  /// 镂空热区相对锚点矩形的四边外扩留白 / Outward cutout inflation padding around the anchor.
  final EdgeInsets barrierAnchorPadding;

  /// 镂空圆角配置 / Optional cutout corner radius.
  final BorderRadius? anchorBorderRadius;

  /// 可选锚点缩放同步动画 / Optional synchronized anchor scale animation.
  final Animation<double>? anchorScaleAnimation;

  /// 点击镂空外区域是否允许关闭路由 / Whether tapping outside the hole dismisses the route.
  final bool dismissible;

  @override
  Widget build(BuildContext context) {
    void onMaskedPointerDown() {
      if (!context.mounted) return;
      if (dismissible) {
        Navigator.maybePop(context);
      } else {
        SystemSound.play(SystemSoundType.alert);
      }
    }

    final Animation<double>? scaleAnim = anchorScaleAnimation;
    if (scaleAnim == null) {
      return LayoutBuilder(
        builder: (BuildContext layoutContext, BoxConstraints constraints) {
          final Rect viewportLocal = Offset.zero & constraints.biggest;
          final Rect holeRect = baseAnchorRectLocal == Rect.zero
              ? Rect.zero
              : HoleCutoutCalculator.inflateRect(
                  baseAnchorRectLocal,
                  barrierAnchorPadding,
                ).intersect(viewportLocal);
          final TextDirection textDirection =
              Directionality.maybeOf(layoutContext) ??
              Directionality.maybeOf(context) ??
              TextDirection.ltr;

          final RRect holeShape = HoleCutoutCalculator.anchoredHoleShape(
            holeLocalIntersectedViewport: holeRect,
            borderRadius: baseAnchorRectLocal == Rect.zero ? null : anchorBorderRadius,
            textDirection: textDirection,
          );

          return MaskedHoleDismissHitTarget(
            viewport: viewportLocal,
            holeShape: holeShape,
            onMaskedPointerDown: onMaskedPointerDown,
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: scaleAnim,
      builder: (BuildContext animatedContext, Widget? _) {
        return LayoutBuilder(
          builder: (BuildContext layoutContext, BoxConstraints constraints) {
            final Rect viewportLocal = Offset.zero & constraints.biggest;
            final double scale = scaleAnim.value;
            final Rect holeRect;
            final BorderRadius? scaledRadius;
            if (baseAnchorRectLocal == Rect.zero) {
              holeRect = Rect.zero;
              scaledRadius = null;
            } else {
              final Rect scaledBase = HoleCutoutCalculator.scaleRectFromCenter(
                rect: baseAnchorRectLocal,
                scale: scale,
              );
              holeRect = HoleCutoutCalculator.inflateRect(
                scaledBase,
                barrierAnchorPadding,
              ).intersect(viewportLocal);
              scaledRadius = anchorBorderRadius == null ? null : anchorBorderRadius! * scale;
            }
            final TextDirection textDirection =
                Directionality.maybeOf(layoutContext) ??
                Directionality.maybeOf(context) ??
                TextDirection.ltr;

            final RRect holeShape = HoleCutoutCalculator.anchoredHoleShape(
              holeLocalIntersectedViewport: holeRect,
              borderRadius: scaledRadius,
              textDirection: textDirection,
            );

            return MaskedHoleDismissHitTarget(
              viewport: viewportLocal,
              holeShape: holeShape,
              onMaskedPointerDown: onMaskedPointerDown,
            );
          },
        );
      },
    );
  }
}
