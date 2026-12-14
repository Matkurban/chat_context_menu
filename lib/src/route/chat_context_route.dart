import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_horizontal_layout.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_vertical_layout.dart';
import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/layout/menu_position_calculator.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_barrier_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/route/hole_modal_barrier.dart';
import 'package:chat_context_menu/src/route/hole_modal_dismiss_scrim.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/widgets.dart';

/// 承载浮动上下文菜单的透明模态路由，支持双向角标定位、遮罩锚点镂空、毛玻璃背景模糊与多种过渡动画。
///
/// Transparent modal [PageRoute] hosting the floating context menu with vertical/horizontal arrow placement, anchor barrier cutouts, backdrop blur, and customizable transitions.
class ChatContextRoute<T> extends PageRoute<T> {
  /// 创建一个上下文菜单路由。
  ///
  /// Creates a [ChatContextRoute].
  ///
  /// **参数 / Parameters:**
  /// - [settings]: 可选路由配置 / Optional route settings.
  /// - [requestFocus]: 是否在推入时请求焦点 / Whether to request focus when pushed.
  /// - [traversalEdgeBehavior]: 焦点遍历边界行为 / Focus traversal edge behavior.
  /// - [directionalTraversalEdgeBehavior]: 方向键焦点遍历边界行为 / Directional focus traversal edge behavior.
  /// - [fullscreenDialog]: 是否为全屏对话框风格 / Whether this route is a fullscreen dialog.
  /// - [allowSnapshotting]: 是否允许路由快照 / Whether route snapshotting is allowed.
  /// - [widgetRect]: 锚点在目标 Navigator Overlay 坐标系中的矩形 / Anchor rect in the target navigator's overlay coordinate space.
  /// - [menuItems]: 菜单内部展示内容组件 / Menu content widget.
  /// - [style]: 菜单外观与定位配置 / Menu visual and layout style configuration.
  /// - [barrierStyle]: 遮罩层样式、模糊与锚点镂空配置 / Barrier color, blur, and anchor cutout configuration.
  /// - [animationConfig]: 过渡动画样式与时长配置 / Transition animation configuration.
  /// - [resolvedBackgroundColor]: 解析后的菜单外壳背景色 / Resolved menu shell surface color.
  /// - [resolvedBorderRadius]: 解析后的菜单外壳圆角 / Resolved menu shell border radius.
  /// - [resolvedShadows]: 解析后的菜单投影列表 / Resolved menu shell shadows.
  /// - [resolvedBarrierColor]: 解析后的遮罩层颜色 / Resolved modal barrier color.
  /// - [pointerRect]: 可选的指针点击矩形（Overlay 坐标系） / Optional pointer-down rect in overlay coordinates.
  ChatContextRoute({
    super.settings,
    super.requestFocus,
    super.traversalEdgeBehavior,
    super.directionalTraversalEdgeBehavior,
    super.fullscreenDialog,
    super.allowSnapshotting,
    required this.widgetRect,
    required this.menuItems,
    required this.style,
    required this.barrierStyle,
    required this.animationConfig,
    required this.resolvedBackgroundColor,
    required this.resolvedBorderRadius,
    required this.resolvedShadows,
    required this.resolvedBarrierColor,
    this.pointerRect,
  });

  /// 锚点在目标 Navigator Overlay 坐标系中的矩形。
  ///
  /// Anchor rectangle in the target navigator's overlay coordinate space.
  final Rect widgetRect;

  /// 菜单内部内容组件。
  ///
  /// Inner menu content widget.
  final Widget menuItems;

  /// 菜单外壳与定位样式配置。
  ///
  /// Menu visual and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 遮罩层样式、模糊与锚点镂空配置。
  ///
  /// Barrier color, blur, and anchor cutout configuration.
  final ChatContextMenuBarrierStyle barrierStyle;

  /// 过渡动画配置。
  ///
  /// Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 解析后的最终菜单外壳背景色。
  ///
  /// Resolved menu shell background color.
  final Color resolvedBackgroundColor;

  /// 解析后的最终菜单外壳圆角。
  ///
  /// Resolved menu shell border radius.
  final BorderRadius resolvedBorderRadius;

  /// 解析后的最终菜单投影列表。
  ///
  /// Resolved menu shell shadows.
  final List<BoxShadow> resolvedShadows;

  /// 解析后的最终遮罩颜色。
  ///
  /// Resolved modal barrier color.
  final Color resolvedBarrierColor;

  /// 指针按压矩形（Overlay 坐标系）。
  ///
  /// Pointer-down rectangle in overlay coordinates.
  final Rect? pointerRect;

  bool get _hasVisibleBarrierOrBlur =>
      resolvedBarrierColor.a > 0 || barrierStyle.barrierBlurSigma > 0;

  bool get _useHoleBarrier => barrierStyle.excludeAnchorFromBarrier && _hasVisibleBarrierOrBlur;

  bool get _useCustomBlurredFullBarrier =>
      !barrierStyle.excludeAnchorFromBarrier && barrierStyle.barrierBlurSigma > 0;

  @override
  bool get barrierDismissible => barrierStyle.barrierDismissible;

  @override
  Color? get barrierColor =>
      (_useHoleBarrier || _useCustomBlurredFullBarrier) ? null : resolvedBarrierColor;

  @override
  String? get barrierLabel => 'chat_context_menu';

  @override
  bool get opaque => false;

  @override
  bool get maintainState => false;

  @override
  Duration get transitionDuration => animationConfig.resolvedDuration;

  @override
  Duration get reverseTransitionDuration => animationConfig.resolvedReverseDuration;

