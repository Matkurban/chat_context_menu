import 'package:flutter/widgets.dart';

/// 模态遮罩层、毛玻璃背景模糊与锚点镂空高亮样式配置。
///
/// Styling configuration for the modal barrier, backdrop blur, anchor cutout hole, and active anchor scale.
class ChatContextMenuBarrierStyle {
  /// 创建遮罩层样式配置。
  ///
  /// Creates a barrier style configuration.
  ///
  /// **参数 / Parameters:**
  /// - [barrierColor]: 遮罩颜色，为空时使用主题默认值（透明） / Scrim color; falls back to theme default when null.
  /// - [barrierDismissible]: 点击遮罩区域是否关闭菜单，默认 `true` / Whether tapping the barrier dismisses the menu, defaults to `true`.
  /// - [barrierBlurSigma]: 遮罩层背景高斯模糊半径（`> 0` 时启用毛玻璃模糊），默认 `0.0` / Gaussian blur sigma applied behind the barrier (`> 0` enables blur), defaults to `0.0`.
  /// - [excludeAnchorFromBarrier]: 是否在遮罩层中镂空锚点区域，使其保持高亮且可穿透命中 / Whether to punch a cutout hole for the anchor rect in the barrier.
  /// - [barrierAnchorPadding]: 镂空区域相对锚点矩形向外扩展的内边距 / Outward padding applied around the anchor rect for the barrier cutout.
  /// - [barrierAnchorBorderRadius]: 镂空区域的圆角，建议与气泡圆角一致 / Optional border radius of the barrier cutout hole matching the anchor silhouette.
  /// - [activeAnchorScale]: 菜单打开期间锚点组件的按压缩放比例（如 `0.97`），`1.0` 表示不缩放 / Scale factor applied to the anchor widget while the menu is active (`1.0` disables scaling).
  const ChatContextMenuBarrierStyle({
    this.barrierColor,
    this.barrierDismissible = true,
    this.barrierBlurSigma = 0.0,
    this.excludeAnchorFromBarrier = false,
    this.barrierAnchorPadding = EdgeInsets.zero,
    this.barrierAnchorBorderRadius,
    this.activeAnchorScale = 1.0,
  });

  /// 遮罩层叠加颜色。
  ///
  /// Overlay scrim color of the modal barrier.
  final Color? barrierColor;

  /// 点击遮罩空白处是否允许关闭菜单。
  ///
  /// Whether tapping outside the menu dismisses it.
  final bool barrierDismissible;

  /// 遮罩层高斯模糊强度（`0` 表示不模糊）。
  ///
  /// Backdrop blur sigma for the modal barrier (`0` disables blur).
  final double barrierBlurSigma;

  /// 是否在遮罩中镂空锚点区域，避免遮暗目标消息并允许穿透点击。
  ///
  /// Whether the barrier excludes the anchor rectangle via an even-odd cutout hole.
  final bool excludeAnchorFromBarrier;

  /// 遮罩镂空相对锚点矩形向外扩展的边距。
  ///
  /// Inflation padding applied around the anchor rectangle for the cutout hole.
  final EdgeInsets barrierAnchorPadding;

  /// 遮罩镂空的圆角配置。
  ///
  /// Optional rounded corners for the cutout hole.
  final BorderRadius? barrierAnchorBorderRadius;

  /// 菜单激活期间锚点组件的缩放系数（`1.0` 时闲置与激活均不挂载缩放动画节点）。
  ///
  /// Scale factor applied to the anchor widget while active (`1.0` avoids mounting any scale animation).
  final double activeAnchorScale;

  /// 复制并覆盖部分字段生成新的遮罩样式配置。
  ///
  /// Returns a copy of this barrier style with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [barrierColor]: 新的遮罩颜色 / New barrier color.
  /// - [barrierDismissible]: 新的点击关闭标记 / New dismissible flag.
  /// - [barrierBlurSigma]: 新的遮罩模糊半径 / New barrier blur sigma.
  /// - [excludeAnchorFromBarrier]: 新的锚点镂空开关 / New exclude-anchor flag.
  /// - [barrierAnchorPadding]: 新的镂空扩展边距 / New cutout inflation padding.
  /// - [barrierAnchorBorderRadius]: 新的镂空圆角 / New cutout border radius.
  /// - [activeAnchorScale]: 新的激活态锚点缩放系数 / New active anchor scale factor.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuBarrierStyle] 实例 / A new [ChatContextMenuBarrierStyle] instance.
  ChatContextMenuBarrierStyle copyWith({
    Color? barrierColor,
    bool? barrierDismissible,
    double? barrierBlurSigma,
    bool? excludeAnchorFromBarrier,
    EdgeInsets? barrierAnchorPadding,
    BorderRadius? barrierAnchorBorderRadius,
    double? activeAnchorScale,
  }) {
    return ChatContextMenuBarrierStyle(
      barrierColor: barrierColor ?? this.barrierColor,
      barrierDismissible: barrierDismissible ?? this.barrierDismissible,
      barrierBlurSigma: barrierBlurSigma ?? this.barrierBlurSigma,
      excludeAnchorFromBarrier: excludeAnchorFromBarrier ?? this.excludeAnchorFromBarrier,
      barrierAnchorPadding: barrierAnchorPadding ?? this.barrierAnchorPadding,
      barrierAnchorBorderRadius: barrierAnchorBorderRadius ?? this.barrierAnchorBorderRadius,
      activeAnchorScale: activeAnchorScale ?? this.activeAnchorScale,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuBarrierStyle &&
        other.barrierColor == barrierColor &&
        other.barrierDismissible == barrierDismissible &&
        other.barrierBlurSigma == barrierBlurSigma &&
        other.excludeAnchorFromBarrier == excludeAnchorFromBarrier &&
        other.barrierAnchorPadding == barrierAnchorPadding &&
        other.barrierAnchorBorderRadius == barrierAnchorBorderRadius &&
        other.activeAnchorScale == activeAnchorScale;
  }

  @override
  int get hashCode => Object.hash(
    barrierColor,
    barrierDismissible,
    barrierBlurSigma,
    excludeAnchorFromBarrier,
    barrierAnchorPadding,
    barrierAnchorBorderRadius,
    activeAnchorScale,
  );
}
