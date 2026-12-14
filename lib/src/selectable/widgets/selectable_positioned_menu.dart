import 'dart:math';

import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/layout/menu_position_calculator.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/menu_layout_geometry.dart';
import 'package:chat_context_menu/src/route/sheet_scale_alignment_resolver.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_sheet_transition.dart';
import 'package:flutter/widgets.dart';

/// 可选择文本的智能定位与近边钉固菜单浮层组件，复用 [MenuPositionCalculator] 统一实现视口裁剪、纵/横向、`outside`/`pointer`、双层分离悬浮回应栏与子菜单形变零漂移对齐。
///
/// Positioned overlay menu widget for `ChatSelectableText`, sharing [MenuPositionCalculator] for viewport-clipped vertical/horizontal placement, `outside`/`pointer` modes, split floating reaction bar, and near-edge-pinned zero-drift submenu morphing.
class SelectablePositionedMenu extends StatelessWidget {
  /// 创建一个可选择文本定位菜单组件。
  ///
  /// Creates a [SelectablePositionedMenu].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [engine]: 文本排版引擎 / The active [SelectableTextLayoutEngine].
  /// - [selection]: 当前文本选区 / Active [TextSelection].
  /// - [textOverlayOffset]: 文本左上角在目标 Overlay 坐标系中的偏移 / Text origin in the target overlay coordinate space.
  /// - [pointerOverlayPosition]: 可选的触发按压点（Overlay 坐标系） / Optional activation pointer coordinate in overlay space.
  /// - [viewportOverlayRect]: 可选的外层滚动视口矩形（Overlay 坐标系），用于裁剪超长选区并检测滚出视口 / Optional enclosing scrollable viewport rect in overlay coordinates for selection clipping.
  /// - [overlaySize]: 目标 Overlay 尺寸；为 `null` 时回退至 `MediaQuery` / Target overlay size, falling back to `MediaQuery`.
  /// - [handleSize]: 手柄宽度（用于 `outside` 模式下避让手柄） / Selection handle size used to add clearance in `outside` mode.
  /// - [menuSize]: 测量得到的菜单组合容器尺寸 / Measured composite menu size.
  /// - [actions]: 可选的结构化操作项列表 / Optional structured action items.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [submenuMode]: 可选二级子菜单呈现模式；为 `null` 时继承主题 / Optional submenu presentation mode; inherits theme when null.
  /// - [gridCrossAxisCount]: 宫格布局每行列数；为 `null` 时继承主题 / Number of columns in grid layout; inherits theme when null.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 回调 / Optional `+` callback on the reaction bar.
  /// - [customContent]: 可选的自定义菜单主体组件 / Optional custom menu body widget.
  /// - [onDismiss]: 关闭菜单回调 / Callback invoked to dismiss the menu.
  /// - [animation]: 菜单进入/退出动画 / Menu entrance/exit animation.
  /// - [animationConfig]: 过渡动画配置 / Transition animation configuration.
  /// - [style]: 菜单外壳与定位样式配置 / Menu shell and layout style configuration.
  /// - [resolvedBackgroundColor]: 解析后的菜单外壳背景色 / Resolved menu shell surface color.
  /// - [resolvedBorderRadius]: 解析后的菜单外壳圆角 / Resolved menu shell border radius.
  /// - [resolvedShadows]: 解析后的菜单投影列表 / Resolved menu shell shadows.
  /// - [backdropKey]: 可选共享背景采样键 / Optional shared [BackdropKey] for shell and reaction bar.
  const SelectablePositionedMenu({
    super.key,
    required this.engine,
    required this.selection,
    required this.textOverlayOffset,
    this.pointerOverlayPosition,
    this.viewportOverlayRect,
    this.overlaySize,
    required this.handleSize,
    required this.menuSize,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.horizontalBar,
    this.submenuMode,
    this.gridCrossAxisCount,
    this.onMoreReactionsTap,
    this.customContent,
    this.onDismiss,
    required this.animation,
    required this.animationConfig,
    required this.style,
    required this.resolvedBackgroundColor,
    required this.resolvedBorderRadius,
    required this.resolvedShadows,
    this.backdropKey,
  });

  /// 文本排版引擎 / Text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 当前文本选区 / Current text selection.
  final TextSelection selection;

