import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 菜单外壳外观、角标尺寸与布局定位单点覆盖配置（可空字段默认继承 `ChatContextMenuTheme.shellTheme`）。
///
/// Visual shell, arrow dimensions, and positioning layout configuration (nullable fields inherit defaults from `ChatContextMenuTheme.shellTheme`).
class ChatContextMenuStyle {
  /// 创建菜单样式配置对象。
  ///
  /// Creates a context menu style configuration.
  ///
  /// **参数 / Parameters:**
  /// - [backgroundColor]: 菜单外壳及角标背景色；为空时继承主题表面色 / Surface color; inherits theme when null.
  /// - [borderRadius]: 菜单外壳圆角；为空时继承主题圆角 / Corner radius; inherits theme when null.
  /// - [border]: 可选外壳描边；为空时继承 `shellTheme.border` / Optional outline border; inherits `shellTheme.border` when null.
  /// - [padding]: 可选内容内边距；为空时继承 `shellTheme.padding` / Optional inner padding; inherits `shellTheme.padding` when null.
  /// - [shadows]: 菜单投影列表；为空时继承主题投影 / Elevation shadows; inherits theme when null.
  /// - [backdropBlurSigma]: 可选毛玻璃模糊半径；为空时继承 `shellTheme.backdropBlurSigma` / Optional blur sigma; inherits `shellTheme.backdropBlurSigma` when null.
  /// - [arrowWidth]: 可选角标底边宽度；为空时继承 `shellTheme.arrowWidth` / Optional arrow base width; inherits `shellTheme.arrowWidth` when null.
  /// - [arrowHeight]: 可选角标高度（设为 `0` 隐藏角标）；为空时继承 `shellTheme.arrowHeight` / Optional arrow height (`0` hides arrow); inherits `shellTheme.arrowHeight` when null.
  /// - [spacing]: 可选菜单与锚点间距；为空时继承 `shellTheme.spacing` / Optional anchor gap; inherits `shellTheme.spacing` when null.
  /// - [horizontalMargin]: 可选左右视口留白；为空时继承 `shellTheme.horizontalMargin` / Optional horizontal margin; inherits `shellTheme.horizontalMargin` when null.
  /// - [topPadding]: 可选顶部额外留白；为空时继承 `shellTheme.topPadding` / Optional top clearance; inherits `shellTheme.topPadding` when null.
  /// - [menuConstraints]: 可选菜单容器尺寸约束；为空时继承 `shellTheme.menuConstraints` / Optional menu constraints; inherits `shellTheme.menuConstraints` when null.
  /// - [layoutConstraints]: 可选可用布局区域约束；为空时继承 `shellTheme.layoutConstraints` / Optional layout area constraints; inherits `shellTheme.layoutConstraints` when null.
  /// - [axis]: 菜单弹出主轴方向（[Axis.vertical] 或 [Axis.horizontal]） / Primary placement axis.
  /// - [positionMode]: 菜单定位模式（[ChatContextMenuPositionMode.outside] 或 [ChatContextMenuPositionMode.pointer]） / Positioning mode relative to anchor or pointer.
  const ChatContextMenuStyle({
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.padding,
    this.shadows,
    this.backdropBlurSigma,
    this.arrowWidth,
    this.arrowHeight,
    this.spacing,
    this.horizontalMargin,
    this.topPadding,
    this.menuConstraints,
    this.layoutConstraints,
    this.axis = Axis.vertical,
    this.positionMode = ChatContextMenuPositionMode.outside,
  });

  /// 菜单外壳与角标背景色 / Background color of the menu shell and arrow.
  final Color? backgroundColor;

  /// 菜单外壳圆角半径 / Border radius of the menu shell.
  final BorderRadius? borderRadius;

  /// 可选外壳边框样式 / Optional outline border side for the menu shell.
  final BorderSide? border;

  /// 可选菜单内容区域内边距 / Optional inner padding around the menu content.
  final EdgeInsets? padding;

  /// 菜单阴影列表 / Shadow list rendered beneath the menu shell.
  final List<BoxShadow>? shadows;

  /// 可选毛玻璃模糊半径（`> 0` 时启用） / Optional backdrop blur sigma (`> 0` enables frosted glass).
  final double? backdropBlurSigma;

  /// 可选角标底边宽度 / Optional width of the arrow base.
  final double? arrowWidth;

