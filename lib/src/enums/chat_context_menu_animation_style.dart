/// 上下文菜单内置的弹出与关闭过渡动画样式。
///
/// Built-in entrance and exit transition animation styles for the context menu.
enum ChatContextMenuAnimationStyle {
  /// 默认缩放淡入动画（`Curves.fastOutSlowIn`，默认时长 150ms）。
  ///
  /// Default scale-and-fade transition (`Curves.fastOutSlowIn`, default duration 150ms).
  scaleFade,

  /// iOS Cupertino 操作菜单弹性缩放动画（从箭头指向锚点处弹出并带轻微回弹，默认时长 335ms）。
  ///
  /// iOS Cupertino action-sheet spring transition (scales out from the arrow edge with subtle overshoot, default duration 335ms).
  cupertinoSheet,

  /// 无过渡动画（立即显示与关闭，默认时长 0ms）。
  ///
  /// No transition animation (appears and dismisses immediately, default duration 0ms).
  none;

  /// 解析当前动画样式对应的默认过渡时长。
  ///
  /// Resolves the effective transition duration for this animation style.
  ///
  /// **参数 / Parameters:**
  /// - [override]: 可选的自定义时长，非空时优先使用 / Optional custom duration that overrides the style default.
  ///
  /// **返回值 / Returns:**
  /// - 生效的动画时长 / The resolved transition [Duration].
  Duration resolveDuration(Duration? override) {
    if (override != null) return override;
    return switch (this) {
      ChatContextMenuAnimationStyle.scaleFade => const Duration(milliseconds: 150),
      ChatContextMenuAnimationStyle.cupertinoSheet => const Duration(milliseconds: 335),
      ChatContextMenuAnimationStyle.none => Duration.zero,
    };
  }
}
