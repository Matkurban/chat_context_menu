import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/selectable/chat_selectable_text.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_positioned_menu.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:flutter/widgets.dart';

/// `ChatSelectableText` 定位菜单浮层控制器：专门负责菜单 `OverlayEntry` 的离屏测量、动画控制器管理、退场动画与 `InheritedTheme.capture` 主题注入。
///
/// Menu overlay controller for `ChatSelectableText`, managing offscreen menu measurement, [AnimationController] lifecycle, reverse dismissal animation, and host [InheritedTheme] capture.
class SelectableMenuOverlayController {
  /// 创建一个可选择文本定位菜单浮层控制器。
  ///
  /// Creates a [SelectableMenuOverlayController].
  ///
  /// **参数 / Parameters:**
  /// - [vsync]: 菜单动画帧驱动器 / Ticker provider for menu entrance and exit animations.
  /// - [engine]: 文本排版引擎 / Active [SelectableTextLayoutEngine].
  /// - [getWidget]: 获取当前 [ChatSelectableText] 组件配置 / Returns the host [ChatSelectableText] widget.
  /// - [getContext]: 获取宿主 [BuildContext] / Returns the host [BuildContext].
  /// - [isMounted]: 检查宿主状态是否仍挂载 / Returns whether the host state is mounted.
  /// - [isActive]: 检查选区是否处于激活态 / Returns whether selection mode is active.
  /// - [getSelection]: 读取当前选区范围 / Returns the active [TextSelection].
  /// - [buildCustomContent]: 构建可选自定义菜单主体 / Builds optional custom menu body widget.
  /// - [resolveActions]: 解析结构化菜单操作项列表 / Resolves structured menu actions.
  /// - [getTextOverlayOffset]: 获取文本左上角在目标 Overlay 中的偏移 / Returns text top-left offset in overlay space.
  /// - [getPointerOverlayPosition]: 获取激活点在目标 Overlay 中的坐标 / Returns activation pointer coordinate in overlay space.
  /// - [getViewportOverlayRect]: 获取外层滚动视口在目标 Overlay 中的矩形 / Returns enclosing scrollable viewport rect in overlay space.
  /// - [getOverlaySize]: 获取目标 Overlay 尺寸 / Returns the target overlay size.
  /// - [maybeTargetOverlay]: 解析目标 [OverlayState] / Resolves the target [OverlayState].
  /// - [safeMarkNeedsBuild]: 帧相位安全刷新浮层条目回调 / Frame-phase-safe `markNeedsBuild` helper.
  /// - [safeRemoveEntry]: 帧相位安全移除浮层条目回调 / Frame-phase-safe `remove` helper.
  /// - [onHideRequested]: 请求关闭选区与菜单回调 / Callback invoked when dismissal is requested.
  SelectableMenuOverlayController({
    required this.vsync,
    required this.engine,
    required this.getWidget,
    required this.getContext,
    required this.isMounted,
    required this.isActive,
    required this.getSelection,
    required this.buildCustomContent,
    required this.resolveActions,
    required this.getTextOverlayOffset,
    required this.getPointerOverlayPosition,
    this.getViewportOverlayRect,
    required this.getOverlaySize,
    required this.maybeTargetOverlay,
    required this.safeMarkNeedsBuild,
    required this.safeRemoveEntry,
    required this.onHideRequested,
  });

  /// 动画帧驱动器 / Ticker provider for menu animations.
  final TickerProvider vsync;

  /// 文本排版引擎 / Active text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 读取宿主组件配置 / Returns the current [ChatSelectableText] widget.
  final ChatSelectableText Function() getWidget;

  /// 获取宿主上下文 / Returns the host [BuildContext].
  final BuildContext Function() getContext;

  /// 检查宿主挂载状态 / Returns whether the host state is mounted.
  final bool Function() isMounted;

  /// 检查选区激活状态 / Returns whether selection is active.
  final bool Function() isActive;

