import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:flutter/widgets.dart';

/// Cupertino 弹性操作菜单的缩放原点解析器：将缩放原点精确贴在角标指向锚点的边缘位置。
///
/// Scale-origin resolver for the Cupertino sheet transition, anchoring scale at the menu edge where the arrow points toward the anchor.
abstract final class SheetScaleAlignmentResolver {
  /// 根据菜单轴向、角标方向、角标偏移和菜单尺寸计算缩放对齐原点。
  ///
  /// Computes the scale [Alignment] on the arrow edge pointing at the anchor.
  ///
  /// **参数 / Parameters:**
  /// - [axis]: 菜单排布方向 / Menu placement axis.
  /// - [vertical]: 纵向布局时的角标方向 / Arrow direction for vertical axis.
  /// - [horizontal]: 横向布局时的角标方向 / Arrow direction for horizontal axis.
  /// - [arrowOffset]: 角标中心偏移量 / Arrow center offset along the edge.
  /// - [menuSize]: 菜单尺寸 / Menu size.
  ///
  /// **返回值 / Returns:**
  /// - 对应的缩放原点 [Alignment] / Resolved scale origin [Alignment].
  static Alignment resolve({
    required Axis axis,
    ArrowVerticalDirection? vertical,
    ArrowHorizontalDirection? horizontal,
    double? arrowOffset,
    Size? menuSize,
  }) {
    switch (axis) {
      case Axis.vertical:
        final double x = _normalizedArrow(arrowOffset, menuSize?.width);
        final double y = vertical == ArrowVerticalDirection.up ? -1.0 : 1.0;
        return Alignment(x, y);
      case Axis.horizontal:
        final double x = horizontal == ArrowHorizontalDirection.left ? -1.0 : 1.0;
        final double y = _normalizedArrow(arrowOffset, menuSize?.height);
        return Alignment(x, y);
    }
  }

  /// 将角标偏移归一化到 `[-1.0, 1.0]` 对齐坐标区间 / Normalizes [arrowOffset] along [extent] to `[-1.0, 1.0]`.
  ///
  /// **参数 / Parameters:**
  /// - [arrowOffset]: 角标中心偏移量 / Arrow center offset.
  /// - [extent]: 对应轴向的菜单总长度 / Total menu extent along the arrow edge.
  ///
  /// **返回值 / Returns:**
  /// - 归一化对齐值 / Normalized alignment coordinate in `[-1.0, 1.0]`.
  static double _normalizedArrow(double? arrowOffset, double? extent) {
    if (arrowOffset == null || extent == null || extent <= 0) {
      return 0.0;
    }
    return ((arrowOffset / extent) * 2 - 1).clamp(-1.0, 1.0);
  }
}
