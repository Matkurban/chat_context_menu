import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_horizontal_layout.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_vertical_layout.dart';
import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/layout/menu_position_calculator.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_barrier_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/route/hole_modal_barrier.dart';
import 'package:chat_context_menu/src/route/hole_modal_dismiss_scrim.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:flutter/widgets.dart';

/// 承载浮动上下文菜单的透明模态路由，支持分离双层悬浮回应栏、近边钉固双向角标定位、单源同步锚点缩放镂空、宿主主题链继承与主题化过渡动画。
///
/// Transparent modal [PopupRoute] hosting the floating context menu with split floating reaction
/// bar, near-edge-pinned directional arrow placement, single-source synchronized anchor scaling
/// & cutouts, inherited theme capture, and theme-driven transitions.
class ChatContextRoute<T> extends PopupRoute<T> {
  /// 创建一个上下文菜单路由。
  ///
  /// Creates a [ChatContextRoute].
  ///
  /// **参数 / Parameters:**
  /// - [settings]: 可选路由配置 / Optional route settings.
  /// - [requestFocus]: 是否在推入时请求焦点 / Whether to request focus when pushed.
  /// - [traversalEdgeBehavior]: 焦点遍历边界行为 / Focus traversal edge behavior.
  /// - [directionalTraversalEdgeBehavior]: 方向键焦点遍历边界行为 / Directional focus traversal edge behavior.
  /// - [widgetRect]: 锚点在目标 Navigator Overlay 坐标系中的矩形 / Anchor rect in the target navigator's overlay coordinate space.
  /// - [themeData]: 解析后的菜单主题数据 / Resolved menu theme data.
  /// - [capturedThemes]: 从宿主锚点捕获的 [InheritedTheme] 主题链 / Captured host [InheritedTheme] chain.
  /// - [actions]: 可选的结构化预设操作项列表 / Optional structured action items.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reaction items.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 可选宫格布局每行列数 / Optional number of columns in grid layout.
  /// - [submenuMode]: 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 更多回调 / Optional `+` callback on the reaction bar.
  /// - [customContent]: 可选的自定义菜单主体组件 / Optional custom menu body widget.
  /// - [onDismiss]: 关闭菜单回调 / Callback invoked to dismiss the menu.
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
    required this.widgetRect,
    required this.themeData,
    required this.capturedThemes,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.customContent,
    this.onDismiss,
    required this.style,
    required this.barrierStyle,
    required this.animationConfig,
    required this.resolvedBackgroundColor,
    required this.resolvedBorderRadius,
    required this.resolvedShadows,
    required this.resolvedBarrierColor,
    this.pointerRect,
  });

  /// 锚点在目标 Navigator Overlay 坐标系中的原始未缩放矩形 / Unscaled anchor rectangle in overlay coordinates.
  final Rect widgetRect;

  /// 解析后的菜单主题数据 / Resolved menu theme data.
  final ChatContextMenuThemeData themeData;

  /// 捕获的宿主主题链 / Captured host [InheritedTheme] chain.
  final CapturedThemes capturedThemes;

  /// 可选的结构化操作项列表 / Optional structured action items.
  final List<ChatContextMenuAction>? actions;

  /// 可选的 Emoji 快速回应项列表 / Optional quick reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 可选宫格每行列数 / Optional number of grid columns per row.
  final int? gridCrossAxisCount;

  /// 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 回应栏 `+` 更多按钮回调 / Optional `+` button callback on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 可选的自定义菜单主体组件 / Optional custom menu body widget.
  final Widget? customContent;

  /// 关闭菜单回调 / Callback to dismiss the menu.
  final VoidCallback? onDismiss;

  /// 菜单外壳与定位样式配置 / Menu visual and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 遮罩层样式、模糊与锚点镂空配置 / Barrier color, blur, and anchor cutout configuration.
  final ChatContextMenuBarrierStyle barrierStyle;

  /// 过渡动画配置 / Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 解析后的最终菜单外壳背景色 / Resolved menu shell background color.
  final Color resolvedBackgroundColor;

  /// 解析后的最终菜单外壳圆角 / Resolved menu shell border radius.
  final BorderRadius resolvedBorderRadius;

  /// 解析后的最终菜单投影列表 / Resolved menu shell shadows.
  final List<BoxShadow> resolvedShadows;

  /// 解析后的最终遮罩颜色 / Resolved modal barrier color.
  final Color resolvedBarrierColor;

  /// 指针按压矩形（Overlay 坐标系） / Pointer-down rectangle in overlay coordinates.
  final Rect? pointerRect;

  /// 缓存的单源锚点缩放动画（同步驱动原组件、镂空洞与热区） / Cached single-source anchor scale animation.
  Animation<double>? _anchorScaleAnimation;

  /// 缓存的遮罩颜色动画，避免 `changedInternalState` 重建时重复分配 / Cached barrier color animation.
  Animation<Color?>? _barrierColorAnimation;

  /// 供主菜单外壳与回应栏共享背景采样的稳定 [BackdropKey] / Stable [BackdropKey] for shell and reaction bar.
  final BackdropKey _menuBackdropKey = BackdropKey();

  /// 获取单源锚点缩放动画；当 `activeAnchorScale == 1.0` 或路由尚未安装动画时返回 `null`。
  ///
  /// Returns the single-source anchor scale animation, or `null` when `activeAnchorScale == 1.0`
  /// or the route animation is not yet installed.
  Animation<double>? get anchorScaleAnimation {
    if (barrierStyle.activeAnchorScale == 1.0) return null;
    final Animation<double>? routeAnim = animation;
    if (routeAnim == null) return null;
    if (_anchorScaleAnimation != null) return _anchorScaleAnimation;
    final int routeUs = transitionDuration.inMicroseconds;
    final double endInterval = routeUs > 0
        ? (themeData.motionTheme.anchorScaleDuration.inMicroseconds / routeUs).clamp(0.05, 1.0)
        : 1.0;
    return _anchorScaleAnimation = routeAnim
        .drive(
          CurveTween(
            curve: Interval(0.0, endInterval, curve: themeData.motionTheme.anchorScaleCurve),
          ),
        )
        .drive(Tween<double>(begin: 1.0, end: barrierStyle.activeAnchorScale));
  }

  /// 惰性构造并缓存遮罩颜色动画（仅在路由动画安装后缓存） / Lazily creates and caches the barrier color animation.
  Animation<Color?> get _resolvedBarrierColorAnimation {
    final Animation<double>? routeAnim = animation;
    final ColorTween colorTween = ColorTween(
      begin: resolvedBarrierColor.withValues(alpha: 0.0),
      end: resolvedBarrierColor,
    );
    if (routeAnim == null) {
      return AlwaysStoppedAnimation<Color?>(resolvedBarrierColor.withValues(alpha: 0.0));
    }
    return _barrierColorAnimation ??= routeAnim
        .drive(CurveTween(curve: barrierCurve))
        .drive(colorTween);
  }

  /// 是否配置了可见遮罩色或遮罩毛玻璃模糊 / Whether a visible barrier color or backdrop blur is active.
  bool get _hasVisibleBarrierOrBlur =>
      resolvedBarrierColor.a > 0 || barrierStyle.barrierBlurSigma > 0;

  /// 是否需要渲染带锚点镂空洞的自定义遮罩层 / Whether to render the custom hole-cutout modal barrier.
  bool get _useHoleBarrier => barrierStyle.excludeAnchorFromBarrier && _hasVisibleBarrierOrBlur;

  /// 是否需要渲染不镂空但带全屏毛玻璃模糊的自定义遮罩层 / Whether to render a full-screen blurred barrier.
  bool get _useCustomBlurredFullBarrier =>
      !barrierStyle.excludeAnchorFromBarrier && barrierStyle.barrierBlurSigma > 0;

  /// 当前菜单是否包含除快速回应栏以外的主体面板或自定义内容 / Whether this menu has a body panel or custom content.
  bool get _hasBody => customContent != null || (actions != null && actions!.isNotEmpty);

  @override
  bool get barrierDismissible => barrierStyle.barrierDismissible;

  @override
  Color? get barrierColor =>
      (_useHoleBarrier || _useCustomBlurredFullBarrier) ? null : resolvedBarrierColor;

  @override
  String? get barrierLabel => 'chat_context_menu';

  @override
  bool get maintainState => false;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => false;

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  Duration get transitionDuration =>
      animationConfig.resolveDurationWithTheme(themeData.motionTheme);

  @override
  Duration get reverseTransitionDuration =>
      animationConfig.resolveReverseDurationWithTheme(themeData.motionTheme);

  @override
  Widget buildModalBarrier() {
    if (offstage) {
      return const SizedBox.shrink();
    }
    if (!_useHoleBarrier && !_useCustomBlurredFullBarrier) {
      return super.buildModalBarrier();
    }
    return HoleModalBarrier(
      animation: _resolvedBarrierColorAnimation,
      progressAnimation: animation ?? kAlwaysDismissedAnimation,
      blurSigma: barrierStyle.barrierBlurSigma,
      baseAnchorRectLogical: _useHoleBarrier ? widgetRect : Rect.zero,
      barrierAnchorPadding: _useHoleBarrier ? barrierStyle.barrierAnchorPadding : EdgeInsets.zero,
      anchorBorderRadius: _useHoleBarrier ? barrierStyle.barrierAnchorBorderRadius : null,
      anchorScaleAnimation: _useHoleBarrier ? anchorScaleAnimation : null,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final bool applyCupertinoSheet = animationConfig.usesCupertinoSheet;
    final ChatContextMenuShellThemeData shell = themeData.shellTheme;
    final EdgeInsets effectivePadding = style.padding ?? shell.padding;
    final double effectiveArrowWidth = style.arrowWidth ?? shell.arrowWidth;
    final double effectiveArrowHeight = _hasBody ? (style.arrowHeight ?? shell.arrowHeight) : 0.0;
    final double effectiveSpacing = style.spacing ?? shell.spacing;
    final double effectiveHorizontalMargin = style.horizontalMargin ?? shell.horizontalMargin;
    final double effectiveTopPadding = style.topPadding ?? shell.topPadding;
    final BoxConstraints? effectiveLayoutConstraints =
        style.layoutConstraints ?? shell.layoutConstraints;
    final Rect scaledAnchorRect = HoleCutoutCalculator.scaleRectFromCenter(
      rect: widgetRect,
      scale: barrierStyle.activeAnchorScale,
    );

    final Widget menuLayer = style.axis == Axis.horizontal
        ? ChatContextMenuHorizontalLayout(
            widgetRect: scaledAnchorRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            padding: effectivePadding,
            arrowHeight: effectiveArrowHeight,
            spacing: effectiveSpacing,
            arrowWidth: effectiveArrowWidth,
            borderRadius: resolvedBorderRadius,
            horizontalMargin: effectiveHorizontalMargin,
            topPadding: effectiveTopPadding,
            animation: animation,
            applyCupertinoSheetTransition: applyCupertinoSheet,
            childBuilder:
                (
                  BuildContext layoutContext,
                  double? arrowOffset,
                  ArrowHorizontalDirection arrowDirection,
                  bool arrowFromEnd,
                  Alignment sizeAlignment,
                  bool isMeasuring,
                ) {
                  return ChatContextMenuCompositeSheet(
                    actions: actions,
                    reactions: reactions,
                    panelLayout: panelLayout,
                    gridCrossAxisCount: gridCrossAxisCount,
                    submenuMode: submenuMode,
                    onMoreReactionsTap: onMoreReactionsTap,
                    customContent: customContent,
                    onDismiss: onDismiss,
                    style: style,
                    resolvedBackgroundColor: resolvedBackgroundColor,
                    resolvedBorderRadius: resolvedBorderRadius,
                    resolvedShadows: resolvedShadows,
                    arrowOffset: arrowOffset,
                    horizontalArrowDirection: arrowDirection,
                    arrowFromEnd: arrowFromEnd,
                    panelSizeAlignment: sizeAlignment,
                    submenuTransitionBuilder: animationConfig.submenuTransitionBuilder,
                    enableBackdropBlur: !isMeasuring,
                    backdropKey: _menuBackdropKey,
                  );
                },
          )
        : ChatContextMenuVerticalLayout(
            widgetRect: scaledAnchorRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            padding: effectivePadding,
            arrowHeight: effectiveArrowHeight,
            spacing: effectiveSpacing,
            arrowWidth: effectiveArrowWidth,
            borderRadius: resolvedBorderRadius,
            horizontalMargin: effectiveHorizontalMargin,
            layoutConstraints: effectiveLayoutConstraints,
            topPadding: effectiveTopPadding,
            animation: animation,
            applyCupertinoSheetTransition: applyCupertinoSheet,
            childBuilder:
                (
                  BuildContext layoutContext,
                  double? arrowOffset,
                  ArrowVerticalDirection arrowDirection,
                  bool arrowFromEnd,
                  Alignment sizeAlignment,
                  bool isMeasuring,
                ) {
                  return ChatContextMenuCompositeSheet(
                    actions: actions,
                    reactions: reactions,
                    panelLayout: panelLayout,
                    gridCrossAxisCount: gridCrossAxisCount,
                    submenuMode: submenuMode,
                    onMoreReactionsTap: onMoreReactionsTap,
                    customContent: customContent,
                    onDismiss: onDismiss,
                    style: style,
                    resolvedBackgroundColor: resolvedBackgroundColor,
                    resolvedBorderRadius: resolvedBorderRadius,
                    resolvedShadows: resolvedShadows,
                    arrowOffset: arrowOffset,
                    verticalArrowDirection: arrowDirection,
                    arrowFromEnd: arrowFromEnd,
                    panelSizeAlignment: sizeAlignment,
                    submenuTransitionBuilder: animationConfig.submenuTransitionBuilder,
                    enableBackdropBlur: !isMeasuring,
                    backdropKey: _menuBackdropKey,
                  );
                },
          );

    final Widget content;
    if (!_useHoleBarrier && !_useCustomBlurredFullBarrier) {
      content = menuLayer;
    } else {
      content = Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: HoleModalDismissScrim(
              baseAnchorRectLocal: _useHoleBarrier ? widgetRect : Rect.zero,
              barrierAnchorPadding: _useHoleBarrier
                  ? barrierStyle.barrierAnchorPadding
                  : EdgeInsets.zero,
              anchorBorderRadius: _useHoleBarrier ? barrierStyle.barrierAnchorBorderRadius : null,
              anchorScaleAnimation: _useHoleBarrier ? anchorScaleAnimation : null,
              dismissible: barrierDismissible,
            ),
          ),
          menuLayer,
        ],
      );
    }

    return capturedThemes.wrap(
      ChatContextMenuTheme(
        data: themeData,
        child: DefaultTextStyle.merge(style: themeData.resolvedDefaultTextStyle, child: content),
      ),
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
        final Animation<double> curved = animation.drive(
          CurveTween(curve: themeData.motionTheme.scaleFadeCurve),
        );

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
