import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_horizontal_layout.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_preview_layout.dart';
import 'package:chat_context_menu/src/layout/chat_context_menu_vertical_layout.dart';
import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:chat_context_menu/src/models/anchor_clip_result.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_barrier_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/route/hole_modal_dismiss_scrim.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:flutter/widgets.dart';

/// 承载 [ChatContextRoute] 页面主体的状态组件：协调原地纵/横向布局、超长限高滚动预览切换与遮罩点击关闭状态联动。
///
/// Stateful page host for [ChatContextRoute], coordinating in-place vertical/horizontal layouts,
/// automatic oversized scrollable preview fallback, and barrier scrim interaction sync.
class ChatContextRouteContent extends StatefulWidget {
  /// 创建一个上下文菜单路由主体组件。
  ///
  /// Creates a [ChatContextRouteContent].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [widgetRect]: 锚点在目标 Overlay 中的可见矩形 / Visible anchor rect in overlay coordinates.
  /// - [anchorClipResult]: 锚点视口裁剪完整结果 / Full viewport clipping result for the anchor.
  /// - [pointerRect]: 可选指针点击矩形 / Optional pointer-down rectangle.
  /// - [animation]: 路由主进退场动画 / Primary route animation.
  /// - [themeData]: 解析后的菜单主题数据 / Resolved menu theme data.
  /// - [actions]: 可选结构化操作项列表 / Optional structured action items.
  /// - [reactions]: 可选 Emoji 快速回应项列表 / Optional quick reaction items.
  /// - [panelLayout]: 预设操作面板布局样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 可选宫格列数 / Optional grid column count.
  /// - [submenuMode]: 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  /// - [onMoreReactionsTap]: 可选回应栏 `+` 回调 / Optional `+` callback on the reaction bar.
  /// - [customContent]: 可选自定义菜单内容组件 / Optional custom menu body widget.
  /// - [previewBuilder]: 可选超长限高滚动预览卡片构建器 / Optional oversized scrollable preview builder.
  /// - [onDismiss]: 关闭菜单回调 / Dismiss callback.
  /// - [style]: 菜单外壳与定位样式配置 / Menu visual and layout style configuration.
  /// - [barrierStyle]: 遮罩样式配置 / Barrier style configuration.
  /// - [animationConfig]: 过渡动画配置 / Transition animation configuration.
  /// - [resolvedBackgroundColor]: 解析后的外壳背景色 / Resolved menu shell background color.
  /// - [resolvedBorderRadius]: 解析后的外壳圆角 / Resolved menu shell border radius.
  /// - [resolvedShadows]: 解析后的投影列表 / Resolved menu shell shadows.
  /// - [resolvedCutoutBorderRadius]: 经裁边归零处理后的镂空圆角 / Cutout border radius after clipped-edge zeroing.
  /// - [useHoleBarrier]: 是否启用锚点镂空遮罩 / Whether anchor cutout barrier is active.
  /// - [useCustomBlurredFullBarrier]: 是否启用无镂空全屏模糊遮罩 / Whether full-screen blurred barrier is active.
  /// - [hasBody]: 是否包含操作面板或自定义内容 / Whether menu has a body panel or custom content.
  /// - [backdropKey]: 共享背景采样键 / Shared [BackdropKey] for shell and reaction bar.
  /// - [anchorScaleAnimation]: 可选单源锚点缩放动画 / Optional single-source anchor scale animation.
  /// - [suppressHoleCutout]: 动态抑制背景镂空洞的监听控制器 / Notifier dynamically suppressing the barrier cutout hole.
  /// - [dismissOnHoleTap]: 动态允许点击洞内直接关闭的监听控制器 / Notifier dynamically enabling hole-tap dismissal.
  const ChatContextRouteContent({
    super.key,
    required this.widgetRect,
    required this.anchorClipResult,
    this.pointerRect,
    required this.animation,
    required this.themeData,
    this.actions,
    this.reactions,
    required this.panelLayout,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.customContent,
    this.previewBuilder,
    this.onDismiss,
    required this.style,
    required this.barrierStyle,
    required this.animationConfig,
    required this.resolvedBackgroundColor,
    required this.resolvedBorderRadius,
    required this.resolvedShadows,
    required this.resolvedCutoutBorderRadius,
    required this.useHoleBarrier,
    required this.useCustomBlurredFullBarrier,
    required this.hasBody,
    required this.backdropKey,
    this.anchorScaleAnimation,
    required this.suppressHoleCutout,
    required this.dismissOnHoleTap,
  });

