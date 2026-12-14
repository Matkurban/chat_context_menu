/// 菜单触发器与子组件（如 Button）之间的命中测试与手势竞技场优先级策略。
///
/// Hit-test and gesture arena priority policy between the menu trigger and interactive child widgets (such as buttons).
enum ChatContextMenuChildHitBehavior {
  /// 菜单触发器优先入场（默认）：包裹自带手势的 Button 时，菜单已启用的触发手势优先于子组件同类型手势胜出并自动取消子组件误触；未启用的手势（如默认未启用单击）自动放行给子按钮正常响应。若内部存在嵌套的菜单触发器，外层自动让位给最内层菜单。
  ///
  /// Menu trigger enters the arena first (default): when wrapping a button with built-in gestures, enabled menu trigger gestures win over identical child gestures and cleanly cancel child misfires, while disabled menu gestures (e.g. single tap by default) pass through to the child button normally. Automatically yields to innermost nested menu triggers.
  menuFirst,

  /// 子组件优先入场：子组件（例如气泡内绑定了专属长按事件的特殊子按钮）先进入手势竞技场，仅当子组件未消费该手势时才由外层菜单触发。
  ///
  /// Child enters the arena first: interactive descendants (e.g. an inner button with its own custom long-press handler) enter the gesture arena before the menu trigger, so the outer menu only triggers when the child does not claim the gesture.
  childFirst,
}
