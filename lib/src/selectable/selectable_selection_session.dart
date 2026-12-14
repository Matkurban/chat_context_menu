import 'dart:math';

import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_coordinator.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/selectable/chat_selectable_text.dart';
import 'package:chat_context_menu/src/selectable/selectable_overlay_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_scroll_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_selection_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// `ChatSelectableText` 的选区状态机与交互处理器：负责选区激活、选词/选段、鼠标划选、手柄拖拽更新以及默认 `Copy`/`Select All` 操作项解析。
///
/// Selection state machine and interaction handler for `ChatSelectableText`, managing activation, word/paragraph selection, mouse drag selection, handle drag updates, and default `Copy`/`Select All` action resolution.
class SelectableSelectionSession {
  /// 创建一个可选择文本选区状态机实例。
  ///
  /// Creates a [SelectableSelectionSession].
  ///
  /// **参数 / Parameters:**
  /// - [client]: 关联的活动客户端（用于全局互斥协调） / Associated [ChatContextMenuActiveClient] for global mutual exclusion.
  /// - [engine]: 文本排版引擎 / Active [SelectableTextLayoutEngine].
  /// - [getWidget]: 获取宿主 [ChatSelectableText] 配置 / Returns the current [ChatSelectableText] widget.
  /// - [getContext]: 获取宿主 [BuildContext] / Returns the host [BuildContext].
  /// - [isMounted]: 判断宿主是否仍挂载 / Returns whether the host state is mounted.
  /// - [isActive]: 判断当前是否处于激活态 / Returns whether selection mode is active.
  /// - [setActive]: 设置宿主激活态标记 / Updates the host active flag.
  /// - [ensureLayerLink]: 按需分配并返回 [LayerLink] / Lazily creates and returns the active [LayerLink].
  /// - [ensureOverlay]: 按需获取浮层协调器 / Lazily creates and returns [SelectableOverlayCoordinator].
  /// - [maybeOverlay]: 读取已创建的浮层协调器（不主动分配） / Returns the existing [SelectableOverlayCoordinator] if allocated.
  /// - [ensureScroll]: 按需获取滚动协调器 / Lazily creates and returns [SelectableScrollCoordinator].
  /// - [maybeScroll]: 读取已创建的滚动协调器（不主动分配） / Returns the existing [SelectableScrollCoordinator] if allocated.
  /// - [syncEngineConfig]: 同步文本配置至排版引擎 / Syncs widget typography config into [engine].
  /// - [ensureLayout]: 按最新宽度触发排版 / Ensures [engine] is laid out for the current box width.
  /// - [getTextGlobalOffset]: 获取文本全局左上角坐标 / Returns the text widget's global origin.
  /// - [requestRebuild]: 请求宿主重建 UI / Requests a host `setState`.
  /// - [notifyControllers]: 同步选区状态至外部控制器 / Synchronizes selection state with attached controllers.
  /// - [onDeactivate]: 退出激活态的回调 / Callback invoked to exit active selection mode.
  /// - [onHideMenu]: 带动画关闭菜单的回调 / Callback invoked to dismiss the menu with animation.
  /// - [onSelectAll]: 触发全选的回调 / Callback invoked to select all text.
  SelectableSelectionSession({
    required this.client,
    required this.engine,
    required this.getWidget,
    required this.getContext,
    required this.isMounted,
    required this.isActive,
    required this.setActive,
    required this.ensureLayerLink,
    required this.ensureOverlay,
    required this.maybeOverlay,
    required this.ensureScroll,
    required this.maybeScroll,
    required this.syncEngineConfig,
    required this.ensureLayout,
    required this.getTextGlobalOffset,
    required this.requestRebuild,
    required this.notifyControllers,
    required this.onDeactivate,
    required this.onHideMenu,
    required this.onSelectAll,
  });

  /// 全局互斥客户端引用 / Client registered with [ChatContextMenuCoordinator].
  final ChatContextMenuActiveClient client;

  /// 文本排版引擎 / Active text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 获取宿主组件配置 / Returns the current [ChatSelectableText] widget.
  final ChatSelectableText Function() getWidget;

  /// 获取宿主上下文 / Returns the host [BuildContext].
  final BuildContext Function() getContext;

  /// 检查宿主挂载状态 / Returns whether the host state is mounted.
  final bool Function() isMounted;

  /// 检查选区激活状态 / Returns whether selection mode is active.
  final bool Function() isActive;

  /// 更新宿主激活态 / Sets the host active flag.
  final ValueChanged<bool> setActive;

  /// 按需获取 [LayerLink] / Lazily ensures an active [LayerLink].
  final LayerLink Function() ensureLayerLink;

  /// 按需获取浮层协调器 / Lazily ensures [SelectableOverlayCoordinator].
  final SelectableOverlayCoordinator Function() ensureOverlay;

