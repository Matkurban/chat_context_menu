import 'package:flutter/widgets.dart';

/// 文本选区起止拖拽手柄（水滴圆头 + 竖线）绘制器。
///
/// [CustomPainter] drawing the circular-cap and vertical-stem selection handles.
class SelectionHandlePainter extends CustomPainter {
  /// 创建一个选区手柄绘制器。
  ///
  /// Creates a [SelectionHandlePainter].
  ///
  /// **参数 / Parameters:**
  /// - [color]: 手柄填充颜色 / Fill color of the handle.
  /// - [isBase]: 是否为起始手柄（`true` 圆头在上，`false` 圆头在下） / Whether this is the base handle (`true` cap on top, `false` cap on bottom).
  /// - [strokeWidth]: 手柄竖线描边宽度 / Vertical stem width.
  /// - [radiusRatio]: 手柄圆头半径与宽度之比 / Ratio of circular cap radius to handle width.
  SelectionHandlePainter({
    required this.color,
    required this.isBase,
    this.strokeWidth = 2.5,
    this.radiusRatio = 1 / 3,
  });

  /// 手柄颜色 / Handle color.
  final Color color;

  /// 是否为起点手柄 / Whether this is the base (start) handle.
  final bool isBase;

  /// 手柄竖线宽度 / Vertical stem stroke width.
  final double strokeWidth;

  /// 手柄圆头半径与宽度之比 / Ratio of circular cap radius to handle width.
  final double radiusRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double radius = size.width * radiusRatio;
    final double cx = size.width / 2;
    final double lineHeight = (size.height - radius * 2).clamp(0.0, size.height);

    if (isBase) {
      canvas.drawCircle(Offset(cx, radius), radius, paint);
      canvas.drawRect(
        Rect.fromLTWH(cx - strokeWidth / 2, radius * 2, strokeWidth, lineHeight),
        paint,
      );
    } else {
      final double circleY = size.height - radius;
      canvas.drawRect(Rect.fromLTWH(cx - strokeWidth / 2, 0, strokeWidth, lineHeight), paint);
      canvas.drawCircle(Offset(cx, circleY), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SelectionHandlePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.isBase != isBase ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radiusRatio != radiusRatio;
  }
}
