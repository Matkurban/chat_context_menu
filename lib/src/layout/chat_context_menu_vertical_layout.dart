import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/layout/menu_position_calculator.dart';
import 'package:chat_context_menu/src/models/menu_layout_geometry.dart';
import 'package:chat_context_menu/src/route/sheet_scale_alignment_resolver.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_sheet_transition.dart';
import 'package:flutter/widgets.dart';

/// 纵向弹出菜单的动态测量与近边钉固安全定位布局容器。
///
/// Dynamic measurement and near-edge-pinned viewport-safe vertical positioning container for route-based context menus.
class ChatContextMenuVerticalLayout extends StatefulWidget {
  /// 创建一个纵向菜单布局容器。
  ///
  /// Creates a [ChatContextMenuVerticalLayout].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [widgetRect]: 锚点组件在目标 Overlay 坐标系中的矩形 / Anchor rect in the target overlay coordinate space.
  /// - [pointerRect]: 可选的指针点击矩形（Overlay 坐标系） / Optional pointer rect in overlay coordinates.
  /// - [positionMode]: 菜单定位模式 / Menu positioning mode.
  /// - [childBuilder]: 依据计算出的角标偏移、方向、参考边与形变对齐基准构建菜单外壳的回调 / Builder receiving resolved arrow offset, direction, trailing-edge flag, and morph alignment.
  /// - [padding]: 菜单内容内边距 / Menu inner padding.
  /// - [arrowHeight]: 角标高度 / Arrow height.
  /// - [spacing]: 菜单与锚点间距 / Spacing gap between menu and anchor.
  /// - [arrowWidth]: 角标底边宽度 / Arrow base width.
  /// - [borderRadius]: 菜单主体圆角 / Menu body border radius.
  /// - [horizontalMargin]: 左右边缘最小留白 / Minimum horizontal viewport margin.
  /// - [layoutConstraints]: 可选可用布局区域约束 / Optional available layout constraints.
  /// - [topPadding]: 额外顶部保留间距 / Extra top clearance.
  /// - [animation]: 可选过渡动画 / Optional route animation.
  /// - [applyCupertinoSheetTransition]: 是否在定位后包裹 Cupertino 弹性菜单过渡 / Whether to wrap the positioned menu in [ChatContextMenuSheetTransition].
  /// - [onOverlayingAnchorChanged]: 当锚点外部空间不足、菜单是否叠加于锚点内部状态变化时的通知回调 / Optional callback invoked when `isOverlayingAnchor` status updates.
  const ChatContextMenuVerticalLayout({
    super.key,
    required this.widgetRect,
    this.pointerRect,
    this.positionMode = ChatContextMenuPositionMode.outside,
    required this.childBuilder,
    required this.padding,
    required this.arrowHeight,
    required this.spacing,
    required this.arrowWidth,
    required this.borderRadius,
    required this.horizontalMargin,
    this.layoutConstraints,
    required this.topPadding,
    this.animation,
    this.applyCupertinoSheetTransition = false,
    this.onOverlayingAnchorChanged,
  });

  /// 锚点矩形（Overlay 坐标系） / Anchor rectangle in overlay coordinates.
  final Rect widgetRect;

  /// 指针按压矩形（Overlay 坐标系） / Pointer-down rectangle in overlay coordinates.
  final Rect? pointerRect;

  /// 菜单定位模式 / Menu positioning mode.
  final ChatContextMenuPositionMode positionMode;

  /// 菜单内容构建器 / Menu content builder.
  final Widget Function(
    BuildContext context,
    double? arrowOffset,
    ArrowVerticalDirection arrowDirection,
    bool arrowFromEnd,
    Alignment sizeAlignment,
    bool isMeasuring,
  )
  childBuilder;

  /// 菜单内边距 / Menu inner padding.
  final EdgeInsets padding;

  /// 角标高度 / Arrow height.
  final double arrowHeight;

  /// 菜单与锚点间距 / Spacing gap between menu and anchor.
  final double spacing;

  /// 角标宽度 / Arrow base width.
  final double arrowWidth;