  /// 读取已有浮层协调器 / Returns the existing [SelectableOverlayCoordinator] if allocated.
  final SelectableOverlayCoordinator? Function() maybeOverlay;

  /// 按需获取滚动协调器 / Lazily ensures [SelectableScrollCoordinator].
  final SelectableScrollCoordinator Function() ensureScroll;

  /// 读取已有滚动协调器 / Returns the existing [SelectableScrollCoordinator] if allocated.
  final SelectableScrollCoordinator? Function() maybeScroll;

  /// 同步排版配置 / Syncs widget config into [engine].
  final bool Function() syncEngineConfig;

  /// 触发当前宽度排版 / Lays out [engine] for the current box width.
  final bool Function() ensureLayout;

  /// 获取文本全局左上角坐标 / Returns the text widget's global origin.
  final Offset Function() getTextGlobalOffset;

  /// 请求宿主重建 / Triggers a host rebuild.
  final VoidCallback requestRebuild;

  /// 通知绑定的控制器 / Synchronizes state with controllers.
  final VoidCallback notifyControllers;

  /// 退出选区回调 / Callback to deactivate selection.
  final VoidCallback onDeactivate;

  /// 带动画关闭菜单回调 / Callback to dismiss menu with animation.
  final VoidCallback onHideMenu;

  /// 全选回调 / Callback to select all text.
  final bool Function() onSelectAll;

  /// 当前选区范围 / Current text selection range.
  TextSelection _selection = const TextSelection.collapsed(offset: -1);

  /// 激活或拖拽时的全局指针坐标 / Global pointer coordinate of activation or drag.
  Offset? activationGlobalPosition;

  /// 当前手柄拖拽的全局坐标 / Current global pointer coordinate during a handle drag.
  Offset? _dragGlobalPosition;

  /// 是否正在拖拽起始端手柄 / Whether dragging the base handle.
  bool _isDraggingBase = false;

  /// 是否正在拖拽结束端手柄 / Whether dragging the extent handle.
  bool _isDraggingExtent = false;

  /// 最近一次手柄拖拽是否为起始端手柄 / Whether the latest handle drag targeted the base handle.
  bool _lastDragIsBase = false;

  /// 鼠标划选起始字符偏移量 / Base character offset during mouse drag selection.
  int? _mouseDragBaseOffset;

  /// 当前选区范围 / Current text selection.
  TextSelection get selection => _selection;

  /// 当前选中的纯文本 / Currently selected plain text.
  String get selectedText => engine.extractText(_selection);

  /// 当前手柄拖拽全局坐标 / Current global handle drag coordinate.
  Offset? get dragGlobalPosition => _dragGlobalPosition;

  /// 最近一次手柄拖拽是否为起始端手柄 / Whether the latest drag targeted the base handle.
  bool get lastDragIsBase => _lastDragIsBase;

  /// 文本或依赖变更后重新钳制激活选区 / Re-clamps active selection after text or dependency updates.
  void reconcileAfterChange() {
    ensureLayout();
    final TextSelection clamped = engine.clampSelection(_selection);
    if (clamped.isCollapsed || clamped.start < 0) {
      onDeactivate();
      return;
    }
    _selection = clamped;
    notifyControllers();
    maybeOverlay()?.updateHandles();
    maybeOverlay()?.updateMenu();
  }

  /// 依据局部坐标激活选区 / Activates selection at [localPosition].
  ///
  /// **参数 / Parameters:**
  /// - [localPosition]: 相对文本左上角的局部坐标 / Local pointer position.
  void activateSelection(Offset localPosition) {
    syncEngineConfig();
    if (!ensureLayout() || engine.textLength == 0) return;
    activationGlobalPosition = getTextGlobalOffset() + localPosition;
    final TextSelection target = getWidget().selectionStyle.selectAllOnActivate
        ? engine.selectAllRange()
        : engine.selectWordAt(engine.getPositionForOffset(localPosition));
    if (!target.isCollapsed && target.start >= 0) setActiveSelection(target);
  }

  /// 选中指定局部坐标处的词 / Selects the word at [localPosition].
  ///
  /// **参数 / Parameters:**
  /// - [localPosition]: 相对文本左上角的局部坐标 / Local pointer position.
  void selectWordAt(Offset localPosition) {
    syncEngineConfig();
    if (!ensureLayout() || engine.textLength == 0) return;
    activationGlobalPosition = getTextGlobalOffset() + localPosition;
    final TextSelection word = engine.selectWordAt(engine.getPositionForOffset(localPosition));
    if (!word.isCollapsed && word.start >= 0) setActiveSelection(word);
  }

