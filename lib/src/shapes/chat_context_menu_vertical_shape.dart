import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:flutter/widgets.dart';

/// 纵向弹出菜单的带圆角避让角标边框形状。
///
/// Rounded-rectangle [ShapeBorder] with a top or bottom directional arrow for vertical context menus.
class ChatContextMenuVerticalShape extends ShapeBorder {
  /// 创建一个纵向菜单角标边框形状。
  ///
  /// Creates a [ChatContextMenuVerticalShape].
  ///
  /// **参数 / Parameters:**
  /// - [arrowWidth]: 角标底边宽度 / Width of the arrow base.
  /// - [arrowHeight]: 角标高度 / Height of the arrow tip.
  /// - [arrowOffset]: 角标中心相对参考边缘的水平偏移量 / Horizontal center offset of the arrow relative to the reference edge.
  /// - [arrowDirection]: 角标指向方向（[ArrowVerticalDirection.up] 或 [ArrowVerticalDirection.down]） / Vertical direction the arrow points.
  /// - [borderRadius]: 菜单主体圆角 / Corner radius of the menu body.
  /// - [side]: 可选的外轮廓描边 / Optional outline border side.
  /// - [arrowFromEnd]: 是否以右边缘为 [arrowOffset] 的测量基准（右钉固形变时保持箭头 0 漂移） / Whether [arrowOffset] is measured from the right edge so the arrow stays pinned during width morphing.
  const ChatContextMenuVerticalShape({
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

  /// 角标中心相对参考边缘的偏移量 / Horizontal offset of the arrow center from the reference edge.
  final double arrowOffset;

  /// 角标指向方向 / Direction the arrow points vertically.
  final ArrowVerticalDirection arrowDirection;

  /// 菜单主体圆角 / Corner radius of the menu body.
  final BorderRadius borderRadius;

  /// 外轮廓描边样式 / Outline border side painted along the outer path.
  final BorderSide side;

  /// 是否以右边缘为角标偏移测量基准 / Whether [arrowOffset] is measured from the right edge.
  final bool arrowFromEnd;

  @override
  EdgeInsetsGeometry get dimensions {
    return EdgeInsets.only(
      top: arrowDirection == ArrowVerticalDirection.up ? arrowHeight : 0,
      bottom: arrowDirection == ArrowVerticalDirection.down ? arrowHeight : 0,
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
    final double left = rect.left;
    final double right = rect.right;
    final double top = rect.top + (arrowDirection == ArrowVerticalDirection.up ? arrowHeight : 0);
    final double bottom =
        rect.bottom - (arrowDirection == ArrowVerticalDirection.down ? arrowHeight : 0);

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

    final double cornerMargin = arrowDirection == ArrowVerticalDirection.up
        ? (borderRadius.topLeft.x > borderRadius.topRight.x
              ? borderRadius.topLeft.x
              : borderRadius.topRight.x)
        : (borderRadius.bottomLeft.x > borderRadius.bottomRight.x
              ? borderRadius.bottomLeft.x
              : borderRadius.bottomRight.x);
    final double safeMargin = cornerMargin + arrowWidth / 2;
    final double minX = left + safeMargin;
    final double maxX = right - safeMargin;
    final double rawArrowX = arrowFromEnd ? (right - arrowOffset) : (left + arrowOffset);
    final double arrowX = minX <= maxX ? rawArrowX.clamp(minX, maxX) : (left + right) / 2;
    final Path arrowPath = Path();
    switch (arrowDirection) {
      case ArrowVerticalDirection.up:
        arrowPath.moveTo(arrowX - arrowWidth / 2, top);
        arrowPath.lineTo(arrowX, rect.top);
        arrowPath.lineTo(arrowX + arrowWidth / 2, top);
      case ArrowVerticalDirection.down:
        arrowPath.moveTo(arrowX - arrowWidth / 2, bottom);
        arrowPath.lineTo(arrowX, rect.bottom);
        arrowPath.lineTo(arrowX + arrowWidth / 2, bottom);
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
    return ChatContextMenuVerticalShape(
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
    return other is ChatContextMenuVerticalShape &&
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
