import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/chat_selectable_selection_style.dart';
import 'package:chat_context_menu/src/selectable/chat_selectable_text.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_positioned_menu.dart';
import 'package:chat_context_menu/src/selectable/widgets/selection_handle_follower.dart';
import 'package:chat_context_menu/src/selectable/widgets/selection_magnifier_follower.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// `ChatSelectableText` 的浮层生命周期协调器：统一管理遮罩层、双拖拽手柄、放大镜与定位菜单的 `OverlayEntry`，并在 Build 阶段延迟调度 `remove`/`markNeedsBuild` 以彻底避免帧回调冲突崩溃。
///
/// Overlay lifecycle coordinator for `ChatSelectableText`, managing barrier, selection handles, magnifier, and positioned menu `OverlayEntry` instances with build-phase-safe deferred removal and theme capture.
class SelectableOverlayCoordinator {
  /// 创建一个可选择文本浮层生命周期协调器。
  ///
  /// Creates a [SelectableOverlayCoordinator].
  ///
  /// **参数 / Parameters:**
  /// - [vsync]: 动画帧驱动器 / Ticker provider for menu animations.
  /// - [engine]: 文本排版引擎 / Active [SelectableTextLayoutEngine].
  /// - [getWidget]: 获取宿主 [ChatSelectableText] 配置 / Returns the current [ChatSelectableText] widget.
  /// - [getContext]: 获取宿主 [BuildContext] / Returns the host [BuildContext].
  /// - [isMounted]: 判断宿主是否仍挂载 / Returns whether the host state is mounted.
  /// - [isActive]: 判断选区是否激活 / Returns whether selection mode is active.
  /// - [getSelection]: 读取当前选区 / Returns the current [TextSelection].
  /// - [getLayerLink]: 读取当前 [LayerLink] / Returns the active [LayerLink].
  /// - [buildCustomContent]: 构建可选自定义菜单主体 / Builds optional custom menu body widget.
  /// - [resolveActions]: 解析预设操作项列表 / Resolves built-in or dynamic menu actions.
  /// - [ensureLayout]: 确保排版引擎已按最新宽度排版 / Ensures layout is up to date.
  /// - [getTextGlobalOffset]: 获取文本全局左上角坐标 / Returns the text widget's global origin.
  /// - [getViewportRect]: 获取外层滚动视口全局矩形 / Returns the enclosing scrollable viewport rect.
  /// - [getActivationGlobalPosition]: 获取激活点全局坐标 / Returns the global activation pointer coordinate.
  /// - [getDragGlobalPosition]: 获取手柄拖拽全局坐标 / Returns the current global drag coordinate.
  /// - [onHideRequested]: 请求关闭选区与菜单回调 / Callback invoked when dismissal is requested.
  /// - [onHandleDragStart]: 手柄开始拖拽回调 / Callback when a handle drag begins.
  /// - [onHandleDragUpdate]: 手柄拖拽移动回调 / Callback when a handle drag updates.
  /// - [onHandleDragEnd]: 手柄拖拽结束回调 / Callback when a handle drag ends.
  SelectableOverlayCoordinator({
    required this.vsync,
    required this.engine,
    required this.getWidget,
    required this.getContext,
    required this.isMounted,
    required this.isActive,
    required this.getSelection,
    required this.getLayerLink,
    required this.buildCustomContent,
    required this.resolveActions,
    required this.ensureLayout,
    required this.getTextGlobalOffset,
    required this.getViewportRect,
    required this.getActivationGlobalPosition,
    required this.getDragGlobalPosition,
    required this.onHideRequested,
    required this.onHandleDragStart,
    required this.onHandleDragUpdate,
    required this.onHandleDragEnd,
  });

  /// 动画帧驱动器 / Ticker provider for menu animations.
  final TickerProvider vsync;

  /// 文本排版引擎 / Active text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 读取宿主组件配置 / Returns the current [ChatSelectableText] widget.
  final ChatSelectableText Function() getWidget;

  /// 获取宿主上下文 / Returns the host [BuildContext].
  final BuildContext Function() getContext;

  /// 检查宿主挂载状态 / Returns whether the host is mounted.
  final bool Function() isMounted;

  /// 检查选区激活状态 / Returns whether selection is active.
  final bool Function() isActive;

  /// 获取当前选区 / Returns the active [TextSelection].
  final TextSelection Function() getSelection;

  /// 获取当前 [LayerLink] / Returns the active [LayerLink].
  final LayerLink? Function() getLayerLink;

  /// 构建可选自定义菜单主体 / Builds optional custom menu body widget.
  final Widget? Function() buildCustomContent;

