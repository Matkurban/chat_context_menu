import 'dart:math';

import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_position_mode.dart';
import 'package:chat_context_menu/src/models/menu_layout_geometry.dart';
import 'package:flutter/widgets.dart';

/// 路由菜单与可选择文本菜单统一共用的纵/横向定位、边缘收敛、超长叠加降级与角标防圆角溢出计算引擎。
///
/// Unified geometry calculation engine shared by both route-based context menus and selectable text menus for vertical/horizontal placement, oversized overlay fallback, viewport clamping, and corner-safe arrow offsetting.
abstract final class MenuPositionCalculator {
  /// 计算纵向布局（[Axis.vertical]）下的菜单位置、约束尺寸、角标方向及安全偏移。
  ///
  /// Computes menu position, constrained size, arrow direction, and corner-safe arrow offset for vertical ([Axis.vertical]) placement.
  ///
  /// **参数 / Parameters:**
  /// - [menuSize]: 测量得到的菜单内容尺寸（不含额外角标高度） / Measured menu content size excluding arrow height.
  /// - [overlaySize]: 目标 Overlay 的可用尺寸 / Hosting overlay dimensions.
  /// - [anchorRect]: 锚点组件或选区在 Overlay 坐标系中的矩形 / Anchor or selection rectangle in overlay coordinates.
  /// - [pointerRect]: 可选的指针点击矩形（Overlay 坐标系） / Optional pointer-down rectangle in overlay coordinates.
  /// - [positionMode]: 定位模式（`outside` 或 `pointer`） / Positioning mode (`outside` or `pointer`).
  /// - [mediaPadding]: 媒体安全区边距 / Safe-area media padding.
  /// - [viewInsetsBottom]: 底部输入法等遮挡高度 / Bottom view insets (e.g. keyboard height).
  /// - [topPadding]: 额外顶部保留间距 / Extra top clearance.
  /// - [horizontalMargin]: 左右边缘最小留白 / Minimum horizontal viewport margin.
  /// - [spacing]: 菜单与锚点间距 / Spacing gap between menu and anchor.
  /// - [arrowHeight]: 角标高度 / Arrow height.
  /// - [arrowWidth]: 角标底边宽度 / Arrow base width.
  /// - [borderRadius]: 菜单主体圆角 / Menu body border radius.
  /// - [layoutConstraints]: 可选可用布局区域约束 / Optional layout area constraints.
  /// - [preferTop]: 是否优先尝试在锚点上方展示（可选择文本默认 `true`，气泡路由默认 `false`） / Whether to prefer placing above the anchor first (`true` for selectable text, `false` for bubble routes).
  ///
  /// **返回值 / Returns:**
  /// - 计算完成的 [MenuLayoutGeometry] / The computed [MenuLayoutGeometry].
  static MenuLayoutGeometry computeVertical({
    required Size menuSize,
    required Size overlaySize,
    required Rect anchorRect,
    Rect? pointerRect,
    required ChatContextMenuPositionMode positionMode,
    required EdgeInsets mediaPadding,
    required double viewInsetsBottom,
    required double topPadding,
    required double horizontalMargin,
    required double spacing,
    required double arrowHeight,
    required double arrowWidth,
    required BorderRadius borderRadius,
    BoxConstraints? layoutConstraints,
    bool preferTop = false,
  }) {
    final double topLimit = mediaPadding.top + topPadding;
    final double screenBottomLimit = overlaySize.height - (mediaPadding.bottom + viewInsetsBottom);
    final double availableHeightFromConstraints =
        (layoutConstraints != null && layoutConstraints.maxHeight.isFinite)
        ? layoutConstraints.maxHeight
        : max(0.0, screenBottomLimit - topLimit);
    final double bottomLimit = topLimit + availableHeightFromConstraints;

    final double availableHeight = max(0.0, bottomLimit - topLimit);
    double maxChildHeight = max(0.0, availableHeight - arrowHeight);
    double constrainedChildHeight = menuSize.height;
    double effectiveSpacing = spacing;

    if (constrainedChildHeight > maxChildHeight) {
      constrainedChildHeight = maxChildHeight;
      effectiveSpacing = 0;
    }

    double menuHeight = constrainedChildHeight + arrowHeight;
    double totalHeight = menuHeight + effectiveSpacing;
    final double widgetBottomSpace = bottomLimit - anchorRect.bottom;
    final double widgetTopSpace = anchorRect.top - topLimit;
    final bool fitsOutsideAnchor =
        widgetTopSpace >= totalHeight || widgetBottomSpace >= totalHeight;

    final double minX = horizontalMargin;
    final double maxX = max(minX, overlaySize.width - menuSize.width - horizontalMargin);

    if (!fitsOutsideAnchor) {
      maxChildHeight = availableHeight;
      constrainedChildHeight = min(menuSize.height, maxChildHeight);
      effectiveSpacing = constrainedChildHeight < menuSize.height ? 0.0 : spacing;
      menuHeight = constrainedChildHeight;
      totalHeight = menuHeight + effectiveSpacing;
      final double minY = topLimit;
      final double maxY = max(minY, bottomLimit - menuHeight);

      final Rect effectiveAnchor;
      final double x;
      final double y;
      ArrowVerticalDirection arrowDirection;

      if (pointerRect != null) {
        final double clampedTop = pointerRect.top.clamp(topLimit, bottomLimit);
        final double clampedBottom = pointerRect.bottom.clamp(topLimit, bottomLimit);
        final Rect clampedPointer = Rect.fromLTRB(
          pointerRect.left,
          min(clampedTop, clampedBottom),
          pointerRect.right,
          max(clampedTop, clampedBottom),
        );
        effectiveAnchor = clampedPointer;
        final double pBottomSpace = bottomLimit - clampedPointer.bottom;
        final double pTopSpace = clampedPointer.top - topLimit;
        if (preferTop) {
          if (pTopSpace >= totalHeight || pTopSpace > pBottomSpace) {
            arrowDirection = ArrowVerticalDirection.down;
            y = (clampedPointer.top - menuHeight - effectiveSpacing).clamp(minY, maxY);
          } else {
            arrowDirection = ArrowVerticalDirection.up;
            y = (clampedPointer.bottom + effectiveSpacing).clamp(minY, maxY);
          }
        } else {
          if (pBottomSpace >= totalHeight || pBottomSpace >= pTopSpace) {
            arrowDirection = ArrowVerticalDirection.up;
            y = (clampedPointer.bottom + effectiveSpacing).clamp(minY, maxY);
          } else {
            arrowDirection = ArrowVerticalDirection.down;
            y = (clampedPointer.top - menuHeight - effectiveSpacing).clamp(minY, maxY);
          }
        }
        x = (clampedPointer.center.dx - menuSize.width / 2).clamp(minX, maxX);
      } else {
        effectiveAnchor = anchorRect;
        arrowDirection = ArrowVerticalDirection.up;
        final double bandTop = max(anchorRect.top, topLimit);
        final double bandBottom = min(anchorRect.bottom, bottomLimit);
        final double visibleBandCenterY = bandBottom > bandTop
            ? (bandTop + bandBottom) / 2
            : (topLimit + bottomLimit) / 2;
        y = (visibleBandCenterY - menuHeight / 2).clamp(minY, maxY);
        x = (anchorRect.center.dx - menuSize.width / 2).clamp(minX, maxX);
      }

      final double safeMargin = maxRadius(borderRadius) + arrowWidth / 2;
      final double arrowOffset = clampArrowOffset(
        rawOffset: effectiveAnchor.center.dx - x,
        extent: menuSize.width,
        safeMargin: safeMargin,
      );
      final Offset center = Offset(x + menuSize.width / 2, y + menuHeight / 2);
      final Alignment alignment = normalizedOverlayAlignment(
        point: effectiveAnchor.center,
        overlaySize: overlaySize,
      );

      return MenuLayoutGeometry(
        menuOffset: Offset(x, y),
        constrainedSize: Size(menuSize.width, constrainedChildHeight),
        arrowOffset: arrowOffset,
        verticalArrow: arrowDirection,
        scaleAlignment: alignment,
        anchorCenter: center,
        maxHeight: constrainedChildHeight < menuSize.height ? constrainedChildHeight : null,
        overlaySize: overlaySize,
        isOverlayingAnchor: true,
      );
    }

    final bool usePointerAnchor =
        pointerRect != null && positionMode == ChatContextMenuPositionMode.pointer;
    final Rect effectiveAnchor = usePointerAnchor ? pointerRect : anchorRect;
    final double bottomSpace = bottomLimit - effectiveAnchor.bottom;
    final double topSpace = effectiveAnchor.top - topLimit;

    ArrowVerticalDirection arrowDirection;
    double y;

    if (preferTop) {
      if (topSpace >= totalHeight) {
        arrowDirection = ArrowVerticalDirection.down;
        y = effectiveAnchor.top - menuHeight - effectiveSpacing;
      } else if (bottomSpace >= totalHeight) {
        arrowDirection = ArrowVerticalDirection.up;
        y = effectiveAnchor.bottom + effectiveSpacing;
      } else if (topSpace > bottomSpace) {
        arrowDirection = ArrowVerticalDirection.down;
        y = effectiveAnchor.top - menuHeight - effectiveSpacing;
      } else {
        arrowDirection = ArrowVerticalDirection.up;
        y = effectiveAnchor.bottom + effectiveSpacing;
      }
    } else {
      arrowDirection = ArrowVerticalDirection.up;
      y = effectiveAnchor.bottom + effectiveSpacing;

      if (y + menuHeight > bottomLimit) {
        if (topSpace > totalHeight) {
          y = effectiveAnchor.top - menuHeight - effectiveSpacing;
          arrowDirection = ArrowVerticalDirection.down;
        } else if (topSpace > bottomSpace) {
          y = effectiveAnchor.top - menuHeight - effectiveSpacing;
          arrowDirection = ArrowVerticalDirection.down;
        } else if (y + totalHeight > bottomLimit) {
          final double maxAllowedY = bottomLimit - menuHeight;
          if (maxAllowedY <= effectiveAnchor.bottom) {
            y = effectiveAnchor.top - menuHeight - effectiveSpacing;
            arrowDirection = ArrowVerticalDirection.down;
          } else {
            y = max(maxAllowedY, effectiveAnchor.bottom + effectiveSpacing);
          }
        }
      }
    }

    final double minY = topLimit;
    final double maxY = max(minY, bottomLimit - menuHeight);
    y = y.clamp(minY, maxY);

    final double x = (effectiveAnchor.center.dx - menuSize.width / 2).clamp(minX, maxX);

    final double safeMargin = maxRadius(borderRadius) + arrowWidth / 2;
    final double rawArrowOffset = effectiveAnchor.center.dx - x;
    final double arrowOffset = clampArrowOffset(
      rawOffset: rawArrowOffset,
      extent: menuSize.width,
      safeMargin: safeMargin,
    );

    final Offset center = Offset(x + menuSize.width / 2, y + menuHeight / 2);
    final Alignment alignment = normalizedOverlayAlignment(
      point: effectiveAnchor.center,
      overlaySize: overlaySize,
    );

    return MenuLayoutGeometry(
      menuOffset: Offset(x, y),
      constrainedSize: Size(menuSize.width, constrainedChildHeight),
      arrowOffset: arrowOffset,
      verticalArrow: arrowDirection,
      scaleAlignment: alignment,
      anchorCenter: center,
      maxHeight: constrainedChildHeight < menuSize.height ? constrainedChildHeight : null,
      overlaySize: overlaySize,
    );
  }

