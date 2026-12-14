import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 菜单外壳外观、角标尺寸与布局定位配置。
///
/// Visual shell, arrow dimensions, and positioning layout configuration for the context menu.
class ChatContextMenuStyle {
  /// 创建菜单样式配置对象。
  ///
  /// Creates a context menu style configuration.
  ///
  /// **参数 / Parameters:**
  /// - [backgroundColor]: 菜单外壳及角标背景色；为空时继承主题色 / Surface color of the menu shell and arrow; inherits theme when null.
  /// - [borderRadius]: 菜单外壳圆角；为空时继承主题圆角 / Corner radius of the menu shell; inherits theme when null.
  /// - [border]: 可选的外壳描边 / Optional outline border for the menu shell.
  /// - [padding]: 菜单内容内边距 / Inner padding around the menu content.
  /// - [shadows]: 菜单投影列表；为空时继承主题投影 / Elevation shadows; inherits theme when null.
  /// - [backdropBlurSigma]: 菜单外壳毛玻璃模糊半径（`> 0` 时启用 `BackdropFilter`） / Backdrop blur sigma inside the menu shell (`> 0` enables frosted glass).
  /// - [arrowWidth]: 角标底边宽度 / Base width of the directional arrow.
  /// - [arrowHeight]: 角标高度（设为 `0` 可隐藏角标） / Height of the directional arrow (`0` hides the arrow).
  /// - [spacing]: 菜单与锚点之间的间距 / Spacing gap between the menu and its anchor.
  /// - [horizontalMargin]: 菜单距屏幕/视口左右边缘的最小留白 / Minimum horizontal margin from the viewport edges.
  /// - [topPadding]: 顶部安全区之外额外保留的顶部间距 / Extra top clearance added to system top padding.
  /// - [menuConstraints]: 可选的菜单容器尺寸约束 / Optional size constraints applied to the menu container.
  /// - [layoutConstraints]: 可选的可用布局区域约束 / Optional constraints bounding the available layout region.
  /// - [axis]: 菜单弹出主轴方向（[Axis.vertical] 上下或 [Axis.horizontal] 左右） / Primary placement axis ([Axis.vertical] or [Axis.horizontal]).
  /// - [positionMode]: 菜单定位模式（[ChatContextMenuPositionMode.outside] 或 [ChatContextMenuPositionMode.pointer]） / Positioning mode relative to anchor or pointer.
  const ChatContextMenuStyle({
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.padding = const EdgeInsets.all(8),
    this.shadows,
    this.backdropBlurSigma = 0.0,
    this.arrowWidth = 12.0,
    this.arrowHeight = 8.0,
    this.spacing = 6.0,
    this.horizontalMargin = 10.0,
    this.topPadding = 48.0,
    this.menuConstraints,
    this.layoutConstraints,
    this.axis = Axis.vertical,
    this.positionMode = ChatContextMenuPositionMode.outside,
  });

  /// 菜单外壳与角标背景色。
  ///
  /// Background color of the menu shell and arrow.
  final Color? backgroundColor;

  /// 菜单外壳圆角半径。
  ///
  /// Border radius of the menu shell.
  final BorderRadius? borderRadius;

  /// 可选的外壳边框样式。
  ///
  /// Optional outline border side for the menu shell.
  final BorderSide? border;

  /// 菜单内容区域内边距。
  ///
  /// Inner padding around the menu content.
  final EdgeInsets padding;

  /// 菜单阴影列表。
  ///
  /// Shadow list rendered beneath the menu shell.
  final List<BoxShadow>? shadows;

  /// 菜单外壳毛玻璃模糊半径（`> 0` 时启用）。
  ///
  /// Backdrop blur sigma inside the menu shell (`> 0` enables frosted glass).
  final double backdropBlurSigma;

  /// 角标底边宽度。
  ///
  /// Width of the arrow base.
  final double arrowWidth;

  /// 角标高度。
  ///
  /// Height of the arrow tip.
  final double arrowHeight;

  /// 菜单与锚点（或选区）之间的间距。
  ///
  /// Gap between the menu and the anchor or selection bounds.
  final double spacing;

  /// 菜单距离左右视口边缘的最小留白。
  ///
  /// Minimum margin between the menu and horizontal viewport edges.
  final double horizontalMargin;

  /// 顶部额外保留高度（例如避开导航栏）。
  ///
  /// Additional top padding clearance (e.g. below an app bar).
  final double topPadding;

  /// 菜单容器的尺寸约束。
  ///
  /// Optional size constraints for the menu container.
  final BoxConstraints? menuConstraints;

  /// 可用屏幕布局区域的约束。
  ///
  /// Optional constraints restricting the available layout area.
  final BoxConstraints? layoutConstraints;

  /// 菜单相对锚点的排布轴向。
  ///
  /// Placement axis of the menu relative to the anchor.
  final Axis axis;

  /// 菜单定位模式。
  ///
  /// Positioning mode of the menu.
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