  /// 文本在目标 Overlay 坐标系中的左上角偏移 / Text top-left offset in overlay coordinates.
  final Offset textOverlayOffset;

  /// 触发点在目标 Overlay 坐标系中的坐标 / Activation pointer position in overlay coordinates.
  final Offset? pointerOverlayPosition;

  /// 可选外层滚动视口矩形（Overlay 坐标系） / Optional enclosing scrollable viewport rect in overlay coordinates.
  final Rect? viewportOverlayRect;

  /// 目标 Overlay 尺寸 / Target overlay size.
  final Size? overlaySize;

  /// 选区手柄尺寸 / Selection handle size.
  final double handleSize;

  /// 测量后的菜单组合尺寸 / Measured composite menu size.
  final Size menuSize;

  /// 可选的结构化操作项列表 / Optional structured action items.
  final List<ChatContextMenuAction>? actions;

  /// 可选的 Emoji 快速回应项列表 / Optional quick reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 宫格每行列数 / Number of grid columns per row.
  final int? gridCrossAxisCount;

  /// 回应栏 `+` 更多按钮回调 / Optional `+` button callback on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 可选的自定义菜单主体组件 / Optional custom menu body widget.
  final Widget? customContent;

  /// 关闭菜单回调 / Callback to dismiss the menu.
  final VoidCallback? onDismiss;

  /// 菜单动画控制器 / Driving animation.
  final Animation<double> animation;

  /// 过渡动画配置 / Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 菜单外观与定位样式配置 / Menu visual and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 解析后的菜单背景色 / Resolved menu background color.
  final Color resolvedBackgroundColor;

  /// 解析后的菜单圆角 / Resolved menu border radius.
  final BorderRadius resolvedBorderRadius;

  /// 解析后的菜单投影列表 / Resolved menu shadows.
  final List<BoxShadow> resolvedShadows;

  /// 可选共享背景采样键 / Optional shared [BackdropKey] for [BackdropGroup].
  final BackdropKey? backdropKey;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final Size effectiveOverlaySize = overlaySize ?? media?.size ?? Size.zero;
    if (effectiveOverlaySize.isEmpty) return const SizedBox.shrink();

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuShellThemeData shell = theme.shellTheme;
    final ChatContextMenuMotionThemeData motion = theme.motionTheme;
    final EdgeInsets mediaPadding = media?.padding ?? EdgeInsets.zero;
    final double viewInsetsBottom = media?.viewInsets.bottom ?? 0.0;

    final List<TextBox> boxes = engine.getBoxesForSelection(selection);
    final double lineHeight = engine.preferredLineHeight;
    final Rect selectionRectOverlay;
    if (boxes.isNotEmpty) {
      final double left = boxes.map((TextBox b) => b.left).reduce(min);
      final double right = boxes.map((TextBox b) => b.right).reduce(max);
      final double top = boxes.map((TextBox b) => b.top).reduce(min);
      final double bottom = boxes.map((TextBox b) => b.bottom).reduce(max);
      selectionRectOverlay = Rect.fromLTRB(
        textOverlayOffset.dx + left,
        textOverlayOffset.dy + top,
        textOverlayOffset.dx + right,
        textOverlayOffset.dy + bottom,
      );
    } else {
      final Offset baseCaret = engine.getOffsetForCaret(TextPosition(offset: selection.baseOffset));
      final Offset extentCaret = engine.getOffsetForCaret(
        TextPosition(offset: selection.extentOffset),
      );
      selectionRectOverlay = Rect.fromLTRB(
        textOverlayOffset.dx + min(baseCaret.dx, extentCaret.dx),
        textOverlayOffset.dy + min(baseCaret.dy, extentCaret.dy),
        textOverlayOffset.dx + max(baseCaret.dx, extentCaret.dx),
        textOverlayOffset.dy + max(baseCaret.dy, extentCaret.dy) + lineHeight,
      );
    }

    Rect clipBounds = Offset.zero & effectiveOverlaySize;
    if (viewportOverlayRect != null && viewportOverlayRect!.isFinite) {
      clipBounds = clipBounds.intersect(viewportOverlayRect!);
    }
    final Rect visibleSelectionRect = selectionRectOverlay.intersect(clipBounds);
    if (!visibleSelectionRect.isFinite ||
        visibleSelectionRect.width <= 0 ||
        visibleSelectionRect.height <= 0) {
      return const SizedBox.shrink();
    }