  @override
  Widget buildModalBarrier() {
    if (!_useHoleBarrier && !_useCustomBlurredFullBarrier) {
      return super.buildModalBarrier();
    }

    final Animation<double>? routeAnimation = animation;
    final Animation<double> effectiveAnimation = routeAnimation ?? kAlwaysCompleteAnimation;
    final Animation<double> curved = effectiveAnimation.drive(CurveTween(curve: barrierCurve));
    final Animation<Color?> colorAnim = curved.drive(
      ColorTween(begin: resolvedBarrierColor.withValues(alpha: 0.0), end: resolvedBarrierColor),
    );
    final Animation<double>? blurAnim = barrierStyle.barrierBlurSigma > 0
        ? curved.drive(Tween<double>(begin: 0.0, end: barrierStyle.barrierBlurSigma))
        : null;

    final Rect holeLogical = _useHoleBarrier
        ? HoleCutoutCalculator.inflateRect(widgetRect, barrierStyle.barrierAnchorPadding)
        : Rect.zero;

    return HoleModalBarrier(
      animation: colorAnim,
      blurAnimation: blurAnim,
      holeRectLogical: holeLogical,
      anchorBorderRadius: _useHoleBarrier ? barrierStyle.barrierAnchorBorderRadius : null,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final bool applyCupertinoSheet = animationConfig.usesCupertinoSheet;
    final Widget menuLayer = style.axis == Axis.horizontal
        ? ChatContextMenuHorizontalLayout(
            widgetRect: widgetRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            padding: style.padding,
            arrowHeight: style.arrowHeight,
            spacing: style.spacing,
            arrowWidth: style.arrowWidth,
            borderRadius: resolvedBorderRadius,
            horizontalMargin: style.horizontalMargin,
            topPadding: style.topPadding,
            animation: animation,
            applyCupertinoSheetTransition: applyCupertinoSheet,
            childBuilder:
                (
                  BuildContext layoutContext,
                  double? arrowOffset,
                  ArrowHorizontalDirection arrowDirection,
                ) {
                  return ChatContextMenuShell(
                    backgroundColor: resolvedBackgroundColor,
                    borderRadius: resolvedBorderRadius,
                    border: style.border,
                    padding: style.padding,
                    shadows: resolvedShadows,
                    backdropBlurSigma: style.backdropBlurSigma,
                    arrowOffset: arrowOffset,
                    horizontalArrowDirection: arrowDirection,
                    arrowHeight: style.arrowHeight,
                    arrowWidth: style.arrowWidth,
                    constraints: style.menuConstraints,
                    child: menuItems,
                  );
                },
          )
        : ChatContextMenuVerticalLayout(
            widgetRect: widgetRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            padding: style.padding,
            arrowHeight: style.arrowHeight,
            spacing: style.spacing,
            arrowWidth: style.arrowWidth,
            borderRadius: resolvedBorderRadius,
            horizontalMargin: style.horizontalMargin,
            layoutConstraints: style.layoutConstraints,
            topPadding: style.topPadding,
            animation: animation,
            applyCupertinoSheetTransition: applyCupertinoSheet,
            childBuilder:
                (
                  BuildContext layoutContext,
                  double? arrowOffset,
                  ArrowVerticalDirection arrowDirection,
                ) {
                  return ChatContextMenuShell(
                    backgroundColor: resolvedBackgroundColor,
                    borderRadius: resolvedBorderRadius,
                    border: style.border,
                    padding: style.padding,
                    shadows: resolvedShadows,
                    backdropBlurSigma: style.backdropBlurSigma,
                    arrowOffset: arrowOffset,
                    verticalArrowDirection: arrowDirection,
                    arrowHeight: style.arrowHeight,
                    arrowWidth: style.arrowWidth,
                    constraints: style.menuConstraints,
                    child: menuItems,
                  );
                },
          );

    if (!_useHoleBarrier && !_useCustomBlurredFullBarrier) {
      return menuLayer;
    }

    final Rect holeLogical = _useHoleBarrier
        ? HoleCutoutCalculator.inflateRect(widgetRect, barrierStyle.barrierAnchorPadding)
        : Rect.zero;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: HoleModalDismissScrim(
            holeRectLocal: holeLogical,
            anchorBorderRadius: _useHoleBarrier ? barrierStyle.barrierAnchorBorderRadius : null,
            dismissible: barrierDismissible,
          ),
        ),
        menuLayer,
      ],
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (animationConfig.usesCupertinoSheet) {
      return child;
    }
    if (animationConfig.animationStyle == ChatContextMenuAnimationStyle.none &&
        animationConfig.transitionsBuilder == null) {
      return child;
    }

    return LayoutBuilder(
      builder: (BuildContext layoutContext, BoxConstraints constraints) {
        final Size overlaySize = constraints.biggest.isFinite
            ? constraints.biggest
            : (MediaQuery.maybeSizeOf(layoutContext) ?? Size.zero);
        final Offset center =
            (style.positionMode == ChatContextMenuPositionMode.pointer && pointerRect != null)
            ? pointerRect!.center
            : (pointerRect?.center ?? widgetRect.center);
        final Alignment alignment = MenuPositionCalculator.normalizedOverlayAlignment(
          point: center,
          overlaySize: overlaySize,
        );
        final Animation<double> curved = animation.drive(CurveTween(curve: Curves.fastOutSlowIn));

        return animationConfig.transitionsBuilder?.call(
              layoutContext,
              animation,
              secondaryAnimation,
              center,
              alignment,
              child,
            ) ??
            FadeTransition(
              opacity: curved,
              child: ScaleTransition(scale: curved, alignment: alignment, child: child),
            );
      },
    );
  }
}