  /// 选中指定局部坐标处的段落 / Selects the paragraph at [localPosition].
  ///
  /// **参数 / Parameters:**
  /// - [localPosition]: 相对文本左上角的局部坐标 / Local pointer position.
  void selectParagraphAt(Offset localPosition) {
    syncEngineConfig();
    if (!ensureLayout() || engine.textLength == 0) return;
    activationGlobalPosition = getTextGlobalOffset() + localPosition;
    final TextSelection p = engine.selectParagraphAt(engine.getPositionForOffset(localPosition));
    if (!p.isCollapsed && p.start >= 0) setActiveSelection(p);
  }

  /// 激活态下点击或右键重选点击处的词 / Re-selects the word at [localPosition] while active.
  ///
  /// **参数 / Parameters:**
  /// - [localPosition]: 相对文本左上角的局部坐标 / Local pointer position.
  void onTapInSelection(Offset localPosition) {
    if (!isActive()) return;
    syncEngineConfig();
    if (!ensureLayout()) return;
    activationGlobalPosition = getTextGlobalOffset() + localPosition;
    final TextSelection word = engine.selectWordAt(engine.getPositionForOffset(localPosition));
    if (!word.isCollapsed && word.start >= 0) updateSelection(word);
  }

  /// 开始鼠标划选 / Starts desktop mouse drag selection.
  ///
  /// **参数 / Parameters:**
  /// - [details]: 拖拽起始详情 / Drag start details.
  void onMouseDragStart(DragStartDetails details) {
    syncEngineConfig();
    if (!ensureLayout() || engine.textLength == 0) return;
    if (getWidget().selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(client, closeOthers: true);
    }
    activationGlobalPosition = details.globalPosition;
    maybeOverlay()?.removeMenuEntry();
    maybeOverlay()?.removeHandleEntries();
    maybeOverlay()?.removeMagnifierEntry();
    final int offset = engine.getPositionForOffset(details.localPosition).offset;
    _mouseDragBaseOffset = offset;
    ensureLayerLink();
    _selection = TextSelection.collapsed(offset: offset);
    setActive(true);
    requestRebuild();
  }

  /// 更新鼠标划选范围 / Updates desktop mouse drag selection range.
  ///
  /// **参数 / Parameters:**
  /// - [details]: 拖拽更新详情 / Drag update details.
  void onMouseDragUpdate(DragUpdateDetails details) {
    final int? base = _mouseDragBaseOffset;
    if (base == null || !isMounted() || !ensureLayout()) return;
    activationGlobalPosition = details.globalPosition;
    final int extent = engine
        .getPositionForOffset(details.globalPosition - getTextGlobalOffset())
        .offset;
    final TextSelection next = engine.clampSelection(
      TextSelection(baseOffset: min(base, extent), extentOffset: max(base, extent)),
    );
    if (next != _selection) {
      _selection = next;
      requestRebuild();
      notifyControllers();
      final String text = selectedText;
      if (text.isNotEmpty) getWidget().onSelectionChanged?.call(text);
    }
  }

  /// 结束鼠标划选 / Finishes desktop mouse drag selection.
  void finishMouseDrag() {
    if (_mouseDragBaseOffset == null) return;
    _mouseDragBaseOffset = null;
    if (!isMounted() || _selection.isCollapsed || _selection.start < 0) {
      onDeactivate();
      return;
    }
    setActiveSelection(_selection, haptic: false);
  }

  /// 进入激活态并弹出浮层 / Enters active selection mode and presents overlays.
  ///
  /// **参数 / Parameters:**
  /// - [rawSelection]: 目标选区范围 / Target selection range.
  /// - [haptic]: 是否触发触觉反馈 / Whether to trigger haptic feedback.
  void setActiveSelection(TextSelection rawSelection, {bool haptic = true}) {
    if (!isMounted()) return;
    final TextSelection clamped = engine.clampSelection(rawSelection);
    if (clamped.isCollapsed || clamped.start < 0) return;
    if (getWidget().selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(client, closeOthers: true);
    }
    final bool wasActive = isActive();
    final SelectableOverlayCoordinator overlay = ensureOverlay();
    overlay.invalidateSession();
    ensureLayerLink();
    _selection = clamped;
    setActive(true);
    if (!wasActive && haptic && getWidget().selectionStyle.enableHapticFeedback) {
      HapticFeedback.mediumImpact();
    }
    ensureScroll().attach();
    overlay
      ..showBarrier()
      ..showHandles()
      ..showMenu();
    requestRebuild();
    notifyControllers();
    final String text = selectedText;
    if (text.isNotEmpty) getWidget().onSelectionChanged?.call(text);
  }