  /// 计算横向布局（[Axis.horizontal]）下的菜单位置、约束尺寸、角标方向及安全偏移。
  ///
  /// Computes menu position, constrained size, arrow direction, and corner-safe arrow offset for horizontal ([Axis.horizontal]) placement.
  ///
  /// **参数 / Parameters:**
  /// - [menuSize]: 测量得到的菜单内容尺寸 / Measured menu content size.
  /// - [overlaySize]: 目标 Overlay 的可用尺寸 / Hosting overlay dimensions.
  /// - [anchorRect]: 锚点组件或选区在 Overlay 坐标系中的矩形 / Anchor or selection rectangle in overlay coordinates.
  /// - [pointerRect]: 可选的指针点击矩形（Overlay 坐标系） / Optional pointer-down rectangle in overlay coordinates.
  /// - [positionMode]: 定位模式（`outside` 或 `pointer`） / Positioning mode (`outside` or `pointer`).
  /// - [mediaPadding]: 媒体安全区边距 / Safe-area media padding.
  /// - [viewInsetsBottom]: 底部输入法等遮挡高度 / Bottom view insets.
  /// - [topPadding]: 额外顶部保留间距 / Extra top clearance.
  /// - [horizontalMargin]: 边缘最小留白 / Minimum edge margin.
  /// - [spacing]: 菜单与锚点间距 / Spacing gap between menu and anchor.
  /// - [arrowHeight]: 角标高度 / Arrow height.
  /// - [arrowWidth]: 角标底边宽度 / Arrow base width.
  /// - [borderRadius]: 菜单主体圆角 / Menu body border radius.
  /// - [centerVertically]: 非 pointer 模式下是否垂直居中对齐锚点（可选择文本为 `true`，气泡路由为 `false` 顶部优先对齐） / Whether to vertically center-align with the anchor in outside mode.
  ///
  /// **返回值 / Returns:**
  /// - 计算完成的 [MenuLayoutGeometry] / The computed [MenuLayoutGeometry].
  static MenuLayoutGeometry computeHorizontal({
    required Size menuSize,
    required Size overlaySize,
    required Rect anchorRect,
    Rect? pointerRect,
    required ChatContextMenuPositionMode positionMode,
    required EdgeInsets mediaPadding,
    required double viewInsetsBottom,
    required double topPadding,
    required double horizontalMargin,
    required double spacing,
    required double arrowHeight,
    required double arrowWidth,
    required BorderRadius borderRadius,
    bool centerVertically = false,
  }) {
    final bool isPointerMode =
        positionMode == ChatContextMenuPositionMode.pointer && pointerRect != null;
    Rect effectiveAnchor = isPointerMode ? pointerRect : anchorRect;

    final double leftLimit = mediaPadding.left + horizontalMargin;
    final double rightLimit = overlaySize.width - mediaPadding.right - horizontalMargin;
    final double topLimit = mediaPadding.top + topPadding;
    final double bottomLimit = overlaySize.height - (mediaPadding.bottom + viewInsetsBottom);

    final double rawMenuTotalWidth = menuSize.width + arrowHeight;
    final double anchorRightSpace = rightLimit - anchorRect.right - spacing;
    final double anchorLeftSpace = anchorRect.left - leftLimit - spacing;
    final bool isOverlayingAnchor =
        anchorLeftSpace < rawMenuTotalWidth && anchorRightSpace < rawMenuTotalWidth;
    final double effectiveArrowHeight = isOverlayingAnchor ? 0.0 : arrowHeight;
    final double menuTotalWidth = menuSize.width + effectiveArrowHeight;

    double rightSpace = rightLimit - effectiveAnchor.right - spacing;
    double leftSpace = effectiveAnchor.left - leftLimit - spacing;

    if (!isPointerMode && isOverlayingAnchor && pointerRect != null) {
      effectiveAnchor = pointerRect;
      rightSpace = rightLimit - effectiveAnchor.right - spacing;
      leftSpace = effectiveAnchor.left - leftLimit - spacing;
    }

    ArrowHorizontalDirection arrowDirection;
    double x;

    if (rightSpace >= menuTotalWidth) {
      x = effectiveAnchor.right + spacing;
      arrowDirection = ArrowHorizontalDirection.left;
    } else if (leftSpace >= menuTotalWidth) {
      x = effectiveAnchor.left - spacing - menuTotalWidth;
      arrowDirection = ArrowHorizontalDirection.right;
    } else if (leftSpace > rightSpace) {
      arrowDirection = ArrowHorizontalDirection.right;
      x = max(leftLimit, effectiveAnchor.left - spacing - menuTotalWidth);
    } else {
      arrowDirection = ArrowHorizontalDirection.left;
      x = min(rightLimit - menuTotalWidth, effectiveAnchor.right + spacing);
      if (x < leftLimit) x = leftLimit;
    }

    final double anchorCenterY = effectiveAnchor.center.dy;
    double y;

    if (isPointerMode || centerVertically) {
      y = anchorCenterY - menuSize.height / 2;
      final double maxY = max(topLimit, bottomLimit - menuSize.height);
      y = y.clamp(topLimit, maxY);
    } else {
      final double topAlignedY = effectiveAnchor.top;
      final bool fitsWithTopAlign = topAlignedY + menuSize.height <= bottomLimit - horizontalMargin;
      if (fitsWithTopAlign) {
        y = max(topLimit + horizontalMargin, topAlignedY);
      } else {
        y = max(topLimit + horizontalMargin, effectiveAnchor.bottom - menuSize.height);
      }
      final double maxY = max(topLimit, bottomLimit - menuSize.height);
      y = y.clamp(topLimit, maxY);
    }

    final double safeMargin = maxRadius(borderRadius) + arrowWidth / 2;
    final double arrowOffset = clampArrowOffset(
      rawOffset: anchorCenterY - y,
      extent: menuSize.height,
      safeMargin: safeMargin,
    );

    final Offset center = Offset(x + menuTotalWidth / 2, y + menuSize.height / 2);
    final Alignment alignment = normalizedOverlayAlignment(
      point: effectiveAnchor.center,
      overlaySize: overlaySize,
    );

    return MenuLayoutGeometry(
      menuOffset: Offset(x, y),
      constrainedSize: menuSize,
      arrowOffset: arrowOffset,
      horizontalArrow: arrowDirection,
      scaleAlignment: alignment,
      anchorCenter: center,
      overlaySize: overlaySize,
      isOverlayingAnchor: isOverlayingAnchor,
    );
  }