  /// 获取当前选区 / Returns the active [TextSelection].
  final TextSelection Function() getSelection;

  /// 构建可选自定义菜单主体 / Builds optional custom menu body widget.
  final Widget? Function() buildCustomContent;

  /// 解析结构化菜单操作项 / Resolves structured menu actions.
  final List<ChatContextMenuAction> Function() resolveActions;

  /// 获取文本在目标 Overlay 中的左上角偏移 / Returns text top-left offset in overlay coordinates.
  final Offset Function() getTextOverlayOffset;

  /// 获取触发点在目标 Overlay 中的坐标 / Returns activation pointer coordinate in overlay space.
  final Offset? Function() getPointerOverlayPosition;

  /// 获取外层滚动视口在目标 Overlay 中的矩形 / Returns enclosing scrollable viewport rect in overlay space.
  final Rect? Function()? getViewportOverlayRect;

  /// 获取目标 Overlay 尺寸 / Returns target overlay size.
  final Size? Function() getOverlaySize;

  /// 解析目标 [OverlayState] / Resolves the target [OverlayState].
  final OverlayState? Function() maybeTargetOverlay;

  /// 安全刷新浮层条目的委托 / Delegate to safely schedule `markNeedsBuild`.
  final void Function(OverlayEntry? entry) safeMarkNeedsBuild;

  /// 安全移除浮层条目的委托 / Delegate to safely remove an [OverlayEntry].
  final void Function(OverlayEntry? entry) safeRemoveEntry;

  /// 请求关闭选区与菜单回调 / Callback requesting dismissal.
  final VoidCallback onHideRequested;

  /// 菜单首帧离屏测量 [GlobalKey] / [GlobalKey] used for initial hidden menu size measurement.
  final GlobalKey _menuMeasureKey = GlobalKey();

  /// 独立菜单令牌（作废旧菜单测量与退场回调，不影响同会话的手柄与遮罩） / Independent menu token invalidating stale menu callbacks without affecting handles or barrier.
  int _menuToken = 0;

  /// 定位菜单浮层条目 / Positioned context menu overlay entry.
  OverlayEntry? _menuEntry;

  /// 菜单过渡动画控制器 / Animation controller driving menu entrance and exit transitions.
  AnimationController? _menuAnimationController;

  /// 测量后的组合菜单尺寸 / Measured size of the composite menu sheet.
  Size? _menuSize;

  /// 供选区菜单外壳与回应栏共享背景采样的稳定 [BackdropKey] / Stable [BackdropKey] for menu shell and reaction bar.
  BackdropKey? _menuBackdropKey;

  /// 当前菜单浮层是否处于已挂载状态 / Whether the menu overlay entry is currently allocated.
  bool get hasMenuEntry => _menuEntry != null;

  /// 递增菜单令牌以作废挂起的测量与退场回调 / Advances [_menuToken] to invalidate pending menu callbacks.
  void invalidate() {
    _menuToken++;
  }