  /// 更新当前选区并同步浮层 / Updates [_selection] and refreshes overlays.
  ///
  /// **参数 / Parameters:**
  /// - [rawSelection]: 新的选区范围 / New selection range.
  void updateSelection(TextSelection rawSelection) {
    if (!isMounted()) return;
    final TextSelection next = engine.clampSelection(rawSelection);
    if (next == _selection) return;
    _selection = next;
    requestRebuild();
    notifyControllers();
    final String text = selectedText;
    if (text.isNotEmpty) getWidget().onSelectionChanged?.call(text);
    maybeOverlay()?.updateHandles();
    maybeOverlay()?.updateMenu();
  }

  /// 根据手柄拖拽坐标更新选区 / Updates base or extent offset from global drag position.
  ///
  /// **参数 / Parameters:**
  /// - [globalPosition]: 手柄拖拽全局坐标 / Global pointer coordinate.
  /// - [isBase]: 是否为起始端手柄 / Whether dragging the base handle.
  void updateSelectionFromDrag(Offset globalPosition, bool isBase) {
    if (!isMounted() || !ensureLayout()) return;
    final int offset = engine.getPositionForOffset(globalPosition - getTextGlobalOffset()).offset;
    final int anchor = isBase ? _selection.extentOffset : _selection.baseOffset;
    if (offset != anchor) {
      updateSelection(
        TextSelection(baseOffset: min(offset, anchor), extentOffset: max(offset, anchor)),
      );
    }
  }

  /// 手柄开始拖拽时隐藏菜单 / Hides the menu when handle dragging starts.
  ///
  /// **参数 / Parameters:**
  /// - [isBase]: 是否为起始端手柄 / Whether dragging the base handle.
  void onHandleDragStart({required bool isBase}) {
    if (isBase) {
      _isDraggingBase = true;
    } else {
      _isDraggingExtent = true;
    }
    _lastDragIsBase = isBase;
    maybeOverlay()?.removeMenuEntry();
  }

  /// 手柄拖拽移动时更新选区、自动滚动与放大镜 / Updates selection, auto-scroll, and magnifier during drag.
  ///
  /// **参数 / Parameters:**
  /// - [globalPos]: 当前全局拖拽坐标 / Current global drag coordinate.
  /// - [isBase]: 是否为起始端手柄 / Whether dragging the base handle.
  void onHandleDragUpdate(Offset globalPos, {required bool isBase}) {
    if ((isBase && !_isDraggingBase) || (!isBase && !_isDraggingExtent)) return;
    activationGlobalPosition = globalPos;
    _dragGlobalPosition = globalPos;
    _lastDragIsBase = isBase;
    ensureScroll().updateAutoScroll(
      globalPosition: globalPos,
      style: getWidget().selectionStyle,
      isBaseHandle: isBase,
      canContinue: () =>
          isBase ? _selection.baseOffset > 0 : _selection.extentOffset < engine.textLength,
    );
    updateSelectionFromDrag(globalPos, isBase);
    if (getWidget().selectionStyle.enableMagnifier) ensureOverlay().showOrUpdateMagnifier();
  }

  /// 手柄拖拽结束后恢复菜单 / Restores menu and stops auto-scroll when handle drag ends.
  void onHandleDragEnd() {
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    maybeScroll()?.stopAutoScroll();
    maybeOverlay()?.removeMagnifierEntry();
    if (isMounted() && isActive() && !_selection.isCollapsed) ensureOverlay().showMenu();
  }

  /// 解析当前选区菜单操作项列表 / Resolves built-in or dynamic menu actions.
  ///
  /// **返回值 / Returns:**
  /// - 当前选区对应的操作项列表 / Action items for the current selection.
  List<ChatContextMenuAction> resolveMenuActions() {
    final String text = selectedText;
    final ChatSelectableText w = getWidget();
    if (w.actionsBuilder != null) {
      return w.actionsBuilder!(getContext(), text, onHideMenu, onSelectAll);
    }
    final ChatContextMenuSelectionThemeData selectionTheme = ChatContextMenuTheme.resolve(
      getContext(),
    ).selectionTheme;
    return <ChatContextMenuAction>[
      ChatContextMenuAction(
        id: 'copy',
        label: selectionTheme.copyLabel,
        icon: CupertinoIcons.doc_on_doc,
        shortcutLabel: '⌘C',
        onPressed: () {
          if (text.isNotEmpty) Clipboard.setData(ClipboardData(text: text));
        },
      ),
      if (_selection.start > 0 || _selection.end < engine.textLength)
        ChatContextMenuAction(
          id: 'select_all',
          label: selectionTheme.selectAllLabel,
          icon: CupertinoIcons.selection_pin_in_out,
          shortcutLabel: '⌘A',
          autoDismiss: false,
          onPressed: onSelectAll,
        ),
    ];
  }

  /// 重置全部选区与拖拽临时状态 / Resets all selection and transient drag states.
  void resetState() {
    _selection = const TextSelection.collapsed(offset: -1);
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    _mouseDragBaseOffset = null;
  }
}
