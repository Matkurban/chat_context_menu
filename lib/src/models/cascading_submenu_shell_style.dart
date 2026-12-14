import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 从父菜单解析并透传给所有独立侧边级联子面板的外壳视觉令牌，确保多级子面板与主菜单外壳视觉完全一致。
///
/// Visual shell tokens resolved from the parent menu and forwarded to independent cascading submenu overlays for consistent styling across nesting levels.
class CascadingSubmenuShellStyle {
  /// 创建一个级联子面板外壳视觉样式集合。
  ///
  /// Creates a [CascadingSubmenuShellStyle].
  ///
  /// **参数 / Parameters:**
  /// - [backgroundColor]: 解析后的外壳背景色 / Resolved shell surface background color.
  /// - [borderRadius]: 解析后的外壳圆角 / Resolved shell corner radius.
  /// - [border]: 可选外壳描边 / Optional shell outline border side.
  /// - [padding]: 可选外壳内容内边距 / Optional inner padding around submenu items.
  /// - [shadows]: 解析后的阴影列表 / Resolved elevation shadows.
  /// - [backdropBlurSigma]: 可选毛玻璃模糊半径 / Optional frosted-glass blur sigma.
  /// - [horizontalMargin]: 可选左右视口最小留白 / Optional minimum horizontal viewport margin.
  /// - [topPadding]: 可选顶部安全区额外保留高度 / Optional extra top clearance.
  const CascadingSubmenuShellStyle({
    this.backgroundColor,
    this.borderRadius,
    this.border,
    this.padding,
    this.shadows,
    this.backdropBlurSigma,
    this.horizontalMargin,
    this.topPadding,
  });

  /// 解析后的外壳背景色 / Resolved shell surface background color.
  final Color? backgroundColor;

  /// 解析后的外壳圆角 / Resolved shell corner radius.
  final BorderRadius? borderRadius;

  /// 可选外壳描边 / Optional shell outline border side.
  final BorderSide? border;

  /// 可选外壳内容内边距 / Optional inner padding around submenu content.
  final EdgeInsets? padding;

  /// 解析后的阴影列表 / Resolved elevation shadows.
  final List<BoxShadow>? shadows;

  /// 可选毛玻璃模糊半径 / Optional frosted-glass blur sigma.
  final double? backdropBlurSigma;

  /// 可选左右视口最小留白 / Optional minimum horizontal viewport margin.
  final double? horizontalMargin;

  /// 可选顶部安全区额外保留高度 / Optional extra top clearance.
  final double? topPadding;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CascadingSubmenuShellStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderRadius == borderRadius &&
        other.border == border &&
        other.padding == padding &&
        listEquals(other.shadows, shadows) &&
        other.backdropBlurSigma == backdropBlurSigma &&
        other.horizontalMargin == horizontalMargin &&
        other.topPadding == topPadding;
  }

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    borderRadius,
    border,
    padding,
    shadows == null ? null : Object.hashAll(shadows!),
    backdropBlurSigma,
    horizontalMargin,
    topPadding,
  );
}
