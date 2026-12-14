import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// 单个 `ChatSelectableText` 的可选编程控制器（列表场景推荐优先使用 `ChatContextMenuGroupController` 以避免为每个气泡分配控制器）。
///
/// Optional programmatic controller for a single `ChatSelectableText` (for large lists, prefer `ChatContextMenuGroupController` to avoid per-item allocations).
class ChatSelectableTextController extends ChangeNotifier {
  /// 当前绑定的可选择文本客户端实例。
  ///
  /// Currently attached selectable text client instance.
  ChatContextMenuActiveClient? _client;

  /// 当前文本选区范围。
  ///
  /// Current text selection range.
  TextSelection _selection = const TextSelection.collapsed(offset: -1);

  /// 当前选中的纯文本内容。
  ///
  /// Currently selected plain text.
  String _selectedText = '';

  /// 当前是否处于选区激活态。
  ///
  /// Whether selection mode is currently active.
  bool _isActive = false;

  /// 标记当前控制器是否已销毁，避免在销毁后触发 `notifyListeners()` 异常。
  ///
  /// Tracks whether this controller has been disposed to prevent post-dispose notifications.
  bool _isDisposed = false;

  /// 当前是否处于选区激活状态。
  ///
  /// Whether selection mode is currently active.
  bool get isActive => _isActive;

  /// 当前选区范围。
  ///
  /// Current text selection range.
  TextSelection get selection => _selection;

  /// 当前选中的纯文本内容。
  ///
  /// Currently selected plain text.
  String get selectedText => _selectedText;

  /// 当前是否已挂载到某个 `ChatSelectableText` 实例。
  ///
  /// Whether this controller is currently attached to a mounted `ChatSelectableText`.
  bool get isAttached => _client != null;

  /// 内部绑定客户端实例。
  ///
  /// Attaches a selectable text client to this controller.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 要绑定的客户端实例 / The client to attach.
  void attach(ChatContextMenuActiveClient client) {
    if (_isDisposed) return;
    _client = client;
  }

  /// 内部解绑客户端实例。
  ///
  /// Detaches the specified client if it is currently attached.
  ///
  /// **参数 / Parameters:**
  /// - [client]: 要解绑的客户端实例 / The client to detach.
  /// - [notify]: 状态变化时是否通知监听者（在 `State.dispose` 期间传 `false` 避免销毁顺序冲突） / Whether to notify listeners if state changes (pass `false` during `State.dispose`).
  void detach(ChatContextMenuActiveClient client, {bool notify = true}) {
    if (!identical(_client, client)) return;
    _client = null;
    notifySelectionStateChanged(
      isActive: false,
      selection: const TextSelection.collapsed(offset: -1),
      selectedText: '',
      notify: notify,
    );
  }

  /// 内部同步选区与激活状态并通知监听者。
  ///
  /// Synchronizes active state, selection range, and selected text, notifying listeners on change.
  ///
  /// **参数 / Parameters:**
  /// - [isActive]: 最新激活状态 / Latest active state.
  /// - [selection]: 最新选区范围 / Latest selection range.
  /// - [selectedText]: 最新选中的纯文本 / Latest selected plain text.
  /// - [notify]: 是否通知监听者 / Whether to notify listeners.
  void notifySelectionStateChanged({
    required bool isActive,
    required TextSelection selection,
    required String selectedText,
    bool notify = true,
  }) {
    if (_isActive == isActive && _selection == selection && _selectedText == selectedText) {
      return;
    }
    _isActive = isActive;
    _selection = selection;
    _selectedText = selectedText;
    if (notify && !_isDisposed) {
      if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_isDisposed) notifyListeners();
        });
      } else {
        notifyListeners();
      }
    }
  }

  /// 编程方式全选当前文本并弹出选区菜单。
  ///
  /// Programmatically selects all text and opens the selection menu.
  ///
  /// **返回值 / Returns:**
  /// - 成功全选返回 `true`，否则返回 `false` / `true` if all text was selected, otherwise `false`.
  bool selectAll() {
    if (_isDisposed) return false;
    final ChatContextMenuActiveClient? client = _client;
    if (client == null) return false;
    return client.selectAll();
  }

  /// 编程方式清除当前选区并关闭菜单。
  ///
  /// Programmatically clears the current selection and dismisses the menu.
  void clearSelection() {
    if (_isDisposed) return;
    _client?.clearSelection();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _client = null;
    _isActive = false;
    _selection = const TextSelection.collapsed(offset: -1);
    _selectedText = '';
    super.dispose();
  }
}
