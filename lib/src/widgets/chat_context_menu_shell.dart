import 'dart:ui' as ui;

import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/shapes/chat_context_menu_horizontal_shape.dart';
import 'package:chat_context_menu/src/shapes/chat_context_menu_vertical_shape.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// 菜单统一外壳容器组件：支持纵/横向带圆角避让角标的 [ShapeBorder]、投影、描边与 `BackdropFilter` 毛玻璃模糊。
///
/// Unified menu shell container supporting vertical/horizontal arrow [ShapeBorder], shadows, outline borders, and optional `BackdropFilter` frosted-glass blur.
class ChatContextMenuShell extends StatelessWidget {
  /// 创建一个菜单外壳容器组件。
  ///
  /// Creates a [ChatContextMenuShell].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [child]: 菜单内部内容组件 / Inner menu content widget.
  /// - [backgroundColor]: 菜单与角标背景色 / Background color of the shell and arrow.
  /// - [borderRadius]: 菜单主体圆角 / Corner radius of the shell body.
  /// - [border]: 可选的外轮廓描边 / Optional outline border side.
  /// - [padding]: 菜单内容内边距 / Inner padding around [child].
  /// - [shadows]: 可选阴影列表 / Optional list of shadows.
  /// - [backdropBlurSigma]: 毛玻璃高斯模糊半径（`> 0` 时启用） / Backdrop blur sigma (`> 0` enables frosted glass).
  /// - [arrowOffset]: 角标中心偏移量；为 `null` 时使用普通圆角矩形外壳 / Arrow center offset; uses a plain rounded rectangle when `null`.
  /// - [verticalArrowDirection]: 纵向布局时的角标方向 / Arrow direction for vertical menus.
  /// - [horizontalArrowDirection]: 横向布局时的角标方向 / Arrow direction for horizontal menus.
  /// - [arrowHeight]: 角标高度 / Arrow height.
  /// - [arrowWidth]: 角标底边宽度 / Arrow base width.
  /// - [constraints]: 可选容器尺寸约束 / Optional size constraints for the shell.
  const ChatContextMenuShell({
    super.key,
    required this.child,
    this.backgroundColor,
    required this.borderRadius,
    this.border,
    required this.padding,
    this.shadows,
    this.backdropBlurSigma = 0.0,
    this.arrowOffset,
    this.verticalArrowDirection,
    this.horizontalArrowDirection,
    required this.arrowHeight,
    required this.arrowWidth,
    this.constraints,
  });

  /// 菜单内容子组件。
  ///
  /// Inner menu content widget.
  final Widget child;

  /// 外壳及角标背景色。
  ///
  /// Surface color of the shell and arrow.
  final Color? backgroundColor;

  /// 外壳圆角半径。
  ///
  /// Corner radius of the shell body.
  final BorderRadius borderRadius;

  /// 可选外壳描边。
  ///
  /// Optional outline border side.
  final BorderSide? border;

  /// 内容内边距。
  ///
  /// Inner padding around [child].
  final EdgeInsets padding;

  /// 外壳阴影列表。
  ///
  /// Elevation shadows beneath the shell.
  final List<BoxShadow>? shadows;

  /// 外壳毛玻璃模糊半径（`> 0` 时启用 `BackdropFilter`）。
  ///
  /// Frosted-glass blur sigma (`> 0` enables `BackdropFilter`).
  final double backdropBlurSigma;

  /// 角标中心偏移量。
  ///
  /// Arrow center offset.
  final double? arrowOffset;

  /// 纵向角标方向。
  ///
  /// Vertical arrow direction.
  final ArrowVerticalDirection? verticalArrowDirection;

  /// 横向角标方向。
  ///
  /// Horizontal arrow direction.
  final ArrowHorizontalDirection? horizontalArrowDirection;

  /// 角标高度。
  ///
  /// Height of the arrow tip.
  final double arrowHeight;

  /// 角标宽度。
  ///
  /// Width of the arrow base.
  final double arrowWidth;

  /// 可选的菜单容器约束。
  ///
  /// Optional container constraints.
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final BorderSide side = border ?? BorderSide.none;
    final ShapeBorder shape;
    if (arrowOffset != null && horizontalArrowDirection != null) {
      shape = ChatContextMenuHorizontalShape(
        arrowOffset: arrowOffset!,
        arrowDirection: horizontalArrowDirection!,
        borderRadius: borderRadius,
        arrowHeight: arrowHeight,
        arrowWidth: arrowWidth,
        side: side,
      );
    } else if (arrowOffset != null && verticalArrowDirection != null) {
      shape = ChatContextMenuVerticalShape(
        arrowOffset: arrowOffset!,
        arrowDirection: verticalArrowDirection!,
        borderRadius: borderRadius,
        arrowHeight: arrowHeight,
        arrowWidth: arrowWidth,
        side: side,
      );
    } else {
      shape = RoundedRectangleBorder(borderRadius: borderRadius, side: side);
    }

    final EdgeInsetsGeometry arrowInsets = shape.dimensions;
    final Widget innerContent = DefaultTextStyle.merge(
      style: TextStyle(
        color: theme.textColor,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        decoration: TextDecoration.none,
      ),
      child: Padding(
        padding: padding,
        child: constraints == null ? child : ConstrainedBox(constraints: constraints!, child: child),
      ),
    );

    if (backdropBlurSigma <= 0) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: backgroundColor, shadows: shadows, shape: shape),
        child: Padding(padding: arrowInsets, child: innerContent),
      );
    }

    return DecoratedBox(
      decoration: ShapeDecoration(shadows: shadows, shape: shape),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: shape,
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        ),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: backdropBlurSigma, sigmaY: backdropBlurSigma),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: backgroundColor, shape: shape),
            child: Padding(padding: arrowInsets, child: innerContent),
          ),
        ),
      ),
    );
  }
}