  /// 锚点可见矩形 / Visible anchor rectangle.
  final Rect widgetRect;

  /// 锚点视口裁剪完整结果 / Full anchor viewport clipping result.
  final AnchorClipResult anchorClipResult;

  /// 指针按压矩形 / Optional pointer-down rectangle.
  final Rect? pointerRect;

  /// 路由主进退场动画 / Primary route animation.
  final Animation<double> animation;

  /// 解析后的菜单主题数据 / Resolved menu theme data.
  final ChatContextMenuThemeData themeData;

  /// 可选结构化操作项列表 / Optional structured action items.
  final List<ChatContextMenuAction>? actions;

  /// 可选 Emoji 快速回应项列表 / Optional quick reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 可选宫格列数 / Optional grid column count.
  final int? gridCrossAxisCount;

  /// 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 回应栏 `+` 回调 / Optional `+` callback on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 可选自定义菜单内容组件 / Optional custom menu body widget.
  final Widget? customContent;

  /// 可选超长限高滚动预览卡片构建器 / Optional oversized scrollable preview builder.
  final ContextMenuPreviewBuilder? previewBuilder;

  /// 关闭菜单回调 / Dismiss callback.
  final VoidCallback? onDismiss;

  /// 菜单外壳与定位样式配置 / Menu visual and positioning style.
  final ChatContextMenuStyle style;

  /// 遮罩样式配置 / Barrier style configuration.
  final ChatContextMenuBarrierStyle barrierStyle;

  /// 过渡动画配置 / Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 解析后的外壳背景色 / Resolved menu shell background color.
  final Color resolvedBackgroundColor;

  /// 解析后的外壳圆角 / Resolved menu shell border radius.
  final BorderRadius resolvedBorderRadius;

  /// 解析后的投影列表 / Resolved menu shell shadows.
  final List<BoxShadow> resolvedShadows;

  /// 裁边归零后的镂空圆角 / Clipped cutout border radius.
  final BorderRadius? resolvedCutoutBorderRadius;

  /// 是否启用锚点镂空遮罩 / Whether anchor cutout barrier is active.
  final bool useHoleBarrier;

  /// 是否启用无镂空全屏模糊遮罩 / Whether full-screen blurred barrier is active.
  final bool useCustomBlurredFullBarrier;

  /// 是否包含菜单主体 / Whether this menu has a body panel or custom content.
  final bool hasBody;

  /// 共享背景采样键 / Shared [BackdropKey] for shell and reaction bar.
  final BackdropKey backdropKey;

  /// 可选单源锚点缩放动画 / Optional single-source anchor scale animation.
  final Animation<double>? anchorScaleAnimation;

  /// 动态抑制背景镂空洞控制器 / Notifier dynamically suppressing the barrier cutout hole.
  final ValueNotifier<bool> suppressHoleCutout;

  /// 动态允许点击洞内关闭控制器 / Notifier dynamically enabling hole-tap dismissal.
  final ValueNotifier<bool> dismissOnHoleTap;

  @override
  State<ChatContextRouteContent> createState() => _ChatContextRouteContentState();
}

/// [ChatContextRouteContent] 的状态实现，负责原地超长自适应与限高预览模式切换。
///
/// State for [ChatContextRouteContent], managing in-place oversized fallback and preview mode switching.
class _ChatContextRouteContentState extends State<ChatContextRouteContent> {
  /// 当前是否已启用限高可滚动预览布局 / Whether the height-capped scrollable preview layout is active.
  late bool _usePreviewLayout;

  @override
  void initState() {
    super.initState();
    _usePreviewLayout =
        widget.previewBuilder != null && widget.anchorClipResult.isOversizedVertically;
    if (_usePreviewLayout) {
      widget.suppressHoleCutout.value = true;
      widget.dismissOnHoleTap.value = true;
    }
  }

