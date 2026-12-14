import 'package:chat_context_menu/src/models/chat_selectable_selection_style.dart';
import 'package:chat_context_menu/src/selectable/selectable_auto_scroller.dart';
import 'package:flutter/widgets.dart';

/// `ChatSelectableText` 的滚动监听与边缘自动滚动协调器：在列表滚动开始时隐藏浮层、停止后恢复，并在手柄拖近视口边缘时驱动自动滚动。
///
/// Scroll observer and edge auto-scroll coordinator for `ChatSelectableText`: hides overlays while scrolling, restores them when idle, and drives edge auto-scrolling during handle drags.
class SelectableScrollCoordinator {
  /// 创建一个滚动与边缘自动滚动协调器。
  ///
  /// Creates a [SelectableScrollCoordinator].
  ///
  /// **参数 / Parameters:**
  /// - [vsync]: 边缘自动滚动驱动器所需的 [TickerProvider] / [TickerProvider] for edge auto-scrolling.
  /// - [getContext]: 获取宿主 [BuildContext] / Returns the host [BuildContext].
  /// - [isMounted]: 判断宿主是否仍挂载 / Returns whether the host is mounted.
  /// - [isActive]: 判断选区是否激活 / Returns whether selection mode is active.
  /// - [onScrollStarted]: 外层滚动开始时隐藏浮层的回调 / Callback invoked when scrolling begins.
  /// - [onScrollStopped]: 外层滚动停止后恢复浮层的回调 / Callback invoked when scrolling stops.
  /// - [onAutoScrolled]: 自动滚动推进后的选区刷新回调 / Callback invoked after each auto-scroll step.
  SelectableScrollCoordinator({
    required this.vsync,
    required this.getContext,
    required this.isMounted,
    required this.isActive,
    required this.onScrollStarted,
    required this.onScrollStopped,
    required this.onAutoScrolled,
  });

  /// 动画帧驱动器 / Ticker provider for edge auto-scrolling.
  final TickerProvider vsync;

  /// 获取宿主构建上下文的回调 / Callback returning the host [BuildContext].
  final BuildContext Function() getContext;

  /// 检查宿主挂载状态的回调 / Callback checking whether the host is mounted.
  final bool Function() isMounted;

  /// 检查选区激活状态的回调 / Callback checking whether selection is active.
  final bool Function() isActive;

  /// 滚动开始回调 / Callback invoked when scrolling starts.
  final VoidCallback onScrollStarted;

  /// 滚动停止回调 / Callback invoked when scrolling stops.
  final VoidCallback onScrollStopped;

  /// 自动滚动推进回调 / Callback invoked after each auto-scroll frame.
  final VoidCallback onAutoScrolled;

  /// 当前监听的外层 [ScrollPosition] / Currently attached enclosing [ScrollPosition].
  ScrollPosition? _scrollPosition;

  /// 外层容器是否正在滚动 / Whether the enclosing scrollable is currently scrolling.
  bool _isScrolling = false;

  /// 程序化瞬时滚动（`jumpTo`）后是否已预约帧末刷新浮层 / Whether a post-frame overlay refresh is scheduled after programmatic `jumpTo`.
  bool _jumpRefreshScheduled = false;

  /// 延迟创建的边缘自动滚动器 / Lazily created edge auto-scroller.
  SelectableAutoScroller? _autoScroller;

  /// 获取最近外层可滚动视口的全局矩形 / Returns the global bounding rect of the enclosing scrollable viewport.
  ///
  /// **返回值 / Returns:**
  /// - 视口全局矩形，无外层滚动容器时返回 `null` / Viewport global rect, or `null`.
  Rect? getViewportRect() {
    if (!isMounted()) return null;
    final ScrollableState? scrollable = Scrollable.maybeOf(getContext());
    if (scrollable == null) return null;
    final RenderBox? scrollBox = scrollable.context.findRenderObject() as RenderBox?;
    if (scrollBox == null || !scrollBox.attached || !scrollBox.hasSize) return null;
    return scrollBox.localToGlobal(Offset.zero) & scrollBox.size;
  }

  /// 绑定外层可滚动容器监听 / Attaches listeners to the enclosing [ScrollPosition].
  void attach() {
    detach();
    if (!isMounted()) return;
    final ScrollableState? scrollable = Scrollable.maybeOf(getContext());
    if (scrollable != null) {
      _scrollPosition = scrollable.position;
      _scrollPosition!.isScrollingNotifier.addListener(_onScrollStatusChanged);
      _scrollPosition!.addListener(_onScroll);
    }
  }

  /// 解除外层滚动监听 / Detaches listeners from the enclosing [ScrollPosition].
  void detach() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition?.isScrollingNotifier.removeListener(_onScrollStatusChanged);
    _scrollPosition = null;
    _isScrolling = false;
  }

  /// 在手柄拖拽期间根据当前指针位置驱动边缘自动滚动 / Drives edge auto-scrolling during a handle drag.
  ///
  /// **参数 / Parameters:**
  /// - [globalPosition]: 当前拖拽点全局坐标 / Current global pointer position.
  /// - [style]: 选区样式配置 / Selection style configuration.
  /// - [isBaseHandle]: 是否正在拖拽起始端手柄 / Whether dragging the base handle.
  /// - [canContinue]: 是否允许继续沿该方向扩展选区 / Whether selection can expand further.
  void updateAutoScroll({
    required Offset globalPosition,
    required ChatSelectableSelectionStyle style,
    required bool isBaseHandle,
    required bool Function() canContinue,
  }) {
    _autoScroller ??= SelectableAutoScroller(vsync: vsync, onScrolled: onAutoScrolled);
    _autoScroller!.update(
      globalPosition: globalPosition,
      viewport: getViewportRect(),
      scrollPosition: _scrollPosition,
      edgeExtent: style.autoScrollEdgeExtent,
      speed: style.autoScrollSpeed,
      isBaseHandle: isBaseHandle,
      canContinue: canContinue,
    );
  }

  /// 停止边缘自动滚动 / Stops active edge auto-scrolling.
  void stopAutoScroll() {
    _autoScroller?.stop();
  }

  /// 释放全部滚动监听与自动滚动器资源 / Releases scroll listeners and auto-scroller resources.
  void dispose() {
    detach();
    _autoScroller?.dispose();
    _autoScroller = null;
  }

  /// 滚动位置变动时触发隐藏浮层；若为程序化瞬时跳转（`jumpTo`），则预约帧末重定位浮层以防永久隐藏。
  ///
  /// Hides overlays during active scrolling, or schedules a post-frame reposition on programmatic `jumpTo`.
  void _onScroll() {
    if (!isMounted() || !isActive()) return;
    final bool scrolling = _scrollPosition?.isScrollingNotifier.value ?? false;
    if (!scrolling) {
      if (!_jumpRefreshScheduled) {
        _jumpRefreshScheduled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _jumpRefreshScheduled = false;
          if (isMounted() && isActive() && !_isScrolling) {
            onScrollStopped();
          }
        });
      }
      return;
    }
    if (_isScrolling) return;
    _isScrolling = true;
    onScrollStarted();
  }

  /// 滚动状态变为静止时触发恢复浮层 / Restores overlays when scrolling stops.
  void _onScrollStatusChanged() {
    if (!isMounted() || !isActive()) return;
    final bool scrolling = _scrollPosition?.isScrollingNotifier.value ?? false;
    if (!scrolling && _isScrolling) {
      _isScrolling = false;
      onScrollStopped();
    }
  }
}
