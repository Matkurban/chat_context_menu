import 'package:chat_context_menu/src/models/anchor_clip_result.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 锚点矩形与所有滚动视口及裁剪祖先求交的计算工具类。
///
/// Utility that intersects an anchor rectangle with all enclosing scrollable viewports and clipping ancestors.
abstract final class AnchorViewportClipper {
  /// 边缘裁剪检测的浮点容差（逻辑像素） / Logical pixel tolerance used for edge clipping detection.
  static const double _clipTolerance = 0.5;

  /// 将 [anchorRect]（已处于 [overlayBox] 坐标系内）与沿途的滚动视口、裁剪祖先以及 [overlayBox] 自身边界求交，返回完整裁剪结果 [AnchorClipResult]。
  ///
  /// Intersects [anchorRect] (in [overlayBox]'s coordinate space) with every enclosing [RenderAbstractViewport], clipping render object, and [overlayBox]'s bounds, returning an [AnchorClipResult].
  ///
  /// **参数 / Parameters:**
  /// - [context]: 锚点上下文 / Anchor build context.
  /// - [anchorRect]: 锚点在目标 Overlay 坐标系中的原始矩形 / Raw anchor rect in the target overlay coordinate space.
  /// - [anchorRenderBox]: 锚点对应的渲染盒 / The anchor's [RenderBox].
  /// - [overlayBox]: 目标 Overlay 的渲染盒，为 `null` 时使用窗口坐标系 / Target overlay [RenderBox], or `null` for window space.
  ///
  /// **返回值 / Returns:**
  /// - 包含可见矩形、外层视口边界与四边裁剪标记的 [AnchorClipResult] / The computed [AnchorClipResult].
  static AnchorClipResult clipAnchor({
    required BuildContext context,
    required Rect anchorRect,
    required RenderBox anchorRenderBox,
    RenderBox? overlayBox,
  }) {
    Rect? viewportBounds;

    void intersectViewport(Rect other) {
      if (!other.isFinite || other.width <= 0 || other.height <= 0) return;
      if (viewportBounds == null) {
        viewportBounds = other;
      } else {
        final Rect next = viewportBounds!.intersect(other);
        if (next.isFinite && next.width > 0 && next.height > 0) {
          viewportBounds = next;
        }
      }
    }

    RenderObject? node = anchorRenderBox.parent;
    while (node != null && !identical(node, overlayBox)) {
      if (_clipsItsContents(node) && node is RenderBox && node.hasSize) {
        final Rect clipBoundsInOverlay = MatrixUtils.transformRect(
          node.getTransformTo(overlayBox),
          Offset.zero & node.size,
        );
        intersectViewport(clipBoundsInOverlay);
      }
      node = node.parent;
    }

    if (overlayBox != null && overlayBox.hasSize) {
      intersectViewport(Offset.zero & overlayBox.size);
    } else {
      final MediaQueryData? mq = MediaQuery.maybeOf(context);
      if (mq != null) {
        intersectViewport(Offset.zero & mq.size);
      }
    }

    final Rect resolvedViewport = viewportBounds ?? anchorRect;
    final Rect intersected = anchorRect.intersect(resolvedViewport);
    final bool validIntersection =
        intersected.isFinite && intersected.width > 0 && intersected.height > 0;
    final Rect visibleRect = validIntersection ? intersected : anchorRect;

    return AnchorClipResult(
      rawRect: anchorRect,
      visibleRect: visibleRect,
      viewportBounds: resolvedViewport,
      clippedTop: validIntersection && (visibleRect.top - anchorRect.top) > _clipTolerance,
      clippedBottom: validIntersection && (anchorRect.bottom - visibleRect.bottom) > _clipTolerance,
      clippedLeft: validIntersection && (visibleRect.left - anchorRect.left) > _clipTolerance,
      clippedRight: validIntersection && (anchorRect.right - visibleRect.right) > _clipTolerance,
    );
  }

  /// 将 [anchorRect] 与沿途滚动视口、裁剪祖先及 [overlayBox] 边界求交，返回可见矩形（向后兼容入口）。
  ///
  /// Intersects [anchorRect] with enclosing viewports and clippers and returns the visible rectangle.
  ///
  /// **参数 / Parameters:**
  /// - [context]: 锚点上下文 / Anchor build context.
  /// - [anchorRect]: 锚点在目标 Overlay 坐标系中的原始矩形 / Raw anchor rect in the target overlay coordinate space.
  /// - [anchorRenderBox]: 锚点对应的渲染盒 / The anchor's [RenderBox].
  /// - [overlayBox]: 目标 Overlay 的渲染盒，为 `null` 时使用窗口坐标系 / Target overlay [RenderBox], or `null` for window space.
  ///
  /// **返回值 / Returns:**
  /// - 求交裁剪后的可见锚点矩形 / Clipped visible anchor rect.
  static Rect clipForHole({
    required BuildContext context,
    required Rect anchorRect,
    required RenderBox anchorRenderBox,
    RenderBox? overlayBox,
  }) {
    return clipAnchor(
      context: context,
      anchorRect: anchorRect,
      anchorRenderBox: anchorRenderBox,
      overlayBox: overlayBox,
    ).visibleRect;
  }

  /// 判断给定的渲染对象是否会对其子树执行裁剪 / Returns whether [node] clips its descendants.
  ///
  /// **参数 / Parameters:**
  /// - [node]: 待检测的渲染对象 / Render object to inspect.
  ///
  /// **返回值 / Returns:**
  /// - 执行裁剪返回 `true`，否则返回 `false` / `true` if [node] clips its contents.
  static bool _clipsItsContents(RenderObject node) {
    if (node is RenderAbstractViewport) return true;
    if (node is RenderClipRect) return node.clipBehavior != Clip.none;
    if (node is RenderClipRRect) return node.clipBehavior != Clip.none;
    if (node is RenderClipOval) return node.clipBehavior != Clip.none;
    if (node is RenderClipPath) return node.clipBehavior != Clip.none;
    if (node is RenderPhysicalModel) return node.clipBehavior != Clip.none;
    if (node is RenderPhysicalShape) return node.clipBehavior != Clip.none;
    return false;
  }
}
