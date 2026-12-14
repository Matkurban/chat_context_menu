/// 上下文菜单相对锚点或指针坐标的定位模式。
///
/// Positioning mode of the context menu relative to the anchor widget or pointer location.
enum ChatContextMenuPositionMode {
  /// 组件外部定位模式（默认）：优先基于锚点组件（或选中文本）外边界的上下/左右可用空间自动定位，仅当外部完全放不下时才回退至指针位置。
  ///
  /// Outside-anchor positioning mode (default): positions the menu around the outer bounds of the anchor widget (or text selection), falling back to pointer coordinates only when outside space is insufficient.
  outside,

  /// 指针跟随定位模式：直接以鼠标右键或手指按压的精确坐标作为锚点进行定位，适合大面积消息气泡或画布区域。
  ///
  /// Pointer positioning mode: anchors the menu directly at the exact click/press coordinate, ideal for large chat bubbles or canvas regions.
  pointer,
}
