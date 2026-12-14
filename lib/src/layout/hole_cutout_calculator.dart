import 'package:flutter/widgets.dart';

/// 遮罩镂空圆角矩形、中心缩放与内边距扩展计算工具类。
///
/// Utility for computing center-scaled rects, inflated barrier cutout rectangles, and rounded hole shapes.
abstract final class HoleCutoutCalculator {
  /// 以矩形中心为基准按 [scale] 等比缩放矩形；当 `scale == 1.0` 时直接返回原矩形。
  ///
  /// Scales [rect] uniformly around its center by [scale], returning [rect] unchanged when `scale == 1.0`.
  ///
  /// **参数 / Parameters:**
  /// - [rect]: 原始矩形 / Original rectangle.
  /// - [scale]: 缩放倍率 / Uniform scale factor around [rect.center].
  ///
  /// **返回值 / Returns:**
  /// - 缩放后的矩形 / The center-scaled [Rect].
  static Rect scaleRectFromCenter({required Rect rect, required double scale}) {
    if (scale == 1.0) return rect;
    return Rect.fromCenter(
      center: rect.center,
      width: rect.width * scale,
      height: rect.height * scale,
    );
  }

  /// 将 [rect] 按 [padding] 的四边尺寸向外扩展，用于遮罩镂空留白。
  ///
  /// Expands [rect] outward on each edge by [padding] for barrier cutout clearance.
  ///
  /// **参数 / Parameters:**
  /// - [rect]: 原始锚点矩形 / Original anchor rectangle.
  /// - [padding]: 四边扩展边距 / Outward inflation insets.
  ///
  /// **返回值 / Returns:**
  /// - 扩展后的矩形 / The inflated [Rect].
  static Rect inflateRect(Rect rect, EdgeInsets padding) {
    return Rect.fromLTRB(
      rect.left - padding.left,
      rect.top - padding.top,
      rect.right + padding.right,
      rect.bottom + padding.bottom,
    );
  }

  /// 根据已与视口求交的局部镂空矩形及圆角生成 [RRect] 镂空形状。
  ///
  /// Builds the viewport-local [RRect] hole silhouette from [holeLocalIntersectedViewport] and [borderRadius].
  ///
  /// **参数 / Parameters:**
  /// - [holeLocalIntersectedViewport]: 与视口求交后的局部镂空矩形 / Viewport-intersected local hole rect.
  /// - [borderRadius]: 可选圆角配置 / Optional corner radii.
  /// - [textDirection]: 文本方向（用于解析方向性圆角） / Text direction for resolving directional radii.
  ///
  /// **返回值 / Returns:**
  /// - 镂空圆角矩形；若矩形无效则返回 [RRect.zero] / The resolved [RRect], or [RRect.zero] when empty/non-finite.
  static RRect anchoredHoleShape({
    required Rect holeLocalIntersectedViewport,
    required BorderRadius? borderRadius,
    required TextDirection textDirection,
  }) {
    final Rect hole = holeLocalIntersectedViewport;
    if (!hole.isFinite || hole.width <= 0 || hole.height <= 0) {
      return RRect.zero;
    }
    if (borderRadius == null || borderRadius == BorderRadius.zero) {
      return RRect.fromRectXY(hole, 0, 0);
    }
    return borderRadius.resolve(textDirection).toRRect(hole);
  }
}