  /// 解析结构化菜单操作项 / Resolves structured menu actions.
  final List<ChatContextMenuAction> Function() resolveActions;

  /// 确保排版就绪 / Ensures text layout is up to date.
  final bool Function() ensureLayout;

  /// 获取文本全局左上角坐标 / Returns global origin of the text widget.
  final Offset Function() getTextGlobalOffset;

  /// 获取可滚动视口全局矩形 / Returns enclosing scrollable viewport rect.
  final Rect? Function() getViewportRect;

  /// 获取激活点全局坐标 / Returns global activation pointer coordinate.
  final Offset? Function() getActivationGlobalPosition;

  /// 获取手柄拖拽全局坐标 / Returns current global drag coordinate.
  final Offset? Function() getDragGlobalPosition;

  /// 请求关闭选区与菜单回调 / Callback requesting dismissal.
  final VoidCallback onHideRequested;

  /// 手柄开始拖拽回调 / Callback invoked when handle drag starts.
  final void Function({required bool isBase}) onHandleDragStart;

  /// 手柄拖拽位置更新回调 / Callback invoked when handle drag updates.
  final void Function(Offset globalPosition, {required bool isBase}) onHandleDragUpdate;

  /// 手柄拖拽结束回调 / Callback invoked when handle drag ends.
  final VoidCallback onHandleDragEnd;

  /// 菜单首帧离屏测量 [GlobalKey] / [GlobalKey] used to measure menu size on initial hidden pass.
  final GlobalKey _menuMeasureKey = GlobalKey();

  /// 单调递增会话令牌（用于整次选区生命周期） / Monotonic session token invalidating stale overlay entries across selection sessions.
  int _sessionToken = 0;

  /// 单调递增菜单令牌（独立作废旧菜单测量与动画回调，不影响同会话的手柄与遮罩） / Monotonic menu token invalidating stale menu measurement callbacks without invalidating handles or barrier.
  int _menuToken = 0;

  /// 透明遮罩浮层条目 / Transparent dismiss barrier overlay entry.
  OverlayEntry? _barrierEntry;

  /// 起始端拖拽手柄浮层条目 / Base selection handle overlay entry.
  OverlayEntry? _handleBaseEntry;

  /// 结束端拖拽手柄浮层条目 / Extent selection handle overlay entry.
  OverlayEntry? _handleExtentEntry;

  /// 拖拽放大镜浮层条目 / Drag magnifier overlay entry.
  OverlayEntry? _magnifierEntry;

  /// 定位菜单浮层条目 / Positioned context menu overlay entry.
  OverlayEntry? _menuEntry;

  /// 菜单过渡动画控制器 / Animation controller driving menu transitions.
  AnimationController? _menuAnimationController;

  /// 测量后的组合菜单尺寸 / Measured size of the composite menu sheet.
  Size? _menuSize;

  /// 当前是否仍有已插入的遮罩或菜单浮层 / Whether any barrier or menu overlay entry is allocated.
  bool get hasActiveEntries => _barrierEntry != null || _menuEntry != null;

  /// 递增会话令牌以作废挂起的异步回调 / Advances [_sessionToken] to invalidate stale async callbacks.
  void invalidateSession() {
    _sessionToken++;
  }

  /// 获取目标 [OverlayState] / Resolves target [OverlayState] respecting `useRootOverlay`.
  ///
  /// **返回值 / Returns:**
  /// - 目标 [OverlayState]，不可用时返回 `null` / Target [OverlayState], or `null`.
  OverlayState? _maybeTargetOverlay() {
    if (!isMounted()) return null;
    return Overlay.maybeOf(getContext(), rootOverlay: getWidget().selectionStyle.useRootOverlay);
  }

  /// 获取目标 Overlay 的 [RenderBox] / Returns the target overlay's [RenderBox] when sized.
  ///
  /// **返回值 / Returns:**
  /// - Overlay [RenderBox]，否则返回 `null` / Overlay [RenderBox], or `null`.
  RenderBox? _overlayRenderBox() {
    final OverlayState? overlay = _maybeTargetOverlay();
    final RenderObject? ro = overlay?.context.findRenderObject();
    return ro is RenderBox && ro.hasSize ? ro : null;
  }

