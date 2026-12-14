import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:flutter/widgets.dart';

/// 横向弹出菜单的带圆角避让角标边框形状。
///
/// Rounded-rectangle [ShapeBorder] with a left or right directional arrow for horizontal context menus.
class ChatContextMenuHorizontalShape extends ShapeBorder {
  /// 创建一个横向菜单角标边框形状。
  ///
  /// Creates a [ChatContextMenuHorizontalShape].
  ///
  /// **参数 / Parameters:**
  /// - [arrowWidth]: 角标底边宽度 / Width of the arrow base.
  /// - [arrowHeight]: 角标高度 / Height of the arrow tip.
  /// - [arrowOffset]: 角标中心相对参考边缘的垂直偏移量 / Vertical center offset of the arrow relative to the reference edge.
  /// - [arrowDirection]: 角标指向方向（[ArrowHorizontalDirection.left] 或 [ArrowHorizontalDirection.right]） / Horizontal direction the arrow points.
  /// - [borderRadius]: 菜单主体圆角 / Corner radius of the menu body.
  /// - [side]: 可选的外轮廓描边 / Optional outline border side.
  /// - [arrowFromEnd]: 是否以底边为 [arrowOffset] 的测量基准（底钉固形变时保持箭头 0 漂移） / Whether [arrowOffset] is measured from the bottom edge so the arrow stays pinned during height morphing.
  const ChatContextMenuHorizontalShape({
    required this.arrowWidth,
    required this.arrowHeight,
    required this.arrowOffset,
    required this.arrowDirection,
    required this.borderRadius,
    this.side = BorderSide.none,
    this.arrowFromEnd = false,
  });

  /// 角标底边宽度 / Base width of the arrow.
  final double arrowWidth;

  /// 角标高度 / Tip height of the arrow.
  final double arrowHeight;

  /// 角标中心相对参考边缘的垂直偏移量 / Vertical offset of the arrow center from the reference edge.
  final double arrowOffset;

  /// 角标指向方向 / Direction the arrow points horizontally.
  final ArrowHorizontalDirection arrowDirection;

  /// 菜单主体圆角 / Corner radius of the menu body.
  final BorderRadius borderRadius;

  /// 外轮廓描边样式 / Outline border side painted along the outer path.
  final BorderSide side;

  /// 是否以底边为角标偏移测量基准 / Whether [arrowOffset] is measured from the bottom edge.
  final bool arrowFromEnd;

  @override
  EdgeInsetsGeometry get dimensions {
    return EdgeInsets.only(
      left: arrowDirection == ArrowHorizontalDirection.left ? arrowHeight : 0,
      right: arrowDirection == ArrowHorizontalDirection.right ? arrowHeight : 0,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final Rect innerRect = dimensions.resolve(textDirection).deflateRect(rect);
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        innerRect,
        topLeft: borderRadius.topLeft,
        topRight: borderRadius.topRight,
        bottomLeft: borderRadius.bottomLeft,
        bottomRight: borderRadius.bottomRight,
      ),
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final double left =
        rect.left + (arrowDirection == ArrowHorizontalDirection.left ? arrowHeight : 0);
    final double right =
        rect.right - (arrowDirection == ArrowHorizontalDirection.right ? arrowHeight : 0);
    final double top = rect.top;
    final double bottom = rect.bottom;

    final RRect rrect = RRect.fromLTRBAndCorners(
      left,
      top,
      right,
      bottom,
      topLeft: borderRadius.topLeft,
      topRight: borderRadius.topRight,
      bottomLeft: borderRadius.bottomLeft,
      bottomRight: borderRadius.bottomRight,
    );

    final Path bodyPath = Path()..addRRect(rrect);
    if (arrowHeight <= 0 || arrowWidth <= 0) {
      return bodyPath;
    }

    final double cornerMargin = arrowDirection == ArrowHorizontalDirection.left
        ? (borderRadius.topLeft.y > borderRadius.bottomLeft.y
              ? borderRadius.topLeft.y
              : borderRadius.bottomLeft.y)
        : (borderRadius.topRight.y > borderRadius.bottomRight.y
              ? borderRadius.topRight.y
              : borderRadius.bottomRight.y);
    final double safeMargin = cornerMargin + arrowWidth / 2;
    final double minY = top + safeMargin;
    final double maxY = bottom - safeMargin;
    final double rawArrowY = arrowFromEnd ? (bottom - arrowOffset) : (top + arrowOffset);
    final double arrowY = minY <= maxY ? rawArrowY.clamp(minY, maxY) : (top + bottom) / 2;
    final Path arrowPath = Path();
    switch (arrowDirection) {
      case ArrowHorizontalDirection.left:
        arrowPath.moveTo(left, arrowY - arrowWidth / 2);
        arrowPath.lineTo(rect.left, arrowY);
        arrowPath.lineTo(left, arrowY + arrowWidth / 2);
      case ArrowHorizontalDirection.right:
        arrowPath.moveTo(right, arrowY - arrowWidth / 2);
        arrowPath.lineTo(rect.right, arrowY);
        arrowPath.lineTo(right, arrowY + arrowWidth / 2);
    }
    arrowPath.close();

    return Path.combine(PathOperation.union, bodyPath, arrowPath);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side == BorderSide.none || side.width <= 0) return;
    final Path path = getOuterPath(rect, textDirection: textDirection);
    canvas.drawPath(path, side.toPaint());
  }

  @override
  ShapeBorder scale(double t) {
    return ChatContextMenuHorizontalShape(
      arrowWidth: arrowWidth * t,
      arrowHeight: arrowHeight * t,
      arrowOffset: arrowOffset * t,
      arrowDirection: arrowDirection,
      borderRadius: borderRadius * t,
      side: side.scale(t),
      arrowFromEnd: arrowFromEnd,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuHorizontalShape &&
        other.arrowWidth == arrowWidth &&
        other.arrowHeight == arrowHeight &&
        other.arrowOffset == arrowOffset &&
        other.arrowDirection == arrowDirection &&
        other.borderRadius == borderRadius &&
        other.side == side &&
        other.arrowFromEnd == arrowFromEnd;
  }

  @override
  int get hashCode => Object.hash(
    arrowWidth,
    arrowHeight,
    arrowOffset,
    arrowDirection,
    borderRadius,
    side,
    arrowFromEnd,
  );
}
