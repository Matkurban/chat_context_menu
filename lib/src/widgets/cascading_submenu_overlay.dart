import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/layout/cascading_submenu_position_calculator.dart';
import 'package:chat_context_menu/src/models/cascading_submenu_geometry.dart';
import 'package:chat_context_menu/src/models/cascading_submenu_shell_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_panel_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_action_tile.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 渲染单个独立侧边级联二级子面板浮层的组件：首帧离屏测量后智能定位、左右自动翻转、支持多级嵌套与无 `ClipRect` 淡入轻滑及反向退场过渡。
///
/// Widget rendering a single independent cascading submenu overlay with offscreen measurement, viewport-safe left/right flipping, multi-level nesting, and zero-`ClipRect` fade/slide entrance and exit transitions.
class CascadingSubmenuOverlay extends StatefulWidget {
  /// 创建一个独立级联二级子面板浮层组件。
  ///
  /// Creates a [CascadingSubmenuOverlay].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [level]: 当前级联层级索引（顶层父面板为 `0`，第一级侧边子面板为 `1`） / Nesting level index (`1` for first cascading submenu).
  /// - [actions]: 本级子菜单操作项列表 / Action items displayed in this submenu level.
  /// - [triggerRect]: 触发行在 Overlay 坐标系中的矩形 / Trigger tile rectangle in overlay coordinates.
  /// - [parentPanelRect]: 父面板外壳在 Overlay 坐标系中的矩形 / Parent panel shell rectangle in overlay coordinates.
  /// - [parentIsHorizontalBar]: 父面板是否为横向栏布局 / Whether the parent panel uses `horizontalBar` layout.
  /// - [preferLeft]: 是否优先向左翻转展开 / Whether to prefer opening to the left.
  /// - [overlaySize]: 目标 Overlay 尺寸 / Hosting overlay dimensions.
  /// - [shellStyle]: 从父菜单继承的外壳视觉令牌 / Shell visual tokens inherited from the parent menu.
  /// - [listMinWidth]: 可选纵向列表最小宽度 / Optional minimum list width.
  /// - [listMaxWidth]: 可选纵向列表最大宽度 / Optional maximum list width.
  /// - [submenuTransitionBuilder]: 可选自定义二级菜单过渡构建器 / Optional custom submenu transition builder.
  /// - [shellKey]: 绑定至本级 [ChatContextMenuShell] 的键（供下级子菜单定位使用） / [GlobalKey] attached to this level's [ChatContextMenuShell].
  /// - [activeActionIds]: 各级当前展开项 ID 监听源，用于高亮父级已展开行 / Listenable map of open action IDs per level for parent row highlighting.
  /// - [onOpenedDirectionResolved]: 定位完成后回传是否向左展开的回调 / Callback reporting resolved `openedToLeft` direction.
  /// - [onRegisterExit]: 注册本级子面板反向退场触发入口的回调 / Callback registering the reverse-exit trigger function for this overlay.
  /// - [onActionTap]: 点击本级操作项时的回调 / Callback invoked when an item in this submenu is tapped.
  /// - [onActionHover]: 鼠标悬停在本级操作项上时的回调 / Callback invoked when hover state changes on an item.
  /// - [onPanelMouseEnter]: 鼠标进入本级子面板区域时的回调（用于取消延迟关闭定时器） / Callback invoked when pointer enters this submenu card.
  const CascadingSubmenuOverlay({
    super.key,
    required this.level,
    required this.actions,
    required this.triggerRect,
    required this.parentPanelRect,
    required this.parentIsHorizontalBar,
    required this.preferLeft,
    required this.overlaySize,
    required this.shellStyle,
    this.listMinWidth,
    this.listMaxWidth,
    this.submenuTransitionBuilder,
    required this.shellKey,
    required this.activeActionIds,
    this.onOpenedDirectionResolved,
    this.onRegisterExit,
    required this.onActionTap,
    required this.onActionHover,
    required this.onPanelMouseEnter,
  });