  /// 可选角标高度 / Optional height of the arrow tip.
  final double? arrowHeight;

  /// 可选菜单与锚点（或选区）之间的间距 / Optional gap between the menu and anchor.
  final double? spacing;

  /// 可选菜单距离左右视口边缘的最小留白 / Optional minimum horizontal viewport margin.
  final double? horizontalMargin;

  /// 可选顶部额外保留高度 / Optional additional top padding clearance.
  final double? topPadding;

  /// 菜单容器的尺寸约束 / Optional size constraints for the menu container.
  final BoxConstraints? menuConstraints;

  /// 可用屏幕布局区域的约束 / Optional constraints restricting the available layout area.
  final BoxConstraints? layoutConstraints;

  /// 菜单相对锚点的排布轴向 / Placement axis of the menu relative to the anchor.
  final Axis axis;

  /// 菜单定位模式 / Positioning mode of the menu.
  final ChatContextMenuPositionMode positionMode;

  /// 复制并覆盖部分字段生成新的菜单样式配置。
  ///
  /// Returns a copy of this style with selected fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [backgroundColor]: 新的背景色 / New background color.
  /// - [borderRadius]: 新的圆角 / New border radius.
  /// - [border]: 新的边框 / New border side.
  /// - [padding]: 新的内边距 / New padding.
  /// - [shadows]: 新的阴影列表 / New shadows.
  /// - [backdropBlurSigma]: 新的毛玻璃模糊半径 / New backdrop blur sigma.
  /// - [arrowWidth]: 新的角标宽度 / New arrow width.
  /// - [arrowHeight]: 新的角标高度 / New arrow height.
  /// - [spacing]: 新的锚点间距 / New spacing.
  /// - [horizontalMargin]: 新的水平留白 / New horizontal margin.
  /// - [topPadding]: 新的顶部额外留白 / New top padding.
  /// - [menuConstraints]: 新的菜单容器约束 / New menu constraints.
  /// - [layoutConstraints]: 新的布局区域约束 / New layout constraints.
  /// - [axis]: 新的排布轴向 / New axis.
  /// - [positionMode]: 新的定位模式 / New position mode.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuStyle] 实例 / A new [ChatContextMenuStyle] instance.
  ChatContextMenuStyle copyWith({
    Color? backgroundColor,
    BorderRadius? borderRadius,
    BorderSide? border,
    EdgeInsets? padding,
    List<BoxShadow>? shadows,
    double? backdropBlurSigma,
    double? arrowWidth,
    double? arrowHeight,
    double? spacing,
    double? horizontalMargin,
    double? topPadding,
    BoxConstraints? menuConstraints,
    BoxConstraints? layoutConstraints,
    Axis? axis,
    ChatContextMenuPositionMode? positionMode,
  }) {
    return ChatContextMenuStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      padding: padding ?? this.padding,
      shadows: shadows ?? this.shadows,
      backdropBlurSigma: backdropBlurSigma ?? this.backdropBlurSigma,
      arrowWidth: arrowWidth ?? this.arrowWidth,
      arrowHeight: arrowHeight ?? this.arrowHeight,
      spacing: spacing ?? this.spacing,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      topPadding: topPadding ?? this.topPadding,
      menuConstraints: menuConstraints ?? this.menuConstraints,
      layoutConstraints: layoutConstraints ?? this.layoutConstraints,
      axis: axis ?? this.axis,
      positionMode: positionMode ?? this.positionMode,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderRadius == borderRadius &&
        other.border == border &&
        other.padding == padding &&
        listEquals(other.shadows, shadows) &&
        other.backdropBlurSigma == backdropBlurSigma &&
        other.arrowWidth == arrowWidth &&
        other.arrowHeight == arrowHeight &&
        other.spacing == spacing &&
        other.horizontalMargin == horizontalMargin &&
        other.topPadding == topPadding &&
        other.menuConstraints == menuConstraints &&
        other.layoutConstraints == layoutConstraints &&
        other.axis == axis &&
        other.positionMode == positionMode;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderRadius,
    border,
    padding,
    shadows == null ? null : Object.hashAll(shadows!),
    backdropBlurSigma,
    arrowWidth,
    arrowHeight,
    spacing,
    horizontalMargin,
    topPadding,
    menuConstraints,
    layoutConstraints,
    axis,
    positionMode,
  );
}