  /// 计算文本左上角在目标 Overlay 坐标系中的偏移 / Computes text top-left offset in overlay coordinates.
  ///
  /// **返回值 / Returns:**
  /// - Overlay 局部偏移量 / Offset in overlay coordinates.
  Offset _getTextOverlayOffset() {
    if (!isMounted()) return Offset.zero;
    final RenderBox? renderBox = getContext().findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.attached) {
      return renderBox.localToGlobal(Offset.zero, ancestor: _overlayRenderBox());
    }
    return Offset.zero;
  }

  /// 将全局坐标换算为目标 Overlay 局部坐标 / Converts global coordinate to overlay local coordinate.
  ///
  /// **参数 / Parameters:**
  /// - [global]: 全局屏幕坐标 / Global screen offset.
  ///
  /// **返回值 / Returns:**
  /// - Overlay 局部坐标 / Offset in overlay coordinates.
  Offset _globalToOverlay(Offset global) => _overlayRenderBox()?.globalToLocal(global) ?? global;

  /// 判断全局坐标 [globalPosition] 是否落在宿主可选择文本矩形范围内（避免三击选段或选区内重选被透明遮罩误关闭）。
  ///
  /// Returns `true` if [globalPosition] lies inside the host text widget's global bounds so in-text taps and triple-clicks are not dismissed by the barrier.
  ///
  /// **参数 / Parameters:**
  /// - [globalPosition]: 指针全局坐标 / Global pointer coordinate.
  ///
  /// **返回值 / Returns:**
  /// - 是否位于文本区域内 / Whether the coordinate is inside the text bounds.
  bool _isPointInsideText(Offset globalPosition) {
    if (!isMounted()) return false;
    final RenderBox? renderBox = getContext().findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached || !renderBox.hasSize) return false;
    final Rect textGlobalRect = renderBox.localToGlobal(Offset.zero) & renderBox.size;
    return textGlobalRect.contains(globalPosition);
  }

  /// 插入全屏透明点击关闭遮罩层 / Inserts the transparent dismiss barrier overlay entry.
  void showBarrier() {
    _safeRemoveEntry(_barrierEntry);
    _barrierEntry = null;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;
    final int token = _sessionToken;
    _barrierEntry = OverlayEntry(
      builder: (BuildContext _) {
        if (!isMounted() || !isActive() || token != _sessionToken) return const SizedBox.shrink();
        return Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (TapUpDetails details) {
              if (!_isPointInsideText(details.globalPosition)) {
                onHideRequested();
              }
            },
            child: const SizedBox.expand(),
          ),
        );
      },
    );
    overlay.insert(_barrierEntry!);
  }

  /// 插入起始与结束两端选区拖拽手柄浮层 / Inserts base and extent selection handle overlay entries.
  void showHandles() {
    removeHandleEntries();
    if (!isMounted() || getSelection().isCollapsed || getLayerLink() == null) return;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;
    final int token = _sessionToken;
    _handleBaseEntry = _createHandleEntry(token: token, isBase: true);
    _handleExtentEntry = _createHandleEntry(token: token, isBase: false);
    overlay.insert(_handleBaseEntry!);
    overlay.insert(_handleExtentEntry!);
  }

  /// 创建单个选区手柄的 [OverlayEntry] / Creates an [OverlayEntry] for a base or extent handle.
  ///
  /// **参数 / Parameters:**
  /// - [token]: 当前会话令牌 / Current session token.
  /// - [isBase]: 是否为起始端手柄 / Whether this entry is for the base handle.
  ///
  /// **返回值 / Returns:**
  /// - 手柄浮层条目 / The created [OverlayEntry].
  OverlayEntry _createHandleEntry({required int token, required bool isBase}) {
    return OverlayEntry(
      builder: (BuildContext _) {
        final TextSelection current = getSelection();
        final LayerLink? activeLink = getLayerLink();
        if (!isMounted() ||
            !isActive() ||
            token != _sessionToken ||
            current.isCollapsed ||
            activeLink == null) {
          return const SizedBox.shrink();
        }
        ensureLayout();
        final int offset = isBase ? current.baseOffset : current.extentOffset;
        final Offset caret = engine.getOffsetForCaret(TextPosition(offset: offset));
        final double lineHeight = engine.preferredLineHeight;
        final Rect? viewport = getViewportRect();
        if (viewport != null) {
          final double handleGlobalY = getTextGlobalOffset().dy + caret.dy;
          if (handleGlobalY + lineHeight < viewport.top || handleGlobalY > viewport.bottom) {
            return const SizedBox.shrink();
          }
        }
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(getContext());
        final ChatSelectableSelectionStyle style = getWidget().selectionStyle;
        return SelectionHandleFollower(
          layerLink: activeLink,
          caretOffset: caret,
          lineHeight: lineHeight,
          handleSize: style.handleSize,
          handleColor: style.handleColor ?? theme.handleColor,
          isBase: isBase,
          onDragStart: () => onHandleDragStart(isBase: isBase),
          onDragUpdate: (Offset pos) => onHandleDragUpdate(pos, isBase: isBase),
          onDragEnd: onHandleDragEnd,
        );
      },
    );
  }

  /// 插入或刷新拖拽放大镜浮层并捕获宿主主题链 / Inserts or updates the drag magnifier overlay with captured themes.
  void showOrUpdateMagnifier() {
    if (!isMounted() || getDragGlobalPosition() == null) return;
    if (_magnifierEntry != null) {
      _safeMarkNeedsBuild(_magnifierEntry);
      return;
    }
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;
    final int token = _sessionToken;
    final CapturedThemes capturedThemes = InheritedTheme.capture(
      from: getContext(),
      to: overlay.context,
    );
    _magnifierEntry = OverlayEntry(
      builder: (BuildContext _) {
        final Offset? dragGlobal = getDragGlobalPosition();
        if (!isMounted() || !isActive() || token != _sessionToken || dragGlobal == null) {
          return const SizedBox.shrink();
        }
        final Size overlaySize =
            _overlayRenderBox()?.size ?? MediaQuery.maybeSizeOf(getContext()) ?? Size.zero;
        if (overlaySize.isEmpty) return const SizedBox.shrink();
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(getContext());
        final ChatSelectableSelectionStyle style = getWidget().selectionStyle;
        return capturedThemes.wrap(
          ChatContextMenuTheme(
            data: theme,
            child: SelectionMagnifierFollower(
              overlayPosition: _globalToOverlay(dragGlobal),
              overlaySize: overlaySize,
              magnifierSize: style.magnifierSize,
              magnificationScale: style.magnifierMagnification,
            ),
          ),
        );
      },
    );
    overlay.insert(_magnifierEntry!);
  }

  /// 插入可选择文本定位菜单浮层，捕获宿主主题链并注入干净的 `DefaultTextStyle` / Inserts the positioned menu overlay with captured themes and clean `DefaultTextStyle`.
  void showMenu() {
    removeMenuEntry();
    if (!isMounted() || getSelection().isCollapsed) return;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;

    final int sessionToken = _sessionToken;
    final int menuToken = ++_menuToken;
    final ChatContextMenuAnimationConfig animConfig = getWidget().animationConfig;
    final AnimationController controller = AnimationController(
      vsync: vsync,
      duration: animConfig.resolvedDuration,
      reverseDuration: animConfig.resolvedReverseDuration,
    );
    _menuAnimationController = controller;
    _menuSize = null;
    final CapturedThemes capturedThemes = InheritedTheme.capture(
      from: getContext(),
      to: overlay.context,
    );

    _menuEntry = OverlayEntry(
      builder: (BuildContext _) {
        final AnimationController? activeController = _menuAnimationController;
        final TextSelection selection = getSelection();
        if (!isMounted() ||
            !isActive() ||
            sessionToken != _sessionToken ||
            menuToken != _menuToken ||
            selection.isCollapsed ||
            activeController == null) {
          return const SizedBox.shrink();
        }
        final ChatSelectableText w = getWidget();
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(getContext());
        final ChatContextMenuStyle menuStyle = w.menuStyle;
        final Color bgColor = menuStyle.backgroundColor ?? theme.surfaceColor;
        final BorderRadius radius = menuStyle.borderRadius ?? theme.borderRadius;
        final List<BoxShadow> shadows = menuStyle.shadows ?? theme.shadows;
        final Widget? customContent = buildCustomContent();
        final List<ChatContextMenuAction>? actions = customContent == null
            ? resolveActions()
            : null;
        final Size? measured = _menuSize;

        final Widget menuWidget = measured == null
            ? Positioned(
                left: -9999,
                top: -9999,
                child: Opacity(
                  opacity: 0,
                  child: KeyedSubtree(
                    key: _menuMeasureKey,
                    child: ChatContextMenuCompositeSheet(
                      actions: actions,
                      reactions: w.reactions,
                      panelLayout: w.panelLayout,
                      gridCrossAxisCount: w.gridCrossAxisCount,
                      onMoreReactionsTap: w.onMoreReactionsTap,
                      customContent: customContent,
                      onDismiss: onHideRequested,
                      style: menuStyle,
                      resolvedBackgroundColor: bgColor,
                      resolvedBorderRadius: radius,
                      resolvedShadows: shadows,
                    ),
                  ),
                ),
              )
            : SelectablePositionedMenu(
                engine: engine,
                selection: selection,
                textOverlayOffset: _getTextOverlayOffset(),
                pointerOverlayPosition: getActivationGlobalPosition() != null
                    ? _globalToOverlay(getActivationGlobalPosition()!)
                    : null,
                overlaySize: _overlayRenderBox()?.size,
                handleSize: w.selectionStyle.handleSize,
                menuSize: measured,
                actions: actions,
                reactions: w.reactions,
                panelLayout: w.panelLayout,
                gridCrossAxisCount: w.gridCrossAxisCount,
                onMoreReactionsTap: w.onMoreReactionsTap,
                customContent: customContent,
                onDismiss: onHideRequested,
                animation: activeController,
                animationConfig: w.animationConfig,
                style: menuStyle,
                resolvedBackgroundColor: bgColor,
                resolvedBorderRadius: radius,
                resolvedShadows: shadows,
              );

        return capturedThemes.wrap(
          ChatContextMenuTheme(
            data: theme,
            child: DefaultTextStyle.merge(
              style: theme.resolvedDefaultTextStyle,
              child: menuWidget,
            ),
          ),
        );
      },
    );

    overlay.insert(_menuEntry!);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isMounted() || sessionToken != _sessionToken || menuToken != _menuToken || !isActive()) {
        return;
      }
      final RenderBox? renderBox = _menuMeasureKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        _menuSize = renderBox.size;
        _safeMarkNeedsBuild(_menuEntry);
        _menuAnimationController?.forward();
      }
    });
  }

  /// 通知两端手柄浮层重建 / Requests rebuild of both handle overlay entries.
  void updateHandles() {
    _safeMarkNeedsBuild(_handleBaseEntry);
    _safeMarkNeedsBuild(_handleExtentEntry);
  }

  /// 通知菜单浮层重建 / Requests rebuild of the menu overlay entry.
  void updateMenu() => _safeMarkNeedsBuild(_menuEntry);

  /// 播放菜单退场动画后执行 [onComplete] / Reverses menu animation before calling [onComplete].
  ///
  /// **参数 / Parameters:**
  /// - [onComplete]: 退场完成后执行的清理回调 / Cleanup callback after dismissal finishes.
  void hideMenuWithAnimation(VoidCallback onComplete) {
    final AnimationController? controller = _menuAnimationController;
    final int token = _sessionToken;
    if (controller != null && controller.value > 0 && controller.duration != Duration.zero) {
      controller.reverse().then((_) {
        if (!isMounted() || token != _sessionToken) return;
        onComplete();
      });
    } else {
      onComplete();
    }
  }

  /// 移除放大镜浮层 / Removes the magnifier overlay entry.
  void removeMagnifierEntry() {
    _safeRemoveEntry(_magnifierEntry);
    _magnifierEntry = null;
  }

  /// 移除两端手柄浮层 / Removes both selection handle overlay entries.
  void removeHandleEntries() {
    _safeRemoveEntry(_handleBaseEntry);
    _handleBaseEntry = null;
    _safeRemoveEntry(_handleExtentEntry);
    _handleExtentEntry = null;
  }

  /// 销毁菜单动画控制器并移除菜单浮层 / Disposes menu animation controller and removes menu overlay.
  void removeMenuEntry() {
    _menuAnimationController?.dispose();
    _menuAnimationController = null;
    _safeRemoveEntry(_menuEntry);
    _menuEntry = null;
    _menuSize = null;
  }

  /// 一次性安全清理全部浮层并作废令牌 / Safely removes all overlays and invalidates session token.
  void removeAll() {
    _sessionToken++;
    _menuToken++;
    removeHandleEntries();
    removeMagnifierEntry();
    removeMenuEntry();
    _safeRemoveEntry(_barrierEntry);
    _barrierEntry = null;
  }

  /// Build 阶段安全延迟调用 `markNeedsBuild` / Safely calls or defers `markNeedsBuild` during build.
  ///
  /// **参数 / Parameters:**
  /// - [entry]: 待刷新的浮层条目 / The [OverlayEntry] to rebuild.
  void _safeMarkNeedsBuild(OverlayEntry? entry) {
    if (entry == null || !entry.mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (entry.mounted) entry.markNeedsBuild();
      });
    } else {
      entry.markNeedsBuild();
    }
  }

  /// Build 阶段安全延迟移除浮层 / Safely removes or defers removal of [entry] during build.
  ///
  /// **参数 / Parameters:**
  /// - [entry]: 待移除的浮层条目 / The [OverlayEntry] to remove.
  void _safeRemoveEntry(OverlayEntry? entry) {
    if (entry == null || !entry.mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (entry.mounted) entry.remove();
      });
    } else {
      entry.remove();
    }
  }
}