    final bool pointerVisible =
        pointerOverlayPosition != null &&
        pointerOverlayPosition!.dy >= visibleSelectionRect.top - 0.5 &&
        pointerOverlayPosition!.dy <= visibleSelectionRect.bottom + 0.5;
    final Offset? effectivePointerPosition = pointerVisible ? pointerOverlayPosition : null;

    final double resolvedStyleSpacing = style.spacing ?? shell.spacing;
    final double resolvedArrowHeight = style.arrowHeight ?? shell.arrowHeight;
    final double resolvedArrowWidth = style.arrowWidth ?? shell.arrowWidth;
    final double resolvedHorizontalMargin = style.horizontalMargin ?? shell.horizontalMargin;
    final BoxConstraints? resolvedLayoutConstraints =
        style.layoutConstraints ?? shell.layoutConstraints;

    final bool isPointerMode =
        style.positionMode == ChatContextMenuPositionMode.pointer &&
        effectivePointerPosition != null;
    final double effectiveSpacing = isPointerMode
        ? resolvedStyleSpacing
        : handleSize + resolvedStyleSpacing;

    final Rect? pointerRect;
    if (effectivePointerPosition == null) {
      pointerRect = null;
    } else if (isPointerMode || style.axis == Axis.horizontal) {
      pointerRect = Rect.fromCenter(center: effectivePointerPosition, width: 1, height: 1);
    } else {
      final double pointerLocalY = effectivePointerPosition.dy - textOverlayOffset.dy;
      final double lineTop = (pointerLocalY / lineHeight).floorToDouble() * lineHeight;
      final double anchorTop = textOverlayOffset.dy + lineTop;
      pointerRect = Rect.fromLTRB(
        effectivePointerPosition.dx,
        anchorTop,
        effectivePointerPosition.dx,
        anchorTop + lineHeight,
      );
    }

    final bool hasBody = customContent != null || (actions != null && actions!.isNotEmpty);
    final double effectiveArrowHeight = hasBody ? resolvedArrowHeight : 0.0;

    final MenuLayoutGeometry geometry = style.axis == Axis.horizontal
        ? MenuPositionCalculator.computeHorizontal(
            menuSize: menuSize,
            overlaySize: effectiveOverlaySize,
            anchorRect: visibleSelectionRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            mediaPadding: mediaPadding,
            viewInsetsBottom: viewInsetsBottom,
            topPadding: 0,
            horizontalMargin: resolvedHorizontalMargin,
            spacing: effectiveSpacing,
            arrowHeight: effectiveArrowHeight,
            arrowWidth: resolvedArrowWidth,
            borderRadius: resolvedBorderRadius,
            centerVertically: true,
          )
        : MenuPositionCalculator.computeVertical(
            menuSize: menuSize,
            overlaySize: effectiveOverlaySize,
            anchorRect: visibleSelectionRect,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            mediaPadding: mediaPadding,
            viewInsetsBottom: viewInsetsBottom,
            topPadding: 0,
            horizontalMargin: resolvedHorizontalMargin,
            spacing: effectiveSpacing,
            arrowHeight: effectiveArrowHeight,
            arrowWidth: resolvedArrowWidth,
            borderRadius: resolvedBorderRadius,
            layoutConstraints: resolvedLayoutConstraints,
            preferTop: true,
          );

    final bool isOverlaying = geometry.isOverlayingAnchor;
    final double layoutArrowHeight = isOverlaying ? 0.0 : effectiveArrowHeight;
    final ArrowVerticalDirection? verticalArrow = geometry.verticalArrow;
    final ArrowHorizontalDirection? horizontalArrow = geometry.horizontalArrow;

    final bool pinHorizontalToRight;
    final bool pinVerticalToBottom;
    final bool arrowFromEnd;
    final double effectiveArrowOffset;
    final double visualRight;
    final double visualBottom;

