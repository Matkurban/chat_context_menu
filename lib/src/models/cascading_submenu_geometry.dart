import 'package:flutter/widgets.dart';

/// 独立侧边级联二级子面板的定位计算结果模型。
///
/// Immutable geometry calculation result for positioning an independent cascading submenu overlay.
class CascadingSubmenuGeometry {
  /// 创建一个独立级联子面板定位几何结果。
  ///
  /// Creates a [CascadingSubmenuGeometry].
  ///
  /// **参数 / Parameters:**
  /// - [offset]: 子面板在目标 Overlay 坐标系中的左上角坐标 / Top-left offset of the submenu in overlay coordinates.
  /// - [maxHeight]: 可选最大高度约束（当子面板高度超出可用视口时启用滚动） / Optional max-height constraint when the submenu exceeds available viewport height.
  /// - [openedToLeft]: 子面板是否翻转至父面板左侧展开 / Whether the submenu flipped to open on the left side of its parent panel.
  /// - [openedAbove]: 横向栏触发时子面板是否翻转至父面板上方展开 / Whether the submenu flipped to open above a horizontal bar parent panel.
  const CascadingSubmenuGeometry({
    required this.offset,
    this.maxHeight,
    required this.openedToLeft,
    this.openedAbove = false,
  });

  /// 子面板在目标 Overlay 坐标系中的左上角坐标 / Top-left offset of the submenu in overlay coordinates.
  final Offset offset;

  /// 当内容高度超过可用视口时的最大高度约束 / Maximum height constraint when content exceeds available viewport height.
  final double? maxHeight;

  /// 是否在父面板左侧展开 / Whether the submenu opened on the left side of its parent panel.
  final bool openedToLeft;

  /// 横向栏触发时是否在父面板上方展开 / Whether the submenu opened above a horizontal bar parent panel.
  final bool openedAbove;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CascadingSubmenuGeometry &&
        other.offset == offset &&
        other.maxHeight == maxHeight &&
        other.openedToLeft == openedToLeft &&
        other.openedAbove == openedAbove;
  }

  @override
  int get hashCode => Object.hash(offset, maxHeight, openedToLeft, openedAbove);
}
