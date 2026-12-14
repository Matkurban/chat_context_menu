import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/route/masked_hole_dismiss_hit_target.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 位于浮动菜单之下的全屏命中拦截层：点击镂空区域外部时关闭路由，点击镂空区域内部时放行给下层锚点组件。
///
/// Full-screen hit-test scrim beneath the floating menu that dismisses the route on pointer downs outside the cutout hole while passing hits inside the hole through to the anchor.
class HoleModalDismissScrim extends StatelessWidget {
  /// 创建一个镂空遮罩命中拦截层。
  ///
  /// Creates a [HoleModalDismissScrim].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [holeRectLocal]: 宿主 Overlay 坐标系中的镂空矩形 / Cutout rect in the hosting overlay coordinate space.
  /// - [anchorBorderRadius]: 可选的镂空圆角 / Optional border radius of the cutout hole.
  /// - [dismissible]: 点击遮罩外部时是否关闭路由 / Whether tapping outside the hole dismisses the route.
  const HoleModalDismissScrim({
    super.key,
    required this.holeRectLocal,
    this.anchorBorderRadius,
    required this.dismissible,
  });

  /// 宿主 Overlay 坐标系中的镂空矩形。
  ///
  /// Cutout rectangle in overlay coordinates.
  final Rect holeRectLocal;

  /// 镂空圆角配置。
  ///
  /// Optional cutout corner radius.
  final BorderRadius? anchorBorderRadius;

  /// 点击镂空外区域是否允许关闭路由。
  ///
  /// Whether tapping outside the hole dismisses the route.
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

    return LayoutBuilder(
      builder: (BuildContext layoutContext, BoxConstraints constraints) {
        final Rect viewportLocal = Offset.zero & constraints.biggest;
        final Rect holeRect = holeRectLocal.intersect(viewportLocal);
        final TextDirection textDirection =
            Directionality.maybeOf(layoutContext) ??
            Directionality.maybeOf(context) ??
            TextDirection.ltr;

        final RRect holeShape = HoleCutoutCalculator.anchoredHoleShape(
          holeLocalIntersectedViewport: holeRect,
          borderRadius: anchorBorderRadius,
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
}