  /// 响应原地布局上报的“锚点外部空间不足”状态，按需切换预览模式或开启洞内点击关闭防死锁。
  ///
  /// Responds to layout-reported `isOverlayingAnchor`, switching to preview layout or enabling hole-tap dismissal.
  ///
  /// **参数 / Parameters:**
  /// - [isOverlaying]: 菜单是否不得不叠加悬浮在锚点内部 / Whether the menu overlays inside the anchor.
  void _handleOverlayingAnchorChanged(bool isOverlaying) {
    if (!mounted) return;
    if (isOverlaying && widget.previewBuilder != null && !_usePreviewLayout) {
      widget.suppressHoleCutout.value = true;
      widget.dismissOnHoleTap.value = true;
      setState(() => _usePreviewLayout = true);
      return;
    }
    widget.dismissOnHoleTap.value = isOverlaying || _usePreviewLayout;
  }

  @override
  Widget build(BuildContext context) {
    final bool applyCupertinoSheet = widget.animationConfig.usesCupertinoSheet;
    final ChatContextMenuShellThemeData shell = widget.themeData.shellTheme;
    final EdgeInsets effectivePadding = widget.style.padding ?? shell.padding;
    final double effectiveArrowWidth = widget.style.arrowWidth ?? shell.arrowWidth;
    final double effectiveArrowHeight = widget.hasBody
        ? (widget.style.arrowHeight ?? shell.arrowHeight)
        : 0.0;
    final double effectiveSpacing = widget.style.spacing ?? shell.spacing;
    final double effectiveHorizontalMargin =
        widget.style.horizontalMargin ?? shell.horizontalMargin;
    final double effectiveTopPadding = widget.style.topPadding ?? shell.topPadding;
    final BoxConstraints? effectiveLayoutConstraints =
        widget.style.layoutConstraints ?? shell.layoutConstraints;
    final double effectiveScale = widget.anchorScaleAnimation != null
        ? widget.barrierStyle.activeAnchorScale
        : 1.0;
    final Rect scaledAnchorRect = HoleCutoutCalculator.scaleRectFromCenter(
      rect: widget.widgetRect,
      scale: effectiveScale,
    );

    final Duration resolvedParentReverse = widget.animationConfig.resolveReverseDurationWithTheme(
      widget.themeData.motionTheme,
    );

    final Widget menuLayer;
    if (_usePreviewLayout && widget.previewBuilder != null) {
      menuLayer = ChatContextMenuPreviewLayout(
        widgetRect: widget.widgetRect,
        previewBuilder: widget.previewBuilder!,
        horizontalMargin: effectiveHorizontalMargin,
        topPadding: effectiveTopPadding,
        layoutConstraints: effectiveLayoutConstraints,
        previewBorderRadius: widget.barrierStyle.barrierAnchorBorderRadius,
        animation: widget.animation,
        applyCupertinoSheetTransition: applyCupertinoSheet,
        menuBuilder: (BuildContext _, Alignment sizeAlignment) {
          return ChatContextMenuCompositeSheet(
            actions: widget.actions,
            reactions: widget.reactions,
            panelLayout: widget.panelLayout,
            gridCrossAxisCount: widget.gridCrossAxisCount,
            submenuMode: widget.submenuMode,
            onMoreReactionsTap: widget.onMoreReactionsTap,
            customContent: widget.customContent,
            onDismiss: widget.onDismiss,
            style: widget.style,
            resolvedBackgroundColor: widget.resolvedBackgroundColor,
            resolvedBorderRadius: widget.resolvedBorderRadius,
            resolvedShadows: widget.resolvedShadows,
            arrowOffset: null,
            panelSizeAlignment: sizeAlignment,
            submenuTransitionBuilder: widget.animationConfig.submenuTransitionBuilder,
            enableBackdropBlur: true,
            backdropKey: widget.backdropKey,
            parentAnimation: widget.animation,
            parentReverseDuration: resolvedParentReverse,
          );
        },
      );
    } else if (widget.style.axis == Axis.horizontal) {
      menuLayer = ChatContextMenuHorizontalLayout(
        widgetRect: scaledAnchorRect,
        pointerRect: widget.pointerRect,
        positionMode: widget.style.positionMode,
        padding: effectivePadding,
        arrowHeight: effectiveArrowHeight,
        spacing: effectiveSpacing,
        arrowWidth: effectiveArrowWidth,
        borderRadius: widget.resolvedBorderRadius,
        horizontalMargin: effectiveHorizontalMargin,
        topPadding: effectiveTopPadding,
        animation: widget.animation,
        applyCupertinoSheetTransition: applyCupertinoSheet,
        onOverlayingAnchorChanged: _handleOverlayingAnchorChanged,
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
                actions: widget.actions,
                reactions: widget.reactions,
                panelLayout: widget.panelLayout,
                gridCrossAxisCount: widget.gridCrossAxisCount,
                submenuMode: widget.submenuMode,
                onMoreReactionsTap: widget.onMoreReactionsTap,
                customContent: widget.customContent,
                onDismiss: widget.onDismiss,
                style: widget.style,
                resolvedBackgroundColor: widget.resolvedBackgroundColor,
                resolvedBorderRadius: widget.resolvedBorderRadius,
                resolvedShadows: widget.resolvedShadows,
                arrowOffset: arrowOffset,
                horizontalArrowDirection: arrowDirection,
                arrowFromEnd: arrowFromEnd,
                panelSizeAlignment: sizeAlignment,
                submenuTransitionBuilder: widget.animationConfig.submenuTransitionBuilder,
                enableBackdropBlur: !isMeasuring,
                backdropKey: widget.backdropKey,
                parentAnimation: widget.animation,
                parentReverseDuration: resolvedParentReverse,
              );
            },
      );
    } else {
      menuLayer = ChatContextMenuVerticalLayout(
        widgetRect: scaledAnchorRect,
        pointerRect: widget.pointerRect,
        positionMode: widget.style.positionMode,
        padding: effectivePadding,
        arrowHeight: effectiveArrowHeight,
        spacing: effectiveSpacing,
        arrowWidth: effectiveArrowWidth,
        borderRadius: widget.resolvedBorderRadius,
        horizontalMargin: effectiveHorizontalMargin,
        layoutConstraints: effectiveLayoutConstraints,
        topPadding: effectiveTopPadding,
        animation: widget.animation,
        applyCupertinoSheetTransition: applyCupertinoSheet,
        onOverlayingAnchorChanged: _handleOverlayingAnchorChanged,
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
                actions: widget.actions,
                reactions: widget.reactions,
                panelLayout: widget.panelLayout,
                gridCrossAxisCount: widget.gridCrossAxisCount,
                submenuMode: widget.submenuMode,
                onMoreReactionsTap: widget.onMoreReactionsTap,
                customContent: widget.customContent,
                onDismiss: widget.onDismiss,
                style: widget.style,
                resolvedBackgroundColor: widget.resolvedBackgroundColor,
                resolvedBorderRadius: widget.resolvedBorderRadius,
                resolvedShadows: widget.resolvedShadows,
                arrowOffset: arrowOffset,
                verticalArrowDirection: arrowDirection,
                arrowFromEnd: arrowFromEnd,
                panelSizeAlignment: sizeAlignment,
                submenuTransitionBuilder: widget.animationConfig.submenuTransitionBuilder,
                enableBackdropBlur: !isMeasuring,
                backdropKey: widget.backdropKey,
                parentAnimation: widget.animation,
                parentReverseDuration: resolvedParentReverse,
              );
            },
      );
    }

    if (!widget.useHoleBarrier && !widget.useCustomBlurredFullBarrier) {
      return menuLayer;
    }

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: HoleModalDismissScrim(
            baseAnchorRectLocal: widget.useHoleBarrier ? widget.widgetRect : Rect.zero,
            barrierAnchorPadding: widget.useHoleBarrier
                ? widget.barrierStyle.barrierAnchorPadding
                : EdgeInsets.zero,
            anchorBorderRadius: widget.useHoleBarrier ? widget.resolvedCutoutBorderRadius : null,
            anchorScaleAnimation: widget.useHoleBarrier ? widget.anchorScaleAnimation : null,
            dismissOnHoleTapListenable: widget.dismissOnHoleTap,
            dismissible: widget.barrierStyle.barrierDismissible,
          ),
        ),
        menuLayer,
      ],
    );
  }
}
