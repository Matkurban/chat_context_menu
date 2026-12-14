import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:flutter/widgets.dart';

/// 单个 `ChatContextMenu` 的可选编程控制器（列表场景推荐优先使用 `ChatContextMenuGroupController` 以避免为每个列表项分配控制器）。
///
/// Optional programmatic controller for a single `ChatContextMenu` (for large lists, prefer `ChatContextMenuGroupController` to avoid per-item allocations).
class ChatContextMenuController extends ChangeNotifier {
  ChatContextMenuActiveClient? _client;
  bool _isOpen = false;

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
    _client = client;
    _setOpen(client.isActive);
  }

  /// 内部解绑客户端实例。
  ///
  /// Detaches the specified client if it is currently attached.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 要解绑的菜单客户端 / The menu client to detach.
  void detach(ChatContextMenuActiveClient client) {
    if (!identical(_client, client)) return;
    _client = null;
    _setOpen(false);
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
    _client?.dismiss(result: result);
  }

  /// 切换菜单的打开与关闭状态。
  ///
  /// Toggles the menu between open and closed states.
  ///
  /// **参数 / Parameters:**
  /// - [pointerGlobalPosition]: 打开时可选的全局指针坐标 / Optional global pointer position when opening.
  void toggle({Offset? pointerGlobalPosition}) {
    if (_isOpen) {
      hide();
    } else {
      show(pointerGlobalPosition: pointerGlobalPosition);
    }
  }

  void _setOpen(bool value) {
    if (_isOpen == value) return;
    _isOpen = value;
    notifyListeners();
  }
}
