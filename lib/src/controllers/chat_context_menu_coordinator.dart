import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';

/// 全局唯一激活菜单与文本选区互斥协调器。
///
/// Global singleton coordinator ensuring at most one context menu or text selection stays active at a time when mutual exclusion is enabled.
class ChatContextMenuCoordinator {
  /// 私有构造函数，防止外部重复实例化。
  ///
  /// Private constructor enforcing singleton usage.
  ChatContextMenuCoordinator._();

  /// 全局唯一协调器单例。
  ///
  /// Shared global coordinator instance.
  static final ChatContextMenuCoordinator instance = ChatContextMenuCoordinator._();

  /// 当前全局激活的菜单或选区客户端实例。
  ///
  /// Currently active global menu or selection client instance.
  ChatContextMenuActiveClient? _activeClient;

  /// 当前处于激活状态的全局客户端，若无则为 `null`。
  ///
  /// Currently active global client, or `null` if none is open.
  ChatContextMenuActiveClient? get activeClient => _activeClient;

  /// 声明 [client] 为当前唯一激活客户端，并自动关闭之前的其他激活客户端。
  ///
  /// Claims active ownership for [client], dismissing any previously active client first.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 即将激活的新客户端 / The client becoming active.
  /// - [closeOthers]: 是否关闭先前激活的其他客户端，默认 `true` / Whether to dismiss the previously active client, defaults to `true`.
  void activate(ChatContextMenuActiveClient client, {bool closeOthers = true}) {
    final ChatContextMenuActiveClient? previous = _activeClient;
    if (closeOthers && previous != null && !identical(previous, client)) {
      _activeClient = null;
      previous.dismiss();
    }
    _activeClient = client;
  }

  /// 当 [client] 关闭或销毁时注销其激活登记。
  ///
  /// Releases active registration when [client] closes or disposes.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 已关闭的客户端 / The client being deactivated.
  void deactivate(ChatContextMenuActiveClient client) {
    if (identical(_activeClient, client)) {
      _activeClient = null;
    }
  }

  /// 关闭当前全局激活中的任意菜单或文本选区。
  ///
  /// Dismisses whichever menu or text selection is currently active globally.
  ///
  /// **参数 / Parameters:**
  /// - [result]: 可选的关闭回传值 / Optional dismiss result.
  void dismissActive({Object? result}) {
    final ChatContextMenuActiveClient? current = _activeClient;
    if (current == null) return;
    _activeClient = null;
    current.dismiss(result: result);
  }
}
