import 'dart:math';

import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/layout/menu_position_calculator.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/menu_layout_geometry.dart';
import 'package:chat_context_menu/src/route/sheet_scale_alignment_resolver.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_sheet_transition.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/widgets.dart';

/// 可选择文本的智能定位菜单浮层组件，复用 [MenuPositionCalculator] 统一实现纵/横向、`outside`/`pointer` 与嵌套 Overlay 坐标对齐。
///
/// Positioned overlay menu widget for `ChatSelectableText`, sharing [MenuPositionCalculator] for vertical/horizontal placement, `outside`/`pointer` modes, and nested overlay coordinate alignment.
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
  /// - [overlaySize]: 目标 Overlay 尺寸；为 `null` 时回退至 `MediaQuery` / Target overlay size, falling back to `MediaQuery`.
  /// - [handleSize]: 手柄宽度（用于 `outside` 模式下避让手柄） / Selection handle size used to add clearance in `outside` mode.
  /// - [menuSize]: 测量得到的菜单内容尺寸 / Measured menu content size.
  /// - [menuChild]: 菜单内容组件 / Inner menu content widget.
  /// - [animation]: 菜单进入/退出动画 / Menu entrance/exit animation.
  /// - [animationConfig]: 过渡动画配置 / Transition animation configuration.
  /// - [style]: 菜单外壳与定位样式配置 / Menu shell and layout style configuration.
  /// - [resolvedBackgroundColor]: 解析后的菜单外壳背景色 / Resolved menu shell surface color.
  /// - [resolvedBorderRadius]: 解析后的菜单外壳圆角 / Resolved menu shell border radius.
  /// - [resolvedShadows]: 解析后的菜单投影列表 / Resolved menu shell shadows.
  const SelectablePositionedMenu({
    super.key,
    required this.engine,
    required this.selection,
    required this.textOverlayOffset,
    this.pointerOverlayPosition,
    this.overlaySize,
    required this.handleSize,
    required this.menuSize,
    required this.menuChild,
    required this.animation,
    required this.animationConfig,
    required this.style,
    required this.resolvedBackgroundColor,
    required this.resolvedBorderRadius,
    required this.resolvedShadows,
  });

  /// 文本排版引擎。
  ///
  /// Text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 当前文本选区。
  ///
  /// Current text selection.
  final TextSelection selection;

  /// 文本在目标 Overlay 坐标系中的左上角偏移。
  ///
  /// Text top-left offset in overlay coordinates.
  final Offset textOverlayOffset;

  /// 触发点在目标 Overlay 坐标系中的坐标。
  ///
  /// Activation pointer position in overlay coordinates.
  final Offset? pointerOverlayPosition;

  /// 目标 Overlay 尺寸。
  ///
  /// Target overlay size.
  final Size? overlaySize;

  /// 选区手柄尺寸。
  ///
  /// Selection handle size.
  final double handleSize;

  /// 测量后的菜单尺寸。
  ///
  /// Measured menu size.
  final Size menuSize;

  /// 菜单内部展示组件。
  ///
  /// Menu inner content widget.
  final Widget menuChild;

  /// 菜单动画控制器。
  ///
  /// Driving animation.
  final Animation<double> animation;

  /// 过渡动画配置。
  ///
  /// Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 菜单外观与定位样式配置。
  ///
  /// Menu visual and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 解析后的菜单背景色。
  ///
  /// Resolved menu background color.
  final Color resolvedBackgroundColor;

  /// 解析后的菜单圆角。
  ///
  /// Resolved menu border radius.
  final BorderRadius resolvedBorderRadius;

  /// 解析后的菜单投影列表。
  ///
  /// Resolved menu shadows.
  final List<BoxShadow> resolvedShadows;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final Size effectiveOverlaySize = overlaySize ?? media?.size ?? Size.zero;
    if (effectiveOverlaySize.isEmpty) return const SizedBox.shrink();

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

    final bool isPointerMode =
        style.positionMode == ChatContextMenuPositionMode.pointer && pointerOverlayPosition != null;
    final double effectiveSpacing = isPointerMode ? style.spacing : handleSize + style.spacing;

    final Rect? pointerRect;
    if (pointerOverlayPosition == null) {
      pointerRect = null;
    } else if (isPointerMode || style.axis == Axis.horizontal) {
      pointerRect = Rect.fromCenter(center: pointerOverlayPosition!, width: 1, height: 1);
    } else {
      final double pointerLocalY = pointerOverlayPosition!.dy - textOverlayOffset.dy;
      final double lineTop = (pointerLocalY / lineHeight).floorToDouble() * lineHeight;
      final double anchorTop = textOverlayOffset.dy + lineTop;
      pointerRect = Rect.fromLTRB(
        pointerOverlayPosition!.dx,
        anchorTop,
        pointerOverlayPosition!.dx,
        anchorTop + lineHeight,
      );
    }

    final MenuLayoutGeometry geometry = style.axis == Axis.horizontal
        ? MenuPositionCalculator.computeHorizontal(
            menuSize: menuSize,
            overlaySize: effectiveOverlaySize,
            anchorRect: selectionRectOverlay,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            mediaPadding: mediaPadding,
            viewInsetsBottom: viewInsetsBottom,
            topPadding: 0,
            horizontalMargin: style.horizontalMargin,
            spacing: effectiveSpacing,
            arrowHeight: style.arrowHeight,
            arrowWidth: style.arrowWidth,
            borderRadius: resolvedBorderRadius,
            centerVertically: true,
          )
        : MenuPositionCalculator.computeVertical(
            menuSize: menuSize,
            overlaySize: effectiveOverlaySize,
            anchorRect: selectionRectOverlay,
            pointerRect: pointerRect,
            positionMode: style.positionMode,
            mediaPadding: mediaPadding,
            viewInsetsBottom: viewInsetsBottom,
            topPadding: 0,
            horizontalMargin: style.horizontalMargin,
            spacing: effectiveSpacing,
            arrowHeight: style.arrowHeight,
            arrowWidth: style.arrowWidth,
            borderRadius: resolvedBorderRadius,
            layoutConstraints: style.layoutConstraints,
            preferTop: true,
          );

    final ArrowVerticalDirection? verticalArrow = geometry.verticalArrow;
    final ArrowHorizontalDirection? horizontalArrow = geometry.horizontalArrow;

    final Widget shell = ChatContextMenuShell(
      backgroundColor: resolvedBackgroundColor,
      borderRadius: resolvedBorderRadius,
      border: style.border,
      padding: style.padding,
      shadows: resolvedShadows,
      backdropBlurSigma: style.backdropBlurSigma,
      arrowOffset: geometry.arrowOffset,
      verticalArrowDirection: verticalArrow,
      horizontalArrowDirection: horizontalArrow,
      arrowHeight: style.arrowHeight,
      arrowWidth: style.arrowWidth,
      constraints: style.menuConstraints,
      child: menuChild,
    );

    final Size visualMenuSize = style.axis == Axis.horizontal
        ? Size(geometry.constrainedSize.width + style.arrowHeight, geometry.constrainedSize.height)
        : Size(geometry.constrainedSize.width, geometry.constrainedSize.height + style.arrowHeight);

    final Widget animatedMenu;
    if (animationConfig.transitionsBuilder != null) {
      animatedMenu =
          animationConfig.transitionsBuilder!(
            context,
            animation,
            kAlwaysDismissedAnimation,
            geometry.anchorCenter,
            geometry.scaleAlignment,
            shell,
          ) ??
          shell;
    } else if (animationConfig.animationStyle == ChatContextMenuAnimationStyle.none) {
      animatedMenu = shell;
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
        child: shell,
      );
    } else {
      final Animation<double> curved = animation.drive(CurveTween(curve: Curves.fastOutSlowIn));
      animatedMenu = FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: curved, alignment: geometry.scaleAlignment, child: shell),
      );
    }

    return Positioned(
      left: geometry.menuOffset.dx,
      top: geometry.menuOffset.dy,
      child: animatedMenu,
    );
  }
}