  /// 菜单圆角 / Menu corner radius.
  final BorderRadius borderRadius;

  /// 左右最小留白 / Minimum horizontal margin.
  final double horizontalMargin;

  /// 可用布局区域约束 / Optional layout area constraints.
  final BoxConstraints? layoutConstraints;

  /// 额外顶部留白 / Extra top padding.
  final double topPadding;

  /// 驱动过渡动画 / Driving route animation.
  final Animation<double>? animation;

  /// 是否应用 Cupertino 弹性菜单过渡 / Whether to apply the Cupertino sheet transition.
  final bool applyCupertinoSheetTransition;

  /// 菜单叠加悬浮状态变化通知回调 / Callback reporting whether the menu overlays the anchor.
  final ValueChanged<bool>? onOverlayingAnchorChanged;

  @override
  State<ChatContextMenuVerticalLayout> createState() => _ChatContextMenuVerticalLayoutState();
}

/// [ChatContextMenuVerticalLayout] 的状态实现，负责离屏首帧测量与视口变化时的安全重算。
///
/// State for [ChatContextMenuVerticalLayout], managing initial measurement and viewport-change recalculation.
class _ChatContextMenuVerticalLayoutState extends State<ChatContextMenuVerticalLayout> {
  /// 首帧测量菜单内容尺寸使用的 [GlobalKey] / [GlobalKey] used to measure menu size on the initial frame.
  final GlobalKey _childKey = GlobalKey();

  /// 计算得到的最终菜单定位几何结果 / Computed layout geometry for positioning the menu.
  MenuLayoutGeometry? _geometry;

  /// 最近一次测量得到的菜单内容尺寸 / Last measured size of the menu content.
  Size? _lastMeasuredSize;

  /// 上次计算时的屏幕视口尺寸 / Last observed `MediaQuery.size`.
  Size? _lastViewportSize;

  /// 上次计算时的系统安全区内边距 / Last observed `MediaQuery.padding`.
  EdgeInsets? _lastMediaPadding;

  /// 上次计算时的底部软键盘遮挡高度 / Last observed `MediaQuery.viewInsets.bottom`.
  double? _lastViewInsetsBottom;

  /// 是否已调度帧尾重算，用于合并同一帧内的多次触发 / Guard coalescing duplicate post-frame recalculations.
  bool _pendingRecalc = false;

  @override
  void initState() {
    super.initState();
    _scheduleCalculatePosition();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    if (media == null) return;
    if (_geometry != null &&
        (_lastViewportSize != media.size ||
            _lastMediaPadding != media.padding ||
            _lastViewInsetsBottom != media.viewInsets.bottom)) {
      _scheduleCalculatePosition();
    }
  }

