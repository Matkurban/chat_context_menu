import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:flutter/widgets.dart';

/// 菜单几何定位计算结果模型（供路由菜单与可选择文本菜单共同使用）。
///
/// Computed menu placement geometry shared by both route-based context menus and selectable text menus.
class MenuLayoutGeometry {
  /// 创建一个菜单几何定位结果。
  ///
  /// Creates a menu layout geometry result.
  ///
  /// **参数 / Parameters:**
  /// - [menuOffset]: 菜单左上角在所属 Overlay 坐标系中的偏移 / Top-left offset of the menu in the hosting overlay coordinate space.
  /// - [constrainedSize]: 经过可用高度/宽度约束后的菜单内容尺寸 / Menu content size after viewport clamping.
  /// - [arrowOffset]: 角标中心相对菜单边缘的偏移量（已避让圆角） / Arrow center offset relative to the menu edge, clamped away from rounded corners.
  /// - [verticalArrow]: 纵向布局下的角标方向 / Arrow direction for vertical placement.
  /// - [horizontalArrow]: 横向布局下的角标方向 / Arrow direction for horizontal placement.
  /// - [scaleAlignment]: 归一化后的缩放原点对齐方式 / Normalized scale origin alignment.
  /// - [anchorCenter]: 最终选定锚点在所属 Overlay 坐标系中的中心点 / Center point of the resolved anchor in overlay coordinates.
  /// - [maxHeight]: 若菜单超出可用高度则提供最大高度限制，否则为 `null` / Optional maximum height cap when content exceeds viewport height.
  /// - [overlaySize]: 计算定位时所基于的目标 Overlay 尺寸 / Hosting overlay size used for edge-pinned positioning.
  /// - [isOverlayingAnchor]: 锚点外部是否无足够空间导致菜单叠加悬浮在锚点可视区域内部 / Whether the menu overlays the anchor due to insufficient external viewport space.
  const MenuLayoutGeometry({
    required this.menuOffset,
    required this.constrainedSize,
    required this.arrowOffset,
    this.verticalArrow,
    this.horizontalArrow,
    required this.scaleAlignment,
    required this.anchorCenter,
    this.maxHeight,
    this.overlaySize = Size.zero,
    this.isOverlayingAnchor = false,
  });

  /// 菜单左上角在 Overlay 坐标系中的位置 / Top-left position of the menu in overlay coordinates.
  final Offset menuOffset;

  /// 约束后的菜单尺寸 / Constrained menu size.
  final Size constrainedSize;

  /// 角标中心相对菜单边缘的安全偏移量 / Safe arrow center offset relative to the menu edge.
  final double arrowOffset;

  /// 纵向布局下的角标指向方向 / Vertical arrow direction when laid out vertically.
  final ArrowVerticalDirection? verticalArrow;

  /// 横向布局下的角标指向方向 / Horizontal arrow direction when laid out horizontally.
  final ArrowHorizontalDirection? horizontalArrow;

  /// 菜单缩放动画对齐原点 / Scale animation alignment origin.
  final Alignment scaleAlignment;

  /// 最终生效锚点的中心坐标 / Center coordinate of the effective anchor.
  final Offset anchorCenter;

  /// 当菜单高度被视口裁剪时对应的最大高度约束 / Optional height constraint when menu exceeds viewport height.
  final double? maxHeight;

  /// 目标 Overlay 尺寸（用于锚点近边钉固换算） / Hosting overlay dimensions used for near-edge pinning.
  final Size overlaySize;

  /// 锚点外部空间不足时菜单是否叠加悬浮于锚点内部 / Whether the menu overlays inside the anchor area.
  final bool isOverlayingAnchor;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuLayoutGeometry &&
        other.menuOffset == menuOffset &&
        other.constrainedSize == constrainedSize &&
        other.arrowOffset == arrowOffset &&
        other.verticalArrow == verticalArrow &&
        other.horizontalArrow == horizontalArrow &&
        other.scaleAlignment == scaleAlignment &&
        other.anchorCenter == anchorCenter &&
        other.maxHeight == maxHeight &&
        other.overlaySize == overlaySize &&
        other.isOverlayingAnchor == isOverlayingAnchor;
  }

  @override
  int get hashCode => Object.hash(
    menuOffset,
    constrainedSize,
    arrowOffset,
    verticalArrow,
    horizontalArrow,
    scaleAlignment,
    anchorCenter,
    maxHeight,
    overlaySize,
    isOverlayingAnchor,
  );
}
