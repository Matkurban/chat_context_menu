import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 锚点矩形与所有滚动视口及裁剪祖先求交的计算工具类。
///
/// Utility that intersects an anchor rectangle with all enclosing scrollable viewports and clipping ancestors.
abstract final class AnchorViewportClipper {
  /// 将 [anchorRect]（已处于 [overlayBox] 坐标系内）与沿途的滚动视口、裁剪祖先以及 [overlayBox] 自身边界求交，使遮罩镂空严格贴合用户实际可见区域。
  ///
  /// Intersects [anchorRect] (expressed in [overlayBox]'s coordinate space) with every enclosing [RenderAbstractViewport], clipping render object, and [overlayBox]'s bounds so the barrier hole matches what is actually visible.
  ///
  /// **参数 / Parameters:**
  /// - [context]: 锚点上下文 / Anchor build context.
  /// - [anchorRect]: 锚点在目标 Overlay 坐标系中的原始矩形 / Raw anchor rect in the target overlay coordinate space.
  /// - [anchorRenderBox]: 锚点对应的渲染盒 / The anchor's [RenderBox].
  /// - [overlayBox]: 目标 Overlay 的渲染盒，为 `null` 时使用窗口坐标系 / Target overlay [RenderBox], or `null` for window space.
  ///
  /// **返回值 / Returns:**
  /// - 求交裁剪后的可见锚点矩形；若求交为空则回退返回原 [anchorRect] / Clipped visible anchor rect, or [anchorRect] unchanged if intersection is empty.
  static Rect clipForHole({
    required BuildContext context,
    required Rect anchorRect,
    required RenderBox anchorRenderBox,
    RenderBox? overlayBox,
  }) {
    Rect result = anchorRect;

    void intersectWith(Rect other) {
      final Rect next = result.intersect(other);
      if (next.width > 0 && next.height > 0) {
        result = next;
      }
    }

    RenderObject? node = anchorRenderBox.parent;
    while (node != null && !identical(node, overlayBox)) {
      if (_clipsItsContents(node) && node is RenderBox && node.hasSize) {
        final Rect clipBoundsInOverlay = MatrixUtils.transformRect(
          node.getTransformTo(overlayBox),
          Offset.zero & node.size,
        );
        intersectWith(clipBoundsInOverlay);
      }
      node = node.parent;
    }

    if (overlayBox != null && overlayBox.hasSize) {
      intersectWith(Offset.zero & overlayBox.size);
    } else {
      final MediaQueryData? mq = MediaQuery.maybeOf(context);
      if (mq != null) {
        intersectWith(Offset.zero & mq.size);
      }
    }

    if (!(result.left.isFinite && result.top.isFinite) || result.width <= 0 || result.height <= 0) {
      return anchorRect;
    }
    return result;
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
