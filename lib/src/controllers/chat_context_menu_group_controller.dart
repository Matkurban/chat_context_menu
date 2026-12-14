import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// 聊天列表页面级单实例分组调度控制器，通过轻量业务 `tag`（如 `message.id`）统一控制万级列表中的所有菜单与可选择文本，内存恒定为 `O(当前屏幕可见挂载数)`。
///
/// Page-level single-instance group controller that orchestrates all context menus and selectable texts in a large chat list via lightweight business tags (such as `message.id`), maintaining strictly `O(visible mounted items)` memory.
class ChatContextMenuGroupController extends ChangeNotifier {
  /// 当前视口内已挂载的业务 `tag` 到客户端实例的映射表。
  ///
  /// Map of currently mounted business tags to their active client instances.
  final Map<Object, ChatContextMenuActiveClient> _clients = <Object, ChatContextMenuActiveClient>{};

  /// 当前处于激活状态的业务 `tag`。
  ///
  /// Business tag of the currently active menu or selectable text, if any.
  Object? _activeTag;

  /// 标记当前控制器是否已销毁，避免在销毁后触发 `notifyListeners()` 异常。
  ///
  /// Tracks whether this controller has been disposed to prevent post-dispose notifications.
  bool _isDisposed = false;

  /// 当前已挂载并登记到本控制器的可见项数量（随列表滚动自动回收，绝不泄漏）。
  ///
  /// Number of currently mounted items registered with this controller (automatically reclaimed on scroll).
  int get mountedTagCount => _clients.length;

  /// 当前处于激活/打开状态的列表项 `tag`，若无激活项则为 `null`。
  ///
  /// The `tag` of the currently active/open item, or `null` when none is active.
  Object? get activeTag => _activeTag;

  /// 判断指定 [tag] 对应的组件当前是否在视口内处于挂载状态。
  ///
  /// Returns whether the item associated with [tag] is currently mounted.
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项唯一标识 / Unique business tag of the list item.
  ///
  /// **返回值 / Returns:**
  /// - 已挂载返回 `true`，否则返回 `false` / `true` if mounted, otherwise `false`.
  bool isMounted(Object tag) => _clients.containsKey(tag);

  /// 内部登记当前已挂载的客户端。
  ///
  /// Registers a mounted client under [tag].
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项唯一标识 / Unique business tag.
  /// - [client]: 已挂载的客户端实例 / Mounted client instance.
  void attach(Object tag, ChatContextMenuActiveClient client) {
    if (_isDisposed) return;
    _clients[tag] = client;
    if (client.isActive && _activeTag != tag) {
      _activeTag = tag;
      notifyListeners();
    }
  }

  /// 内部注销即将销毁或切换 `tag` 的客户端。
  ///
  /// Unregisters [client] for [tag] if it is still the registered instance.
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项唯一标识 / Unique business tag.
  /// - [client]: 要注销的客户端实例 / Client instance being detached.
  /// - [notify]: 状态变化时是否通知监听者（在 `State.dispose` 期间传 `false` 避免销毁顺序冲突） / Whether to notify listeners if state changes (pass `false` during `State.dispose`).
  void detach(Object tag, ChatContextMenuActiveClient client, {bool notify = true}) {
    if (!identical(_clients[tag], client)) return;
    _clients.remove(tag);
    if (_activeTag == tag) {
      _activeTag = null;
      if (notify && !_isDisposed) {
        notifyListeners();
      }
    }
  }

  /// 内部通知指定 [tag] 的激活状态发生变化。
  ///
  /// Updates [activeTag] when the item for [tag] opens or closes.
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项唯一标识 / Unique business tag.
  /// - [isActive]: 最新激活状态 / Latest active state.
  /// - [notify]: 是否通知监听者（在 `deactivate`/`dispose` 锁树期传 `false`） / Whether to notify listeners (pass `false` during `deactivate`/`dispose`).
  void notifyActiveStateChanged(Object tag, bool isActive, {bool notify = true}) {
    if (_isDisposed) return;
    bool changed = false;
    if (isActive) {
      if (_activeTag != tag) {
        _activeTag = tag;
        changed = true;
      }
    } else if (_activeTag == tag) {
      _activeTag = null;
      changed = true;
    }
    if (changed && notify) {
      if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_isDisposed) notifyListeners();
        });
      } else {
        notifyListeners();
      }
    }
  }

  /// 打开指定 [tag] 对应的已挂载消息菜单。
  ///
  /// Opens the context menu of the currently mounted item matching [tag].
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项绑定的唯一业务标识（如消息 ID） / Unique business identifier bound to the list item (e.g. message ID).
  /// - [pointerGlobalPosition]: 可选的全局触发坐标（用于 pointer 定位模式） / Optional global trigger coordinate for pointer positioning mode.
  ///
  /// **返回值 / Returns:**
  /// - 若目标项当前在视口内已挂载并成功触发打开则返回 `true`，否则返回 `false` / `true` if the target item is currently mounted and opened, otherwise `false`.
  bool showMenu(Object tag, {Offset? pointerGlobalPosition}) {
    if (_isDisposed) return false;
    final ChatContextMenuActiveClient? client = _clients[tag];
    if (client == null) return false;
    return client.show(pointerGlobalPosition: pointerGlobalPosition);
  }

  /// 选中指定 [tag] 对应的已挂载可选择文本的全部内容。
  ///
  /// Selects all text of the currently mounted `ChatSelectableText` matching [tag].
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项绑定的唯一业务标识 / Unique business identifier bound to the list item.
  ///
  /// **返回值 / Returns:**
  /// - 成功全选返回 `true`，目标未挂载或不支持返回 `false` / `true` if all text was selected, otherwise `false`.
  bool selectAll(Object tag) {
    if (_isDisposed) return false;
    final ChatContextMenuActiveClient? client = _clients[tag];
    if (client == null) return false;
    return client.selectAll();
  }

  /// 清除指定 [tag] 对应的已挂载可选择文本的选区。
  ///
  /// Clears the active selection of the mounted item matching [tag].
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项绑定的唯一业务标识 / Unique business identifier bound to the list item.
  void clearSelection(Object tag) {
    if (_isDisposed) return;
    _clients[tag]?.clearSelection();
  }

  /// 读取指定 [tag] 当前已选中的纯文本内容。
  ///
  /// Returns the currently selected plain text for [tag], or an empty string if unmounted or collapsed.
  ///
  /// **参数 / Parameters:**
  /// - [tag]: 列表项绑定的唯一业务标识 / Unique business identifier bound to the list item.
  ///
  /// **返回值 / Returns:**
  /// - 已选中的纯文本 / Selected plain text.
  String selectedTextOf(Object tag) {
    if (_isDisposed) return '';
    return _clients[tag]?.selectedText ?? '';
  }

  /// 关闭当前分组内正处于激活状态的任意菜单或选区。
  ///
  /// Dismisses whichever item in this group is currently active.
  ///
  /// **参数 / Parameters:**
  /// - [result]: 可选的关闭回传值 / Optional dismiss result.
  void hideActive({Object? result}) {
    if (_isDisposed) return;
    final Object? tag = _activeTag;
    if (tag == null) return;
    _clients[tag]?.dismiss(result: result);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _clients.clear();
    _activeTag = null;
    super.dispose();
  }
}
