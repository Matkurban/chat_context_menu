import 'package:chat_context_menu/src/selectable/selection_handle_painter.dart';
import 'package:flutter/widgets.dart';

/// 渲染单个选区手柄图形的无状态组件。
///
/// Stateless widget rendering a single text selection handle shape.
class SelectionHandleWidget extends StatelessWidget {
  /// 创建一个选区手柄展示组件。
  ///
  /// Creates a [SelectionHandleWidget].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [color]: 手柄颜色 / Handle fill color.
  /// - [size]: 手柄宽度 / Handle width in logical pixels.
  /// - [lineHeight]: 当前文本行高（决定手柄总高度） / Line height determining handle total height.
  /// - [strokeWidth]: 手柄竖线宽度 / Vertical stem stroke width.
  /// - [radiusRatio]: 手柄圆头半径与宽度之比 / Circular cap radius ratio relative to width.
  /// - [isBase]: 是否为起点手柄 / Whether this is the base handle.
  const SelectionHandleWidget({
    super.key,
    required this.color,
    required this.size,
    required this.lineHeight,
    this.strokeWidth = 2.5,
    this.radiusRatio = 1 / 3,
    required this.isBase,
  });

  /// 手柄颜色 / Handle color.
  final Color color;

  /// 手柄宽度 / Handle width.
  final double size;

  /// 对应行高 / Text line height.
  final double lineHeight;

  /// 手柄竖线宽度 / Vertical stem stroke width.
  final double strokeWidth;

  /// 手柄圆头半径与宽度之比 / Circular cap radius ratio relative to width.
  final double radiusRatio;

  /// 是否为起点手柄 / Whether this is the base handle.
  final bool isBase;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, lineHeight),
      painter: SelectionHandlePainter(
        color: color,
        isBase: isBase,
        strokeWidth: strokeWidth,
        radiusRatio: radiusRatio,
      ),
    );
  }
}
