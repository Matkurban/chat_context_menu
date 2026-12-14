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
  SelectionHandlePainter({required this.color, required this.isBase});

  /// 手柄颜色。
  ///
  /// Handle color.
  final Color color;

  /// 是否为起点手柄。
  ///
  /// Whether this is the base (start) handle.
  final bool isBase;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double radius = size.width / 3;
    final double lineWidth = 2.5;
    final double cx = size.width / 2;
    final double lineHeight = (size.height - radius * 2).clamp(0.0, size.height);

    if (isBase) {
      canvas.drawCircle(Offset(cx, radius), radius, paint);
      canvas.drawRect(Rect.fromLTWH(cx - lineWidth / 2, radius * 2, lineWidth, lineHeight), paint);
    } else {
      final double circleY = size.height - radius;
      canvas.drawRect(Rect.fromLTWH(cx - lineWidth / 2, 0, lineWidth, lineHeight), paint);
      canvas.drawCircle(Offset(cx, circleY), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SelectionHandlePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isBase != isBase;
  }
}
