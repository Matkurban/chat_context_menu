import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:flutter/widgets.dart';

/// 单个 `ChatContextMenu` 的可选编程控制器（列表场景推荐优先使用 `ChatContextMenuGroupController` 以避免为每个列表项分配控制器）。
///
/// Optional programmatic controller for a single `ChatContextMenu` (for large lists, prefer `ChatContextMenuGroupController` to avoid per-item allocations).
class ChatContextMenuController extends ChangeNotifier {
  /// 当前绑定的菜单客户端实例。
  ///
  /// Currently attached menu client instance.
  ChatContextMenuActiveClient? _client;

  /// 当前绑定的菜单是否处于打开状态。
  ///
  /// Whether the attached menu is currently open.
  bool _isOpen = false;

  /// 标记当前控制器是否已销毁，避免在销毁后触发 `notifyListeners()` 异常。
  ///
  /// Tracks whether this controller has been disposed to prevent post-dispose notifications.
  bool _isDisposed = false;

  /// 当前绑定的菜单是否处于打开状态。
  ///
  /// Whether the attached context menu is currently open.
  bool get isOpen => _isOpen;

  /// 当前是否已挂载到某个 `ChatContextMenu` 实例。
  ///
  /// Whether this controller is currently attached to a mounted `ChatContextMenu`.
  bool get isAttached => _client != null;

  /// 内部绑定客户端实例。
  ///
  /// Attaches an active menu client to this controller.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 要绑定的菜单客户端 / The menu client to attach.
  void attach(ChatContextMenuActiveClient client) {
    if (_isDisposed) return;
    _client = client;
    _setOpen(client.isActive);
  }

  /// 内部解绑客户端实例。
  ///
  /// Detaches the specified client if it is currently attached.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 要解绑的菜单客户端 / The menu client to detach.
  /// - [notify]: 状态变化时是否通知监听者（在 `State.dispose` 期间传 `false` 避免销毁顺序冲突） / Whether to notify listeners if state changes (pass `false` during `State.dispose`).
  void detach(ChatContextMenuActiveClient client, {bool notify = true}) {
    if (!identical(_client, client)) return;
    _client = null;
    _setOpen(false, notify: notify);
  }

  /// 内部同步打开状态并通知监听者。
  ///
  /// Updates the open state and notifies listeners when changed.
  ///
  /// **参数 / Parameters:**
  /// - [open]: 最新的打开状态 / Latest open state.
  void notifyOpenChanged(bool open) {
    _setOpen(open);
  }

  /// 以编程方式打开绑定的上下文菜单。
  ///
  /// Programmatically opens the attached context menu.
  ///
  /// **参数 / Parameters:**
  /// - [pointerGlobalPosition]: 可选的全局指针坐标（用于 pointer 定位模式） / Optional global pointer position for pointer mode.
  ///
  /// **返回值 / Returns:**
  /// - 成功打开返回 `true`，未挂载或无法打开返回 `false` / `true` if opened, otherwise `false`.
  bool show({Offset? pointerGlobalPosition}) {
    if (_isDisposed) return false;
    final ChatContextMenuActiveClient? client = _client;
    if (client == null) return false;
    return client.show(pointerGlobalPosition: pointerGlobalPosition);
  }

  /// 以编程方式关闭绑定的上下文菜单。
  ///
  /// Programmatically dismisses the attached context menu.
  ///
  /// **参数 / Parameters:**
  /// - [result]: 可选的关闭回传值 / Optional result passed to `onClose`.
  void hide({Object? result}) {
    if (_isDisposed) return;
    _client?.dismiss(result: result);
  }

  /// 切换菜单的打开与关闭状态。
  ///
  /// Toggles the menu between open and closed states.
  ///
  /// **参数 / Parameters:**
  /// - [pointerGlobalPosition]: 打开时可选的全局指针坐标 / Optional global pointer position when opening.
  void toggle({Offset? pointerGlobalPosition}) {
    if (_isDisposed) return;
    if (_isOpen) {
      hide();
    } else {
      show(pointerGlobalPosition: pointerGlobalPosition);
    }
  }

  /// 更新内部打开状态并在允许时安全通知监听者。
  ///
  /// Updates [_isOpen] and safely notifies listeners when [notify] is `true` and the controller is not disposed.
  ///
  /// **参数 / Parameters:**
  /// - [value]: 新的打开状态 / New open state value.
  /// - [notify]: 是否调用 `notifyListeners()` / Whether to call `notifyListeners()`.
  void _setOpen(bool value, {bool notify = true}) {
    if (_isOpen == value) return;
    _isOpen = value;
    if (notify && !_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _client = null;
    _isOpen = false;
    super.dispose();
  }
}