    if (style.axis == Axis.horizontal) {
      pinHorizontalToRight = horizontalArrow == ArrowHorizontalDirection.right;
      pinVerticalToBottom = geometry.arrowOffset > geometry.constrainedSize.height / 2;
      arrowFromEnd = pinVerticalToBottom;
      effectiveArrowOffset = pinVerticalToBottom
          ? (geometry.constrainedSize.height - geometry.arrowOffset)
          : geometry.arrowOffset;
      visualRight = geometry.menuOffset.dx + geometry.constrainedSize.width + layoutArrowHeight;
      visualBottom = geometry.menuOffset.dy + geometry.constrainedSize.height;
    } else {
      pinVerticalToBottom = verticalArrow == ArrowVerticalDirection.down;
      pinHorizontalToRight = geometry.arrowOffset > geometry.constrainedSize.width / 2;
      arrowFromEnd = pinHorizontalToRight;
      effectiveArrowOffset = pinHorizontalToRight
          ? (geometry.constrainedSize.width - geometry.arrowOffset)
          : geometry.arrowOffset;
      visualRight = geometry.menuOffset.dx + geometry.constrainedSize.width;
      visualBottom = geometry.menuOffset.dy + geometry.constrainedSize.height + layoutArrowHeight;
    }

    final Alignment sizeAlignment = Alignment(
      pinHorizontalToRight ? 1.0 : -1.0,
      pinVerticalToBottom ? 1.0 : -1.0,
    );

    final Widget rawCompositeSheet = ChatContextMenuCompositeSheet(
      actions: actions,
      reactions: reactions,
      panelLayout: panelLayout,
      submenuMode: submenuMode,
      gridCrossAxisCount: gridCrossAxisCount,
      onMoreReactionsTap: onMoreReactionsTap,
      customContent: customContent,
      onDismiss: onDismiss,
      style: style,
      resolvedBackgroundColor: resolvedBackgroundColor,
      resolvedBorderRadius: resolvedBorderRadius,
      resolvedShadows: resolvedShadows,
      arrowOffset: isOverlaying ? null : effectiveArrowOffset,
      arrowFromEnd: arrowFromEnd,
      panelSizeAlignment: sizeAlignment,
      submenuTransitionBuilder: animationConfig.submenuTransitionBuilder,
      verticalArrowDirection: verticalArrow,
      horizontalArrowDirection: horizontalArrow,
      backdropKey: backdropKey,
      parentAnimation: animation,
      parentReverseDuration: animationConfig.resolveReverseDurationWithTheme(motion),
    );

    final Widget compositeSheet = geometry.maxHeight == null
        ? rawCompositeSheet
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: geometry.maxHeight!),
            child: rawCompositeSheet,
          );

    final Size visualMenuSize = style.axis == Axis.horizontal
        ? Size(geometry.constrainedSize.width + layoutArrowHeight, geometry.constrainedSize.height)
        : Size(geometry.constrainedSize.width, geometry.constrainedSize.height + layoutArrowHeight);

    final Widget animatedMenu;
    if (animationConfig.transitionsBuilder != null) {
      animatedMenu =
          animationConfig.transitionsBuilder!(
            context,
            animation,
            kAlwaysDismissedAnimation,
            geometry.anchorCenter,
            geometry.scaleAlignment,
            compositeSheet,
          ) ??
          compositeSheet;
    } else if (animationConfig.animationStyle == ChatContextMenuAnimationStyle.none) {
      animatedMenu = compositeSheet;
    } else if (animationConfig.animationStyle == ChatContextMenuAnimationStyle.cupertinoSheet) {
      animatedMenu = ChatContextMenuSheetTransition(
        animation: animation,
        alignment: SheetScaleAlignmentResolver.resolve(
          axis: style.axis,
          vertical: verticalArrow,
          horizontal: horizontalArrow,
          arrowOffset: geometry.arrowOffset,
          menuSize: visualMenuSize,
        ),
        motionTheme: motion,
        child: compositeSheet,
      );
    } else {
      final Animation<double> curved = animation.drive(CurveTween(curve: motion.scaleFadeCurve));
      animatedMenu = FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: curved,
          alignment: geometry.scaleAlignment,
          child: compositeSheet,
        ),
      );
    }

    return Positioned(
      left: pinHorizontalToRight ? null : geometry.menuOffset.dx,
      right: pinHorizontalToRight ? effectiveOverlaySize.width - visualRight : null,
      top: pinVerticalToBottom ? null : geometry.menuOffset.dy,
      bottom: pinVerticalToBottom ? effectiveOverlaySize.height - visualBottom : null,
      child: animatedMenu,
    );
  }
}