  /// 计算圆角配置中四个角的半径最大值。
  ///
  /// Returns the maximum corner radius component across all four corners of [radius].
  ///
  /// **参数 / Parameters:**
  /// - [radius]: 菜单主体圆角 / Menu body border radius.
  ///
  /// **返回值 / Returns:**
  /// - 最大圆角半径 / Maximum corner radius value.
  static double maxRadius(BorderRadius radius) {
    return <double>[
      radius.topLeft.x,
      radius.topLeft.y,
      radius.topRight.x,
      radius.topRight.y,
      radius.bottomLeft.x,
      radius.bottomLeft.y,
      radius.bottomRight.x,
      radius.bottomRight.y,
    ].reduce(max);
  }

  /// 将角标偏移钳制在 `[safeMargin, extent - safeMargin]` 内，当菜单尺寸过小时自动居中以防越界。
  ///
  /// Clamps [rawOffset] into `[safeMargin, extent - safeMargin]`, falling back to `extent / 2` when the menu is narrower than `2 * safeMargin`.
  ///
  /// **参数 / Parameters:**
  /// - [rawOffset]: 原始角标偏移量 / Unclamped arrow offset.
  /// - [extent]: 菜单沿角标滑动轴的总长度 / Menu length along the arrow axis.
  /// - [safeMargin]: 单侧防圆角溢出安全留白 / Safe margin on each side to clear rounded corners.
  ///
  /// **返回值 / Returns:**
  /// - 安全钳制后的角标偏移量 / Safely clamped arrow offset.
  static double clampArrowOffset({
    required double rawOffset,
    required double extent,
    required double safeMargin,
  }) {
    if (extent <= 0) return 0;
    if (safeMargin * 2 >= extent) {
      return extent / 2;
    }
    return rawOffset.clamp(safeMargin, extent - safeMargin);
  }

  /// 将 Overlay 坐标点转换为归一化 `Alignment(-1..1, -1..1)`。
  ///
  /// Converts an overlay-space [point] into a normalized `Alignment` within `[-1.0, 1.0]`.
  ///
  /// **参数 / Parameters:**
  /// - [point]: 目标点坐标 / Target coordinate in overlay space.
  /// - [overlaySize]: Overlay 尺寸 / Hosting overlay dimensions.
  ///
  /// **返回值 / Returns:**
  /// - 归一化后的 [Alignment] / Normalized [Alignment].
  static Alignment normalizedOverlayAlignment({required Offset point, required Size overlaySize}) {
    if (overlaySize.width <= 0 || overlaySize.height <= 0) {
      return Alignment.center;
    }
    final double alignX = ((point.dx / overlaySize.width) * 2 - 1).clamp(-1.0, 1.0);
    final double alignY = ((point.dy / overlaySize.height) * 2 - 1).clamp(-1.0, 1.0);
    return Alignment(alignX, alignY);
  }
}