  /// 插入可选择文本定位菜单浮层，捕获宿主主题链并注入干净的 `DefaultTextStyle`。
  ///
  /// Inserts the positioned menu overlay with captured host themes and clean `DefaultTextStyle`.
  ///
  /// **参数 / Parameters:**
  /// - [sessionToken]: 当前选区会话令牌 / Current selection session token.
  /// - [getSessionToken]: 读取最新选区会话令牌的回调 / Callback returning the latest session token.
  void showMenu({required int sessionToken, required int Function() getSessionToken}) {
    removeMenuEntry();
    if (!isMounted() || getSelection().isCollapsed) return;
    final OverlayState? overlay = maybeTargetOverlay();
    if (overlay == null) return;

    final int menuToken = ++_menuToken;
    final ChatContextMenuAnimationConfig animConfig = getWidget().animationConfig;
    final ChatContextMenuThemeData initialTheme = ChatContextMenuTheme.resolve(getContext());
    final AnimationController controller = AnimationController(
      vsync: vsync,
      duration: animConfig.resolveDurationWithTheme(initialTheme.motionTheme),
      reverseDuration: animConfig.resolveReverseDurationWithTheme(initialTheme.motionTheme),
    );
    _menuAnimationController = controller;
    _menuSize = null;
    _menuBackdropKey = BackdropKey();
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
            sessionToken != getSessionToken() ||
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
                      submenuMode: w.submenuMode,
                      onMoreReactionsTap: w.onMoreReactionsTap,
                      customContent: customContent,
                      onDismiss: onHideRequested,
                      style: menuStyle,
                      resolvedBackgroundColor: bgColor,
                      resolvedBorderRadius: radius,
                      resolvedShadows: shadows,
                      enableBackdropBlur: false,
                    ),
                  ),
                ),
              )
            : SelectablePositionedMenu(
                engine: engine,
                selection: selection,
                textOverlayOffset: getTextOverlayOffset(),
                pointerOverlayPosition: getPointerOverlayPosition(),
                viewportOverlayRect: getViewportOverlayRect?.call(),
                overlaySize: getOverlaySize(),
                handleSize: w.selectionStyle.handleSize ?? theme.selectionTheme.handleSize,
                menuSize: measured,
                actions: actions,
                reactions: w.reactions,
                panelLayout: w.panelLayout,
                gridCrossAxisCount: w.gridCrossAxisCount,
                submenuMode: w.submenuMode,
                onMoreReactionsTap: w.onMoreReactionsTap,
                customContent: customContent,
                onDismiss: onHideRequested,
                animation: activeController,
                animationConfig: w.animationConfig,
                style: menuStyle,
                resolvedBackgroundColor: bgColor,
                resolvedBorderRadius: radius,
                resolvedShadows: shadows,
                backdropKey: _menuBackdropKey,
              );

        return capturedThemes.wrap(
          ChatContextMenuTheme(
            data: theme,
            child: DefaultTextStyle.merge(style: theme.resolvedDefaultTextStyle, child: menuWidget),
          ),
        );
      },
    );

    overlay.insert(_menuEntry!);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isMounted() ||
          sessionToken != getSessionToken() ||
          menuToken != _menuToken ||
          !isActive()) {
        return;
      }
      final RenderBox? renderBox = _menuMeasureKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        _menuSize = renderBox.size;
        safeMarkNeedsBuild(_menuEntry);
        _menuAnimationController?.forward();
      }
    });
  }

  /// 通知菜单浮层重建 / Requests rebuild of the menu overlay entry.
  void updateMenu() => safeMarkNeedsBuild(_menuEntry);

  /// 播放菜单退场动画后执行 [onComplete]。
  ///
  /// Reverses the menu entrance animation before invoking [onComplete].
  ///
  /// **参数 / Parameters:**
  /// - [sessionToken]: 当前选区会话令牌 / Current selection session token.
  /// - [getSessionToken]: 读取最新选区会话令牌的回调 / Callback returning the latest session token.
  /// - [onComplete]: 退场完成后执行的清理回调 / Cleanup callback invoked after reverse dismissal completes.
  void hideMenuWithAnimation({
    required int sessionToken,
    required int Function() getSessionToken,
    required VoidCallback onComplete,
  }) {
    final AnimationController? controller = _menuAnimationController;
    final int menuToken = _menuToken;
    if (controller != null && controller.value > 0 && controller.duration != Duration.zero) {
      controller.reverse().then((_) {
        if (!isMounted() || sessionToken != getSessionToken() || menuToken != _menuToken) return;
        onComplete();
      });
    } else {
      onComplete();
    }
  }

  /// 销毁菜单动画控制器并移除菜单浮层 / Disposes the menu animation controller and removes the menu overlay entry.
  void removeMenuEntry() {
    _menuAnimationController?.dispose();
    _menuAnimationController = null;
    safeRemoveEntry(_menuEntry);
    _menuEntry = null;
    _menuSize = null;
    _menuBackdropKey = null;
  }
}