  /// 当前级联层级索引（`1` 表示一级侧边子面板） / Current nesting level index (`1` for first cascading submenu).
  final int level;

  /// 本级子菜单操作项列表 / Action items for this submenu level.
  final List<ChatContextMenuAction> actions;

  /// 触发行在 Overlay 坐标系中的矩形 / Trigger tile rectangle in overlay coordinates.
  final Rect triggerRect;

  /// 父面板外壳在 Overlay 坐标系中的矩形 / Parent panel shell rectangle in overlay coordinates.
  final Rect parentPanelRect;

  /// 父面板是否为横向栏布局 / Whether the parent panel uses `horizontalBar` layout.
  final bool parentIsHorizontalBar;

  /// 是否优先向左翻转展开 / Whether to prefer opening to the left.
  final bool preferLeft;

  /// 目标 Overlay 尺寸 / Hosting overlay size.
  final Size overlaySize;

  /// 从父菜单继承的外壳视觉令牌 / Shell visual tokens inherited from the parent menu.
  final CascadingSubmenuShellStyle shellStyle;

  /// 可选列表最小宽度 / Optional minimum list width.
  final double? listMinWidth;

  /// 可选列表最大宽度 / Optional maximum list width.
  final double? listMaxWidth;

  /// 可选自定义过渡构建器 / Optional custom submenu transition builder.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 绑定至本级外壳的 [GlobalKey] / [GlobalKey] attached to this level's shell.
  final GlobalKey shellKey;

  /// 各级已展开操作项 ID 映射监听源 / Listenable map of open action IDs per level.
  final ValueListenable<Map<int, String>> activeActionIds;

  /// 定位完成后通知展开方向的回调 / Callback invoked when left/right placement is resolved.
  final ValueChanged<bool>? onOpenedDirectionResolved;

  /// 注册反向退场触发入口的回调 / Callback registering this overlay's reverse-exit trigger.
  final ValueChanged<
    void Function({
      required Duration delay,
      Duration? maxReverseDuration,
      required VoidCallback onFinished,
    })
  >?
  onRegisterExit;

  /// 点击本级操作项时的回调 / Callback invoked when an item is activated.
  final void Function(ChatContextMenuAction action, BuildContext tileContext) onActionTap;

  /// 鼠标悬停本级操作项时的回调 / Callback invoked when an item's hover state changes.
  final void Function(ChatContextMenuAction action, bool isHovered, BuildContext tileContext)
  onActionHover;

  /// 鼠标进入本级子面板区域时的回调 / Callback invoked when pointer enters this submenu card.
  final VoidCallback onPanelMouseEnter;

  @override
  State<CascadingSubmenuOverlay> createState() => _CascadingSubmenuOverlayState();
}

