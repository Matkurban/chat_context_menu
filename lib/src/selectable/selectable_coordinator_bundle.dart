import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/selectable/chat_selectable_text.dart';
import 'package:chat_context_menu/src/selectable/selectable_gesture_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_overlay_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_scroll_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_selection_session.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:flutter/widgets.dart';

/// 可选择文本的惰性协调器装配容器：统一按需创建与释放选区状态机、浮层、滚动与手势协调器。
///
/// Lazy coordinator bundle for [ChatSelectableText], assembling and disposing session, overlay, scroll, and gesture coordinators on demand.
class SelectableCoordinatorBundle {
  /// 创建惰性协调器装配容器。
  ///
  /// Creates a [SelectableCoordinatorBundle].
  ///
  /// **参数 / Parameters:**
  /// - [vsync]: 动画帧率提供者 / Ticker provider for animations and auto-scroll.
  /// - [client]: 宿主活动客户端 / Host [ChatContextMenuActiveClient].
  /// - [engine]: 文本排版引擎 / Text layout engine.
  /// - [getWidget]: 获取当前组件配置 / Returns the current [ChatSelectableText].
  /// - [getContext]: 获取当前构建上下文 / Returns the current [BuildContext].
  /// - [isMounted]: 判断宿主是否仍挂载 / Returns whether the host state is mounted.
  /// - [isActive]: 判断是否处于选区激活态 / Returns whether selection mode is active.
  /// - [setActive]: 更新激活态标记 / Updates the active flag.
  /// - [syncEngineConfig]: 同步文本排版配置 / Syncs layout configuration into [engine].
  /// - [ensureLayout]: 按当前容器宽度排版 / Ensures [engine] is laid out.
  /// - [getTextGlobalOffset]: 获取文本全局左上角坐标 / Returns the text widget's global origin.
  /// - [requestRebuild]: 触发宿主重建 / Requests a host rebuild.
  /// - [notifyControllers]: 通知外部控制器 / Notifies attached controllers.
  /// - [onDeactivate]: 退出选区模式回调 / Callback to exit selection mode.
  /// - [onHideMenu]: 带退场动画关闭菜单回调 / Callback to dismiss menu with animation.
  /// - [onSelectAll]: 全选回调 / Callback to select all text.
  SelectableCoordinatorBundle({
    required this.vsync,
    required this.client,
    required this.engine,
    required this.getWidget,
    required this.getContext,
    required this.isMounted,
    required this.isActive,
    required this.setActive,
    required this.syncEngineConfig,
    required this.ensureLayout,
    required this.getTextGlobalOffset,
    required this.requestRebuild,
    required this.notifyControllers,
    required this.onDeactivate,
    required this.onHideMenu,
    required this.onSelectAll,
  });

  /// 动画帧率提供者 / Ticker provider.
  final TickerProvider vsync;

  /// 宿主活动客户端 / Host active client.
  final ChatContextMenuActiveClient client;

  /// 文本排版引擎 / Text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 获取当前组件配置 / Returns the current widget.
  final ChatSelectableText Function() getWidget;

  /// 获取当前构建上下文 / Returns the current [BuildContext].
  final BuildContext Function() getContext;

  /// 判断是否仍挂载 / Returns whether the host state is mounted.
  final bool Function() isMounted;

  /// 判断是否激活 / Returns whether selection is active.
  final bool Function() isActive;

  /// 设置激活状态 / Sets the active flag.
  final ValueChanged<bool> setActive;

  /// 同步排版配置 / Syncs text configuration.
  final bool Function() syncEngineConfig;

  /// 确保排版就绪 / Ensures text layout.
  final bool Function() ensureLayout;

  /// 获取文本全局坐标 / Returns text global origin.
  final Offset Function() getTextGlobalOffset;

  /// 触发重建 / Requests host rebuild.
  final VoidCallback requestRebuild;

  /// 通知控制器 / Notifies attached controllers.
  final VoidCallback notifyControllers;

  /// 退出激活态回调 / Callback to deactivate selection.
  final VoidCallback onDeactivate;

  /// 隐藏菜单回调 / Callback to hide menu with animation.
  final VoidCallback onHideMenu;

  /// 全选回调 / Callback to select all text.
  final bool Function() onSelectAll;

  /// 选区状态机 / Lazily created selection session.
  SelectableSelectionSession? _session;

  /// 浮层协调器 / Lazily created overlay coordinator.
  SelectableOverlayCoordinator? _overlay;

  /// 滚动协调器 / Lazily created scroll coordinator.
  SelectableScrollCoordinator? _scroll;

  /// 手势协调器 / Lazily created gesture coordinator.
  SelectableGestureCoordinator? _gestures;

  /// 激活态 [LayerLink] / Active [LayerLink].
  LayerLink? layerLink;

  /// 当前已选中的文本 / Currently selected text substring.
  String get selectedText => _session?.selectedText ?? '';

  /// 当前选区范围 / Current selection range.
  TextSelection get selection => _session?.selection ?? const TextSelection.collapsed(offset: -1);

  /// 当前是否存在激活浮层 / Whether any overlay entry is currently mounted.
  bool get hasActiveEntries => _overlay?.hasActiveEntries ?? false;

  /// 确保存在并返回 [LayerLink] / Lazily creates and returns [layerLink].
  ///
  /// **返回值 / Returns:**
  /// - 当前 [LayerLink] 实例 / Active [LayerLink].
  LayerLink ensureLayerLink() => layerLink ??= LayerLink();