  /// 调度一次帧尾定位计算 / Schedules a single post-frame position calculation.
  void _scheduleCalculatePosition() {
    if (_pendingRecalc) return;
    _pendingRecalc = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingRecalc = false;
      _calculatePosition();
    });
  }

  /// 读取测量后的菜单尺寸并计算纵向安全定位几何结果 / Computes vertical viewport-safe menu geometry from measured size.
  void _calculatePosition() {
    if (!mounted) return;
    final RenderBox? renderBox = _childKey.currentContext?.findRenderObject() as RenderBox?;
    final Size? measuredSize = (renderBox != null && renderBox.hasSize)
        ? renderBox.size
        : _lastMeasuredSize;
    if (measuredSize == null) return;
    _lastMeasuredSize = measuredSize;

    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final RenderBox? layoutBox = context.findRenderObject() as RenderBox?;
    final Size overlaySize = (layoutBox != null && layoutBox.hasSize && layoutBox.size.isFinite)
        ? layoutBox.size
        : (media?.size ?? Size.zero);
    if (overlaySize.isEmpty) return;

    final EdgeInsets mediaPadding = media?.padding ?? EdgeInsets.zero;
    final double viewInsetsBottom = media?.viewInsets.bottom ?? 0.0;
    _lastViewportSize = media?.size;
    _lastMediaPadding = mediaPadding;
    _lastViewInsetsBottom = viewInsetsBottom;

    final MenuLayoutGeometry nextGeometry = MenuPositionCalculator.computeVertical(
      menuSize: measuredSize,
      overlaySize: overlaySize,
      anchorRect: widget.widgetRect,
      pointerRect: widget.pointerRect,
      positionMode: widget.positionMode,
      mediaPadding: mediaPadding,
      viewInsetsBottom: viewInsetsBottom,
      topPadding: widget.topPadding,
      horizontalMargin: widget.horizontalMargin,
      spacing: widget.spacing,
      arrowHeight: widget.arrowHeight,
      arrowWidth: widget.arrowWidth,
      borderRadius: widget.borderRadius,
      layoutConstraints: widget.layoutConstraints,
    );

    if (mounted && nextGeometry != _geometry) {
      final bool? prevOverlaying = _geometry?.isOverlayingAnchor;
      setState(() {
        _geometry = nextGeometry;
      });
      if (prevOverlaying != nextGeometry.isOverlayingAnchor) {
        widget.onOverlayingAnchorChanged?.call(nextGeometry.isOverlayingAnchor);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MenuLayoutGeometry? geometry = _geometry;
    if (geometry == null) {
      return Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            child: Opacity(
              opacity: 0,
              child: KeyedSubtree(
                key: _childKey,
                child: widget.childBuilder(
                  context,
                  null,
                  ArrowVerticalDirection.down,
                  false,
                  Alignment.topLeft,
                  true,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final ArrowVerticalDirection arrowDirection =
        geometry.verticalArrow ?? ArrowVerticalDirection.down;
    final bool pinVerticalToBottom = arrowDirection == ArrowVerticalDirection.down;
    final bool pinHorizontalToEnd = geometry.arrowOffset > geometry.constrainedSize.width / 2;
    final double effectiveArrowOffset = pinHorizontalToEnd
        ? (geometry.constrainedSize.width - geometry.arrowOffset)
        : geometry.arrowOffset;
    final double? passedArrowOffset = geometry.isOverlayingAnchor ? null : effectiveArrowOffset;
    final double effectiveArrowHeight = geometry.isOverlayingAnchor ? 0.0 : widget.arrowHeight;
    final Alignment sizeAlignment = Alignment(
      pinHorizontalToEnd ? 1.0 : -1.0,
      pinVerticalToBottom ? 1.0 : -1.0,
    );

    final Widget rawMenu = widget.childBuilder(
      context,
      passedArrowOffset,
      arrowDirection,
      pinHorizontalToEnd,
      sizeAlignment,
      false,
    );
    final Widget constrainedMenu = geometry.maxHeight == null
        ? rawMenu
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: geometry.maxHeight!),
            child: rawMenu,
          );

    final Animation<double>? animation = widget.animation;
    final Widget positionedChild = (widget.applyCupertinoSheetTransition && animation != null)
        ? ChatContextMenuSheetTransition(
            animation: animation,
            alignment: SheetScaleAlignmentResolver.resolve(
              axis: Axis.vertical,
              vertical: arrowDirection,
              arrowOffset: geometry.arrowOffset,
              menuSize: geometry.constrainedSize,
            ),
            child: constrainedMenu,
          )
        : constrainedMenu;

    final double visualRight = geometry.menuOffset.dx + geometry.constrainedSize.width;
    final double visualBottom =
        geometry.menuOffset.dy + geometry.constrainedSize.height + effectiveArrowHeight;
    final bool canPinRight = pinHorizontalToEnd && geometry.overlaySize.width > 0;
    final bool canPinBottom = pinVerticalToBottom && geometry.overlaySize.height > 0;

    return Stack(
      children: <Widget>[
        Positioned(
          left: canPinRight ? null : geometry.menuOffset.dx,
          right: canPinRight ? geometry.overlaySize.width - visualRight : null,
          top: canPinBottom ? null : geometry.menuOffset.dy,
          bottom: canPinBottom ? geometry.overlaySize.height - visualBottom : null,
          child: positionedChild,
        ),
      ],
    );
  }
}