/// [CascadingSubmenuOverlay] 的状态实现，负责离屏首帧测量、几何定位与双向进退场动效驱动。
///
/// State for [CascadingSubmenuOverlay], managing offscreen measurement, geometry positioning, and forward/reverse animations.
class _CascadingSubmenuOverlayState extends State<CascadingSubmenuOverlay>
    with SingleTickerProviderStateMixin {
  /// 首帧离屏测量尺寸使用的 [GlobalKey] / [GlobalKey] for initial offscreen measurement.
  final GlobalKey _measureKey = GlobalKey();

  /// 进退场淡入轻滑动画控制器 / Entrance and exit fade/slide animation controller.
  late final AnimationController _controller;

  /// 双向曲线包装动画（区分入场与退场曲线） / Bidirectional curved animation supporting distinct entrance and exit curves.
  late final CurvedAnimation _curvedAnimation;

  /// 定位计算完成后的几何结果 / Resolved placement geometry (`null` while measuring).
  CascadingSubmenuGeometry? _geometry;

  /// 当前是否处于反向退场动画阶段 / Whether this overlay has started its reverse exit transition.
  bool _isExiting = false;

  /// 退场完成回调是否已触发（防重复回调） / Guard ensuring the exit completion callback runs at most once.
  bool _exitCompleted = false;

  /// 基础反向退场曲线（用于拼接交错延迟区间） / Base exit curve wrapped with stagger [Interval] when delayed.
  Curve _baseReverseCurve = Curves.easeInCubic;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration.zero);
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    widget.onRegisterExit?.call(_startExit);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndPosition());
  }

  /// 读取首帧测得的子面板自然尺寸，计算视口安全位置并启动入场动画。
  ///
  /// Reads measured submenu size, computes viewport-safe placement, and starts the entrance animation.
  void _measureAndPosition() {
    if (!mounted || _isExiting) return;
    final RenderBox? box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final ChatContextMenuShellThemeData shell = theme.shellTheme;
    final ChatContextMenuMotionThemeData motion = theme.motionTheme;
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final Size effectiveOverlay = widget.overlaySize.isEmpty
        ? (media?.size ?? Size.zero)
        : widget.overlaySize;
    if (effectiveOverlay.isEmpty) return;

    _controller.duration = motion.cascadingSubmenuDuration;
    _controller.reverseDuration = motion.cascadingSubmenuExitDuration;
    _baseReverseCurve = motion.cascadingSubmenuExitCurve;
    _curvedAnimation.curve = motion.cascadingSubmenuCurve;
    _curvedAnimation.reverseCurve = _baseReverseCurve;

    final CascadingSubmenuGeometry geometry = CascadingSubmenuPositionCalculator.compute(
      submenuSize: box.size,
      overlaySize: effectiveOverlay,
      triggerRect: widget.triggerRect,
      parentPanelRect: widget.parentPanelRect,
      parentIsHorizontalBar: widget.parentIsHorizontalBar,
      mediaPadding: media?.padding ?? EdgeInsets.zero,
      viewInsetsBottom: media?.viewInsets.bottom ?? 0.0,
      horizontalMargin: widget.shellStyle.horizontalMargin ?? shell.horizontalMargin,
      topPadding: widget.shellStyle.topPadding ?? shell.topPadding,
      gap: panel.cascadingSubmenuGap,
      verticalOffset: panel.cascadingSubmenuVerticalOffset,
      preferLeft: widget.preferLeft,
    );

    widget.onOpenedDirectionResolved?.call(geometry.openedToLeft);
    setState(() => _geometry = geometry);
    _controller.forward();
  }

  /// 启动本级子面板的反向淡出轻滑退场动画并在结束时通知协调器回收浮层。
  ///
  /// Starts the Ticker-synchronized reverse fade/slide exit animation with optional stagger [delay] and [maxReverseDuration] clamping, invoking [onFinished] once complete.
  ///
  /// **参数 / Parameters:**
  /// - [delay]: 交错退场延迟时长（通过反向曲线区间同步驱动） / Stagger delay encoded into the reverse curve interval.
  /// - [maxReverseDuration]: 可选单级退场时长上限，用于确保子面板先于主面板完成退场 / Optional maximum per-level reverse duration cap.
  /// - [onFinished]: 退场完成后的回收回调（至多触发一次） / Cleanup callback invoked at most once when finished.
  void _startExit({
    required Duration delay,
    Duration? maxReverseDuration,
    required VoidCallback onFinished,
  }) {
    if (_isExiting) return;
    _isExiting = true;
    if (mounted) setState(() {});

    void finishOnce() {
      if (_exitCompleted) return;
      _exitCompleted = true;
      onFinished();
    }

    Duration baseReverse = _controller.reverseDuration ?? Duration.zero;
    if (maxReverseDuration != null &&
        maxReverseDuration >= Duration.zero &&
        baseReverse > maxReverseDuration) {
      baseReverse = maxReverseDuration;
    }
    if (!mounted || _controller.value <= 0.0 || baseReverse == Duration.zero) {
      finishOnce();
      return;
    }
    if (delay > Duration.zero) {
      final Duration totalReverse = delay + baseReverse;
      final double activeFraction = (baseReverse.inMicroseconds / totalReverse.inMicroseconds)
          .clamp(0.01, 1.0);
      _controller.reverseDuration = totalReverse;
      _curvedAnimation.reverseCurve = Interval(
        0.0,
        activeFraction,
        curve: _baseReverseCurve.flipped,
      );
    } else {
      _controller.reverseDuration = baseReverse;
      _curvedAnimation.reverseCurve = _baseReverseCurve.flipped;
    }
    _controller.reverse().whenCompleteOrCancel(finishOnce);
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final ChatContextMenuMotionThemeData motion = theme.motionTheme;
    final double minWidth = widget.listMinWidth ?? panel.listMinWidth;
    final double maxWidth = widget.listMaxWidth ?? panel.listMaxWidth;
    final CascadingSubmenuGeometry? geometry = _geometry;

    final Widget listBody = ValueListenableBuilder<Map<int, String>>(
      valueListenable: widget.activeActionIds,
      builder: (BuildContext _, Map<int, String> openMap, Widget? _) {
        final String? highlightedId = openMap[widget.level];
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: minWidth,
            maxWidth: maxWidth >= minWidth ? maxWidth : minWidth,
          ),
          child: SingleChildScrollView(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < widget.actions.length; i++) ...<Widget>[
                    if (i > 0 &&
                        widget.actions[i].isDestructive &&
                        !widget.actions[i - 1].isDestructive)
                      Container(
                        height: theme.dividerThickness,
                        margin: panel.verticalDividerMargin,
                        color: theme.dividerColor,
                      ),
                    ChatContextMenuActionTile(
                      action: widget.actions[i],
                      layout: ChatContextMenuPanelLayout.verticalList,
                      isHighlighted:
                          highlightedId == (widget.actions[i].id ?? widget.actions[i].label),
                      onActivate: () {},
                      onActivateWithContext: (BuildContext tileCtx) =>
                          widget.onActionTap(widget.actions[i], tileCtx),
                      onHoverChanged: (bool hovered, BuildContext tileCtx) =>
                          widget.onActionHover(widget.actions[i], hovered, tileCtx),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    final Widget shellCard = ChatContextMenuShell(
      key: geometry == null ? null : widget.shellKey,
      backgroundColor: widget.shellStyle.backgroundColor,
      borderRadius: widget.shellStyle.borderRadius,
      border: widget.shellStyle.border,
      padding: widget.shellStyle.padding,
      shadows: widget.shellStyle.shadows,
      backdropBlurSigma: widget.shellStyle.backdropBlurSigma,
      arrowOffset: null,
      child: listBody,
    );

    if (geometry == null) {
      return Positioned(
        left: -9999,
        top: -9999,
        child: Opacity(
          opacity: 0,
          child: KeyedSubtree(key: _measureKey, child: shellCard),
        ),
      );
    }

    final Widget constrainedCard = geometry.maxHeight == null
        ? shellCard
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: geometry.maxHeight!),
            child: shellCard,
          );

    final ChatContextMenuSubmenuTransitionBuilder? customTransition =
        widget.submenuTransitionBuilder ?? motion.submenuTransitionBuilder;
    final double slide = motion.cascadingSubmenuSlideOffset;
    final double beginDx = geometry.openedToLeft ? slide : -slide;

    final Widget animatedCard = customTransition != null
        ? customTransition(context, _curvedAnimation, !_isExiting, !_isExiting, constrainedCard)
        : FadeTransition(
            opacity: _curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(beginDx, 0),
                end: Offset.zero,
              ).animate(_curvedAnimation),
              child: constrainedCard,
            ),
          );

    return Positioned(
      left: geometry.offset.dx,
      top: geometry.offset.dy,
      child: IgnorePointer(
        ignoring: _isExiting,
        child: MouseRegion(onEnter: (_) => widget.onPanelMouseEnter(), child: animatedCard),
      ),
    );
  }
}