  /// 按需创建并返回选区状态机 / Lazily creates and returns [SelectableSelectionSession].
  ///
  /// **返回值 / Returns:**
  /// - 选区状态机实例 / The [SelectableSelectionSession] instance.
  SelectableSelectionSession ensureSession() {
    return _session ??= SelectableSelectionSession(
      client: client,
      engine: engine,
      getWidget: getWidget,
      getContext: getContext,
      isMounted: isMounted,
      isActive: isActive,
      setActive: setActive,
      ensureLayerLink: ensureLayerLink,
      ensureOverlay: ensureOverlay,
      maybeOverlay: () => _overlay,
      ensureScroll: ensureScroll,
      maybeScroll: () => _scroll,
      syncEngineConfig: syncEngineConfig,
      ensureLayout: ensureLayout,
      getTextGlobalOffset: getTextGlobalOffset,
      requestRebuild: requestRebuild,
      notifyControllers: notifyControllers,
      onDeactivate: onDeactivate,
      onHideMenu: onHideMenu,
      onSelectAll: onSelectAll,
    );
  }

  /// 按需创建并返回滚动协调器 / Lazily creates and returns [SelectableScrollCoordinator].
  ///
  /// **返回值 / Returns:**
  /// - 滚动协调器实例 / The [SelectableScrollCoordinator] instance.
  SelectableScrollCoordinator ensureScroll() {
    return _scroll ??= SelectableScrollCoordinator(
      vsync: vsync,
      getContext: getContext,
      isMounted: isMounted,
      isActive: isActive,
      onScrollStarted: () {
        _overlay?.removeHandleEntries();
        _overlay?.removeMagnifierEntry();
        _overlay?.removeMenuEntry();
      },
      onScrollStopped: () {
        ensureLayout();
        ensureOverlay()
          ..showHandles()
          ..showMenu();
        requestRebuild();
      },
      onAutoScrolled: () {
        final SelectableSelectionSession? s = _session;
        final Offset? dragPos = s?.dragGlobalPosition;
        if (s != null && dragPos != null && isMounted() && isActive()) {
          s.updateSelectionFromDrag(dragPos, s.lastDragIsBase);
        }
      },
    );
  }

  /// 按需创建并返回浮层协调器 / Lazily creates and returns [SelectableOverlayCoordinator].
  ///
  /// **返回值 / Returns:**
  /// - 浮层协调器实例 / The [SelectableOverlayCoordinator] instance.
  SelectableOverlayCoordinator ensureOverlay() {
    final SelectableSelectionSession session = ensureSession();
    return _overlay ??= SelectableOverlayCoordinator(
      vsync: vsync,
      engine: engine,
      getWidget: getWidget,
      getContext: getContext,
      isMounted: isMounted,
      isActive: isActive,
      getSelection: () => session.selection,
      getLayerLink: () => layerLink,
      buildCustomContent: () {
        final ChatSelectableText widget = getWidget();
        return widget.menuBuilder == null
            ? null
            : Builder(
                builder: (BuildContext menuContext) =>
                    widget.menuBuilder!(menuContext, selectedText, onHideMenu, () => onSelectAll()),
              );
      },
      resolveActions: session.resolveMenuActions,
      ensureLayout: ensureLayout,
      getTextGlobalOffset: getTextGlobalOffset,
      getViewportRect: () => _scroll?.getViewportRect(),
      getActivationGlobalPosition: () => session.activationGlobalPosition,
      getDragGlobalPosition: () => session.dragGlobalPosition,
      onHideRequested: onHideMenu,
      onHandleDragStart: session.onHandleDragStart,
      onHandleDragUpdate: session.onHandleDragUpdate,
      onHandleDragEnd: session.onHandleDragEnd,
    );
  }

  /// 分发底层按压事件给懒加载手势协调器 / Forwards pointer-down events to the lazy gesture coordinator.
  ///
  /// **参数 / Parameters:**
  /// - [event]: 原始指针按下事件 / Raw pointer-down event.
  void handlePointerDown(PointerDownEvent event) {
    final SelectableSelectionSession session = ensureSession();
    final SelectableGestureCoordinator gestures = _gestures ??= SelectableGestureCoordinator(
      debugOwner: client,
      isMounted: isMounted,
      isActive: isActive,
      onActivate: session.activateSelection,
      onSelectWord: session.selectWordAt,
      onSelectParagraph: session.selectParagraphAt,
      onTapInSelection: session.onTapInSelection,
      onMouseDragStart: session.onMouseDragStart,
      onMouseDragUpdate: session.onMouseDragUpdate,
      onMouseDragEnd: session.finishMouseDrag,
    );
    gestures.handlePointerDown(event);
  }

  /// 带退场动画隐藏菜单 / Hides the menu with reverse animation or directly invokes [onComplete].
  ///
  /// **参数 / Parameters:**
  /// - [onComplete]: 退场完成后的清理回调 / Cleanup callback invoked after dismissal.
  void hideMenuWithAnimation(VoidCallback onComplete) {
    if (_overlay != null) {
      _overlay!.hideMenuWithAnimation(onComplete);
    } else {
      onComplete();
    }
  }

  /// 清理本次选区会话产生的全部浮层、滚动与状态 / Cleans up active session, overlay, scroll, and layer link.
  void cleanupActive() {
    _session?.resetState();
    _overlay?.removeAll();
    _scroll?.stopAutoScroll();
    _scroll?.detach();
    layerLink = null;
  }

  /// 释放所有协调器引用 / Disposes all lazily created coordinators.
  void dispose() {
    _scroll?.dispose();
    _scroll = null;
    _gestures?.dispose();
    _gestures = null;
    _overlay = null;
    _session = null;
    layerLink = null;
  }
}
