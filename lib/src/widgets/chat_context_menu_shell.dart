import 'dart:ui' as ui;

import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/shapes/chat_context_menu_horizontal_shape.dart';
import 'package:chat_context_menu/src/shapes/chat_context_menu_vertical_shape.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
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
  /// - [backgroundColor]: 可选背景色；为空时继承主题表面色 / Optional background color; inherits theme surface color when null.
  /// - [borderRadius]: 可选菜单主体圆角；为空时继承主题圆角 / Optional corner radius; inherits theme when null.
  /// - [border]: 可选外轮廓描边；为空时继承 `shellTheme.border ?? BorderSide.none` / Optional outline border side; inherits `shellTheme.border` when null.
  /// - [padding]: 可选内容内边距；为空时继承 `shellTheme.padding` / Optional inner padding; inherits `shellTheme.padding` when null.
  /// - [shadows]: 可选阴影列表 / Optional list of shadows.
  /// - [backdropBlurSigma]: 可选毛玻璃模糊半径；为空时继承 `shellTheme.backdropBlurSigma` / Optional blur sigma; inherits `shellTheme.backdropBlurSigma` when null.
  /// - [arrowOffset]: 角标中心偏移量；为 `null` 时使用普通圆角矩形外壳 / Arrow center offset; uses a plain rounded rectangle when `null`.
  /// - [verticalArrowDirection]: 纵向布局时的角标方向 / Arrow direction for vertical menus.
  /// - [horizontalArrowDirection]: 横向布局时的角标方向 / Arrow direction for horizontal menus.
  /// - [arrowHeight]: 可选角标高度；为空时继承 `shellTheme.arrowHeight` / Optional arrow height; inherits `shellTheme.arrowHeight` when null.
  /// - [arrowWidth]: 可选角标底边宽度；为空时继承 `shellTheme.arrowWidth` / Optional arrow base width; inherits `shellTheme.arrowWidth` when null.
  /// - [arrowFromEnd]: 是否以末边（右/底）为 [arrowOffset] 基准 / Whether [arrowOffset] is measured from the trailing edge.
  /// - [constraints]: 可选容器尺寸约束；为空时继承 `shellTheme.menuConstraints` / Optional container constraints; inherits `shellTheme.menuConstraints` when null.
  const ChatContextMenuShell({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.padding,
    this.shadows,
    this.backdropBlurSigma,
    this.arrowOffset,
    this.verticalArrowDirection,
    this.horizontalArrowDirection,
    this.arrowHeight,
    this.arrowWidth,
    this.arrowFromEnd = false,
    this.constraints,
  });

  /// 菜单内容子组件 / Inner menu content widget.
  final Widget child;

  /// 外壳及角标背景色 / Surface color of the shell and arrow.
  final Color? backgroundColor;

  /// 可选外壳圆角半径 / Optional corner radius of the shell body.
  final BorderRadius? borderRadius;

  /// 可选外壳描边 / Optional outline border side.
  final BorderSide? border;

  /// 可选内容内边距 / Optional inner padding around [child].
  final EdgeInsets? padding;

  /// 外壳阴影列表 / Elevation shadows beneath the shell.
  final List<BoxShadow>? shadows;

  /// 可选毛玻璃模糊半径（`> 0` 时启用 `BackdropFilter`） / Optional frosted-glass blur sigma.
  final double? backdropBlurSigma;

  /// 角标中心偏移量 / Arrow center offset.
  final double? arrowOffset;

  /// 纵向角标方向 / Vertical arrow direction.
  final ArrowVerticalDirection? verticalArrowDirection;

  /// 横向角标方向 / Horizontal arrow direction.
  final ArrowHorizontalDirection? horizontalArrowDirection;

  /// 可选角标高度 / Optional height of the arrow tip.
  final double? arrowHeight;

  /// 可选角标宽度 / Optional width of the arrow base.
  final double? arrowWidth;

  /// 是否以末边（右/底）为角标偏移基准 / Whether [arrowOffset] is measured from the trailing edge.
  final bool arrowFromEnd;

  /// 可选的菜单容器约束 / Optional container constraints.
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuShellThemeData shell = theme.shellTheme;
    final BorderRadius resolvedRadius = borderRadius ?? theme.borderRadius;
    final EdgeInsets resolvedPadding = padding ?? shell.padding;
    final double resolvedBlur = backdropBlurSigma ?? shell.backdropBlurSigma;
    final double resolvedArrowHeight = arrowHeight ?? shell.arrowHeight;
    final double resolvedArrowWidth = arrowWidth ?? shell.arrowWidth;
    final BorderSide side = border ?? shell.border ?? BorderSide.none;
    final BoxConstraints? resolvedConstraints = constraints ?? shell.menuConstraints;
    final Color resolvedBg = backgroundColor ?? theme.surfaceColor;

    final ShapeBorder shape;
    if (arrowOffset != null && horizontalArrowDirection != null) {
      shape = ChatContextMenuHorizontalShape(
        arrowOffset: arrowOffset!,
        arrowDirection: horizontalArrowDirection!,
        borderRadius: resolvedRadius,
        arrowHeight: resolvedArrowHeight,
        arrowWidth: resolvedArrowWidth,
        side: side,
        arrowFromEnd: arrowFromEnd,
      );
    } else if (arrowOffset != null && verticalArrowDirection != null) {
      shape = ChatContextMenuVerticalShape(
        arrowOffset: arrowOffset!,
        arrowDirection: verticalArrowDirection!,
        borderRadius: resolvedRadius,
        arrowHeight: resolvedArrowHeight,
        arrowWidth: resolvedArrowWidth,
        side: side,
        arrowFromEnd: arrowFromEnd,
      );
    } else {
      shape = RoundedRectangleBorder(borderRadius: resolvedRadius, side: side);
    }

    final EdgeInsetsGeometry arrowInsets = shape.dimensions;
    final Widget innerContent = DefaultTextStyle.merge(
      style: theme.resolvedDefaultTextStyle,
      child: Padding(
        padding: resolvedPadding,
        child: resolvedConstraints == null
            ? child
            : ConstrainedBox(constraints: resolvedConstraints, child: child),
      ),
    );

    if (resolvedBlur <= 0) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: resolvedBg, shadows: shadows, shape: shape),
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
        child: BackdropFilter.grouped(
          filter: ui.ImageFilter.blur(
            sigmaX: resolvedBlur,
            sigmaY: resolvedBlur,
            tileMode: ui.TileMode.clamp,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: resolvedBg, shape: shape),
            child: Padding(padding: arrowInsets, child: innerContent),
          ),
        ),
      ),
    );
  }
}
