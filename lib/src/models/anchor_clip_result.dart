import 'package:flutter/widgets.dart';

/// 锚点矩形与滚动视口及裁剪祖先求交后的完整裁剪结果模型。
///
/// Immutable result of intersecting an anchor rectangle with all enclosing scrollable viewports and clipping ancestors.
class AnchorClipResult {
  /// 创建一个锚点裁剪结果。
  ///
  /// Creates an [AnchorClipResult].
  ///
  /// **参数 / Parameters:**
  /// - [rawRect]: 锚点在目标 Overlay 坐标系中的原始未裁剪矩形 / Unclipped raw anchor rectangle in overlay coordinates.
  /// - [visibleRect]: 与沿途滚动视口、裁剪祖先及 Overlay 边界求交后的可见矩形 / Visible anchor rectangle after intersecting with all viewports and clippers.
  /// - [viewportBounds]: 求交汇总后的外层视口边界矩形 / Combined enclosing viewport bounds in overlay coordinates.
  /// - [clippedTop]: 锚点顶部是否被视口或裁剪祖先裁切 / Whether the top edge of the anchor is clipped.
  /// - [clippedBottom]: 锚点底部是否被视口或裁剪祖先裁切 / Whether the bottom edge of the anchor is clipped.
  /// - [clippedLeft]: 锚点左侧是否被视口或裁剪祖先裁切 / Whether the left edge of the anchor is clipped.
  /// - [clippedRight]: 锚点右侧是否被视口或裁剪祖先裁切 / Whether the right edge of the anchor is clipped.
  const AnchorClipResult({
    required this.rawRect,
    required this.visibleRect,
    required this.viewportBounds,
    this.clippedTop = false,
    this.clippedBottom = false,
    this.clippedLeft = false,
    this.clippedRight = false,
  });

  /// 锚点在目标 Overlay 坐标系中的原始未裁剪矩形 / Unclipped raw anchor rectangle in overlay coordinates.
  final Rect rawRect;

  /// 与沿途滚动视口及裁剪祖先求交后的可见锚点矩形 / Visible anchor rectangle after viewport clipping.
  final Rect visibleRect;

  /// 求交汇总后的外层视口边界矩形 / Enclosing viewport bounds in overlay coordinates.
  final Rect viewportBounds;

  /// 顶部边缘是否被裁剪 / Whether the top edge is clipped.
  final bool clippedTop;

  /// 底部边缘是否被裁剪 / Whether the bottom edge is clipped.
  final bool clippedBottom;

  /// 左侧边缘是否被裁剪 / Whether the left edge is clipped.
  final bool clippedLeft;

  /// 右侧边缘是否被裁剪 / Whether the right edge is clipped.
  final bool clippedRight;

  /// 任意一边是否发生视口裁剪 / Whether any edge of the anchor is clipped.
  bool get isClipped => clippedTop || clippedBottom || clippedLeft || clippedRight;

  /// 纵向（顶部或底部）是否发生视口裁剪 / Whether the top or bottom edge is clipped.
  bool get isVerticallyClipped => clippedTop || clippedBottom;

  /// 锚点原始高度是否超过外层视口高度（容差 `0.5` 逻辑像素） / Whether the raw anchor height exceeds the viewport height by more than `0.5` logical pixels.
  bool get isOversizedVertically => rawRect.height > viewportBounds.height + 0.5;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AnchorClipResult &&
        other.rawRect == rawRect &&
        other.visibleRect == visibleRect &&
        other.viewportBounds == viewportBounds &&
        other.clippedTop == clippedTop &&
        other.clippedBottom == clippedBottom &&
        other.clippedLeft == clippedLeft &&
        other.clippedRight == clippedRight;
  }

  @override
  int get hashCode => Object.hash(
    rawRect,
    visibleRect,
    viewportBounds,
    clippedTop,
    clippedBottom,
    clippedLeft,
    clippedRight,
  );
}
