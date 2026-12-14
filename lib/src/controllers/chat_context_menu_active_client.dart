import 'dart:ui';

/// 菜单与可选择文本向协调器及分组控制器注册的统一激活客户端协议。
///
/// Unified active-client contract implemented by both `ChatContextMenu` and `ChatSelectableText` for coordinator and group controller orchestration.
abstract interface class ChatContextMenuActiveClient {
  /// 当前客户端是否处于激活/展开状态。
  ///
  /// Whether this client is currently active or showing a menu.
  bool get isActive;

  /// 当前已选中的纯文本（非可选择文本客户端返回空字符串）。
  ///
  /// Currently selected plain text (empty string for non-selectable menu clients).
  String get selectedText;

  /// 编程方式触发打开菜单或激活选区。
  ///
  /// Programmatically opens the menu or activates selection.
  ///
  /// **参数 / Parameters:**
  /// - [pointerGlobalPosition]: 可选的全局触发坐标 / Optional global pointer coordinate.
  ///
  /// **返回值 / Returns:**
  /// - 成功触发打开返回 `true`，否则返回 `false` / `true` if opened successfully, otherwise `false`.
  bool show({Offset? pointerGlobalPosition});

  /// 编程方式关闭当前菜单或清除当前选区。
  ///
  /// Programmatically dismisses the active menu or clears selection.
  ///
  /// **参数 / Parameters:**
  /// - [result]: 可选的路由关闭回传值 / Optional result value returned when dismissing a route menu.
  void dismiss({Object? result});

  /// 编程方式全选文本（仅对可选择文本客户端生效）。
  ///
  /// Programmatically selects all text (applicable to selectable text clients).
  ///
  /// **返回值 / Returns:**
  /// - 成功全选返回 `true`，不支持或空文本返回 `false` / `true` if selection succeeded, otherwise `false`.
  bool selectAll();

  /// 编程方式清除选区并关闭关联菜单。
  ///
  /// Programmatically clears the active selection and dismisses its menu.
  void clearSelection();
}
