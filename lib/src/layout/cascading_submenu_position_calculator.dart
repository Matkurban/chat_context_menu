import 'dart:math';

import 'package:chat_context_menu/src/models/cascading_submenu_geometry.dart';
import 'package:flutter/widgets.dart';

/// 独立侧边级联二级子面板的定位、左右智能翻转与视口安全钳制纯数学计算引擎。
///
/// Pure geometry engine computing viewport-safe coordinates, left/right flipping, and vertical clamping for cascading submenu overlays.
abstract final class CascadingSubmenuPositionCalculator {
  /// 计算独立级联子面板在目标 Overlay 坐标系中的安全弹出位置与高度约束。
  ///
  /// Computes the viewport-safe overlay position and optional height constraint for a cascading submenu.
  ///
  /// **参数 / Parameters:**
  /// - [submenuSize]: 测量得到的级联子面板自然尺寸 / Measured natural size of the cascading submenu shell.
  /// - [overlaySize]: 目标 Overlay 的可用尺寸 / Hosting overlay dimensions.
  /// - [triggerRect]: 触发操作项在 Overlay 坐标系中的矩形 / Trigger action tile rectangle in overlay coordinates.
  /// - [parentPanelRect]: 父面板外壳在 Overlay 坐标系中的矩形 / Enclosing parent panel shell rectangle in overlay coordinates.
  /// - [parentIsHorizontalBar]: 父面板是否为横向工具栏布局 / Whether the parent panel uses `horizontalBar` layout.
  /// - [mediaPadding]: 系统安全区内边距 / Safe-area media padding.
  /// - [viewInsetsBottom]: 底部软键盘等遮挡高度 / Bottom view insets (e.g. keyboard height).
  /// - [horizontalMargin]: 左右视口边缘最小留白 / Minimum horizontal viewport margin.
  /// - [topPadding]: 顶部安全区之外额外保留高度 / Extra top viewport clearance.
  /// - [gap]: 父面板与子面板之间的间距 / Spacing gap between parent panel and submenu.
  /// - [verticalOffset]: 子面板顶边相对触发行顶边的垂直对齐偏移 / Vertical alignment offset relative to [triggerRect.top].
  /// - [preferLeft]: 是否优先尝试在父面板左侧展开（保持多级向左翻转连续性） / Whether to prefer opening to the left to preserve multi-level flip continuity.
  ///
  /// **返回值 / Returns:**
  /// - 计算完成的 [CascadingSubmenuGeometry] / The computed [CascadingSubmenuGeometry].
  static CascadingSubmenuGeometry compute({
    required Size submenuSize,
    required Size overlaySize,
    required Rect triggerRect,
    required Rect parentPanelRect,
    required bool parentIsHorizontalBar,
    required EdgeInsets mediaPadding,
    required double viewInsetsBottom,
    required double horizontalMargin,
    required double topPadding,
    required double gap,
    required double verticalOffset,
    bool preferLeft = false,
  }) {
    final double leftLimit = mediaPadding.left + horizontalMargin;
    final double rightLimit = max(
      leftLimit,
      overlaySize.width - mediaPadding.right - horizontalMargin,
    );
    final double topLimit = mediaPadding.top + topPadding;
    final double bottomLimit = max(
      topLimit,
      overlaySize.height - mediaPadding.bottom - viewInsetsBottom,
    );
    final double availableHeight = max(0.0, bottomLimit - topLimit);
    final double effectiveHeight = min(submenuSize.height, availableHeight);
    final double? maxHeight = submenuSize.height > availableHeight ? availableHeight : null;

    if (parentIsHorizontalBar) {
      final double belowSpace = bottomLimit - (parentPanelRect.bottom + gap);
      final double aboveSpace = (parentPanelRect.top - gap) - topLimit;
      final bool openedAbove;
      double y;
      if (belowSpace >= effectiveHeight) {
        openedAbove = false;
        y = parentPanelRect.bottom + gap;
      } else if (aboveSpace >= effectiveHeight) {
        openedAbove = true;
        y = parentPanelRect.top - gap - effectiveHeight;
      } else if (aboveSpace > belowSpace) {
        openedAbove = true;
        y = topLimit;
      } else {
        openedAbove = false;
        y = max(topLimit, bottomLimit - effectiveHeight);
      }
      y = y.clamp(topLimit, max(topLimit, bottomLimit - effectiveHeight));
      final double maxX = max(leftLimit, rightLimit - submenuSize.width);
      final double x = triggerRect.left.clamp(leftLimit, maxX);
      return CascadingSubmenuGeometry(
        offset: Offset(x, y),
        maxHeight: maxHeight,
        openedToLeft: false,
        openedAbove: openedAbove,
      );
    }

    final double rightX = parentPanelRect.right + gap;
    final double leftX = parentPanelRect.left - gap - submenuSize.width;
    final bool fitsRight = rightX + submenuSize.width <= rightLimit;
    final bool fitsLeft = leftX >= leftLimit;
    final double rightSpace = rightLimit - (parentPanelRect.right + gap);
    final double leftSpace = (parentPanelRect.left - gap) - leftLimit;
    final double maxX = max(leftLimit, rightLimit - submenuSize.width);

    final bool openedToLeft;
    double x;
    if (preferLeft) {
      if (fitsLeft) {
        openedToLeft = true;
        x = leftX;
      } else if (fitsRight) {
        openedToLeft = false;
        x = rightX;
      } else {
        openedToLeft = leftSpace >= rightSpace;
        x = (openedToLeft ? leftX : rightX).clamp(leftLimit, maxX);
      }
    } else {
      if (fitsRight) {
        openedToLeft = false;
        x = rightX;
      } else if (fitsLeft) {
        openedToLeft = true;
        x = leftX;
      } else {
        openedToLeft = leftSpace > rightSpace;
        x = (openedToLeft ? leftX : rightX).clamp(leftLimit, maxX);
      }
    }

    final double maxY = max(topLimit, bottomLimit - effectiveHeight);
    final double y = (triggerRect.top + verticalOffset).clamp(topLimit, maxY);

    return CascadingSubmenuGeometry(
      offset: Offset(x, y),
      maxHeight: maxHeight,
      openedToLeft: openedToLeft,
      openedAbove: false,
    );
  }
}
