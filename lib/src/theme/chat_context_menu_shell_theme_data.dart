import 'package:flutter/widgets.dart';

/// 菜单外壳默认几何、描边、毛玻璃模糊与视口布局留白子主题。
///
/// Sub-theme defining default shell geometry, outline border, backdrop blur, and viewport spacing tokens.
class ChatContextMenuShellThemeData {
  /// 创建菜单外壳子主题数据。
  ///
  /// Creates a [ChatContextMenuShellThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [padding]: 菜单内容默认内边距 / Default inner padding around menu content.
  /// - [border]: 全局默认外壳与回应栏描边 / Optional default border side for shell and reaction bar.
  /// - [backdropBlurSigma]: 全局默认毛玻璃模糊半径 / Default frosted-glass blur sigma.
  /// - [arrowWidth]: 角标底边默认宽度 / Default arrow base width.
  /// - [arrowHeight]: 角标默认高度 / Default arrow tip height.
  /// - [spacing]: 菜单与锚点默认间距 / Default spacing between menu and anchor.
  /// - [horizontalMargin]: 菜单距左右视口边缘最小留白 / Default minimum horizontal viewport margin.
  /// - [topPadding]: 顶部安全区之外额外保留高度 / Default extra top clearance.
  /// - [menuConstraints]: 全局默认菜单容器约束 / Optional default constraints for the menu container.
  /// - [layoutConstraints]: 全局默认可用布局区域约束 / Optional default constraints for the available layout area.
  const ChatContextMenuShellThemeData({
    this.padding = const EdgeInsets.all(8),
    this.border,
    this.backdropBlurSigma = 0.0,
    this.arrowWidth = 12.0,
    this.arrowHeight = 8.0,
    this.spacing = 6.0,
    this.horizontalMargin = 10.0,
    this.topPadding = 48.0,
    this.menuConstraints,
    this.layoutConstraints,
  });

  /// 菜单内容默认内边距 / Default inner padding around menu content.
  final EdgeInsets padding;

  /// 全局默认外壳与回应栏描边 / Optional default outline border side.
  final BorderSide? border;

  /// 全局默认毛玻璃高斯模糊半径 / Default frosted-glass blur sigma.
  final double backdropBlurSigma;

  /// 角标底边默认宽度 / Default arrow base width.
  final double arrowWidth;

  /// 角标默认高度 / Default arrow tip height.
  final double arrowHeight;

  /// 菜单与锚点默认间距 / Default spacing between menu and anchor.
  final double spacing;

  /// 菜单距左右视口边缘最小留白 / Default minimum horizontal viewport margin.
  final double horizontalMargin;

  /// 顶部安全区之外额外保留高度 / Default extra top clearance.
  final double topPadding;

  /// 全局默认菜单容器约束 / Optional default menu container constraints.
  final BoxConstraints? menuConstraints;

  /// 全局默认可用布局区域约束 / Optional default available layout area constraints.
  final BoxConstraints? layoutConstraints;

  /// 复制并覆盖部分字段生成新的外壳子主题。
  ///
  /// Returns a copy of this shell theme with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [padding]: 覆盖默认内边距 / Overrides [padding].
  /// - [border]: 覆盖默认描边 / Overrides [border].
  /// - [backdropBlurSigma]: 覆盖默认毛玻璃模糊半径 / Overrides [backdropBlurSigma].
  /// - [arrowWidth]: 覆盖角标底边宽度 / Overrides [arrowWidth].
  /// - [arrowHeight]: 覆盖角标高度 / Overrides [arrowHeight].
  /// - [spacing]: 覆盖默认锚点间距 / Overrides [spacing].
  /// - [horizontalMargin]: 覆盖左右最小留白 / Overrides [horizontalMargin].
  /// - [topPadding]: 覆盖额外顶部留白 / Overrides [topPadding].
  /// - [menuConstraints]: 覆盖菜单容器约束 / Overrides [menuConstraints].
  /// - [layoutConstraints]: 覆盖布局区域约束 / Overrides [layoutConstraints].
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuShellThemeData] 实例 / A new [ChatContextMenuShellThemeData] instance.
  ChatContextMenuShellThemeData copyWith({
    EdgeInsets? padding,
    BorderSide? border,
    double? backdropBlurSigma,
    double? arrowWidth,
    double? arrowHeight,
    double? spacing,
    double? horizontalMargin,
    double? topPadding,
    BoxConstraints? menuConstraints,
    BoxConstraints? layoutConstraints,
  }) {
    return ChatContextMenuShellThemeData(
      padding: padding ?? this.padding,
      border: border ?? this.border,
      backdropBlurSigma: backdropBlurSigma ?? this.backdropBlurSigma,
      arrowWidth: arrowWidth ?? this.arrowWidth,
      arrowHeight: arrowHeight ?? this.arrowHeight,
      spacing: spacing ?? this.spacing,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      topPadding: topPadding ?? this.topPadding,
      menuConstraints: menuConstraints ?? this.menuConstraints,
      layoutConstraints: layoutConstraints ?? this.layoutConstraints,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuShellThemeData &&
        other.padding == padding &&
        other.border == border &&
        other.backdropBlurSigma == backdropBlurSigma &&
        other.arrowWidth == arrowWidth &&
        other.arrowHeight == arrowHeight &&
        other.spacing == spacing &&
        other.horizontalMargin == horizontalMargin &&
        other.topPadding == topPadding &&
        other.menuConstraints == menuConstraints &&
        other.layoutConstraints == layoutConstraints;
  }

  @override
  int get hashCode => Object.hash(
    padding,
    border,
    backdropBlurSigma,
    arrowWidth,
    arrowHeight,
    spacing,
    horizontalMargin,
    topPadding,
    menuConstraints,
    layoutConstraints,
  );
}
