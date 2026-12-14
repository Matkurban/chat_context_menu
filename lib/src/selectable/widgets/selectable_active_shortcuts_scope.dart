import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 可选择文本处于激活态时按需挂载的桌面快捷键与焦点作用域组件，支持 `Cmd/Ctrl+C` 复制、`Cmd/Ctrl+A` 全选与 `Escape` 退出选区。
///
/// On-demand keyboard shortcut and focus scope mounted only while `ChatSelectableText` is active, supporting `Cmd/Ctrl+C` copy, `Cmd/Ctrl+A` select all, and `Escape` dismiss.
class SelectableActiveShortcutsScope extends StatelessWidget {
  /// 创建一个激活态快捷键与焦点作用域组件。
  ///
  /// Creates a [SelectableActiveShortcutsScope].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [focusNode]: 当前激活文本持有的焦点节点 / Focus node bound to the active selectable text.
  /// - [onCopy]: 按下 `Cmd/Ctrl+C` 时的复制回调 / Callback invoked on `Cmd/Ctrl+C`.
  /// - [onSelectAll]: 按下 `Cmd/Ctrl+A` 时的全选回调 / Callback invoked on `Cmd/Ctrl+A`.
  /// - [onDismiss]: 按下 `Escape` 时的关闭回调 / Callback invoked on `Escape`.
  /// - [child]: 被包裹的激活态文本子组件 / Active selectable text child widget.
  const SelectableActiveShortcutsScope({
    super.key,
    required this.focusNode,
    required this.onCopy,
    required this.onSelectAll,
    required this.onDismiss,
    required this.child,
  });

  /// 激活态焦点节点。
  ///
  /// Focus node owned by the active selectable text.
  final FocusNode focusNode;

  /// 复制快捷键回调。
  ///
  /// Callback triggered on copy shortcut.
  final VoidCallback onCopy;

  /// 全选快捷键回调。
  ///
  /// Callback triggered on select-all shortcut.
  final VoidCallback onSelectAll;

  /// 关闭选区快捷键回调。
  ///
  /// Callback triggered on dismiss (`Escape`) shortcut.
  final VoidCallback onDismiss;

  /// 被包裹的子组件。
  ///
  /// Wrapped child widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyC, meta: true): CopySelectionTextIntent.copy,
        SingleActivator(LogicalKeyboardKey.keyC, control: true): CopySelectionTextIntent.copy,
        SingleActivator(LogicalKeyboardKey.keyA, meta: true): SelectAllTextIntent(
          SelectionChangedCause.keyboard,
        ),
        SingleActivator(LogicalKeyboardKey.keyA, control: true): SelectAllTextIntent(
          SelectionChangedCause.keyboard,
        ),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
            onInvoke: (CopySelectionTextIntent _) {
              onCopy();
              return null;
            },
          ),
          SelectAllTextIntent: CallbackAction<SelectAllTextIntent>(
            onInvoke: (SelectAllTextIntent _) {
              onSelectAll();
              return null;
            },
          ),
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (DismissIntent _) {
              onDismiss();
              return null;
            },
          ),
        },
        child: Focus(focusNode: focusNode, autofocus: true, child: child),
      ),
    );
  }
}
