import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/models/cascading_submenu_shell_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_panel_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/cascading_submenu_coordinator.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_panel_body.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级预设菜单操作面板，支持宫格（`grid`）、纵向列表（`verticalList`）与横向工具栏（`horizontalBar`）布局、键盘方向键导航、`Escape` 逐级关闭以及内嵌同步形变或独立侧边级联二级 `subActions` 导航。
///
/// Enterprise built-in action panel supporting `grid`, `verticalList`, and `horizontalBar` layouts, keyboard traversal, `Escape` dismissal, and inline morphing or independent cascading `subActions` navigation.
class ChatContextMenuPanel extends StatefulWidget {
  /// 创建一个预设菜单操作面板。
  ///
  /// Creates a [ChatContextMenuPanel].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [actions]: 顶层操作项列表 / Top-level list of menu actions.
  /// - [layout]: 面板排版样式，默认 [ChatContextMenuPanelLayout.grid] / Layout mode, defaults to [ChatContextMenuPanelLayout.grid].
  /// - [gridCrossAxisCount]: 可选宫格每行列数；为空时继承 `panelTheme.gridCrossAxisCount` / Optional grid column count; inherits `panelTheme` when null.
  /// - [gridItemWidth]: 可选宫格单项宽度；为空时继承 `panelTheme.gridItemWidth` / Optional grid cell width; inherits `panelTheme` when null.
  /// - [listMinWidth]: 可选纵向列表最小宽度；为空时继承 `panelTheme.listMinWidth` / Optional vertical list minimum width; inherits `panelTheme` when null.
  /// - [listMaxWidth]: 可选纵向列表最大宽度；为空时继承 `panelTheme.listMaxWidth` / Optional vertical list maximum width; inherits `panelTheme` when null.
  /// - [backLabel]: 可选内嵌二级子菜单顶部返回按钮前缀文案；为空时继承 `panelTheme.backLabel` / Optional inline submenu back label; inherits `panelTheme` when null.
  /// - [autofocusFirstItem]: 可选首项自动聚焦开关；为空时继承 `panelTheme.autofocusFirstItem`（默认 `false`） / Optional first-item autofocus toggle; inherits `panelTheme.autofocusFirstItem` (`false` by default) when null.
  /// - [submenuMode]: 可选二级子菜单呈现模式；为空时继承 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme.submenuMode` when null.
  /// - [submenuShellStyle]: 透传给独立级联子面板的外壳视觉样式 / Shell visual tokens forwarded to cascading submenu overlays.
  /// - [sizeAlignment]: 容器形变与切换栈的锚点对齐基准，默认 [Alignment.topLeft] / Anchor alignment for container size morphing and switcher stacking.
  /// - [submenuTransitionBuilder]: 可选二级菜单切换自定义过渡构建器，优先于 `motionTheme.submenuTransitionBuilder` / Optional custom transition builder for submenu navigation.
  /// - [parentAnimation]: 可选父级菜单进退场动画，用于在主面板退场第 0 帧同步触发级联子面板反向收起 / Optional parent menu transition animation synchronizing cascading submenu exit.
  /// - [parentReverseDuration]: 可选父级菜单退场总时长，用于钳制级联子面板单级退场时长与交错延迟 / Optional parent menu reverse duration used to clamp cascading submenu exit timing.
  /// - [onDismiss]: 执行带 `autoDismiss: true` 的操作项或按 `Escape` 时调用的关闭回调 / Callback invoked to dismiss the menu on auto-dismiss actions or `Escape`.
  const ChatContextMenuPanel({
    super.key,
    required this.actions,
    this.layout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.gridItemWidth,
    this.listMinWidth,
    this.listMaxWidth,
    this.backLabel,
    this.autofocusFirstItem,
    this.submenuMode,
    this.submenuShellStyle,
    this.sizeAlignment = Alignment.topLeft,
    this.submenuTransitionBuilder,
    this.parentAnimation,
    this.parentReverseDuration,
    this.onDismiss,
  });

  /// 顶层菜单操作项列表 / Top-level action items.
  final List<ChatContextMenuAction> actions;

  /// 菜单面板布局样式 / Panel layout style.
  final ChatContextMenuPanelLayout layout;

  /// 可选宫格布局每行列数 / Optional number of columns per row in grid layout.
  final int? gridCrossAxisCount;

  /// 可选宫格布局单项宽度 / Optional logical width of each grid cell.
  final double? gridItemWidth;

  /// 可选纵向列表布局最小宽度 / Optional minimum logical width of vertical list layout.
  final double? listMinWidth;

  /// 可选纵向列表布局最大宽度 / Optional maximum logical width of vertical list layout.
  final double? listMaxWidth;

  /// 可选内嵌二级子菜单返回项的文案前缀 / Optional back navigation label prefix inside inline submenus.
  final String? backLabel;

  /// 可选首项自动聚焦开关；为空时继承 `panelTheme.autofocusFirstItem` / Optional first-item autofocus flag; inherits `panelTheme.autofocusFirstItem` when null.
  final bool? autofocusFirstItem;

  /// 可选二级子菜单呈现模式 / Optional submenu presentation mode (`inline`, `cascading`, or `adaptive`).
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 独立级联子面板继承的外壳视觉令牌 / Shell visual tokens inherited by cascading submenu overlays.
  final CascadingSubmenuShellStyle? submenuShellStyle;

  /// 容器形变与切换栈的锚点对齐基准 / Anchor alignment for [AnimatedSize] and [AnimatedSwitcher] stack.
  final Alignment sizeAlignment;

  /// 单点覆盖的二级子菜单切换过渡构建器 / Per-panel custom transition builder for submenu level switching.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 可选父级菜单进退场动画 / Optional parent menu animation synchronizing cascading submenu exit.
  final Animation<double>? parentAnimation;

  /// 可选父级菜单退场总时长 / Optional parent menu reverse duration for clamping cascading submenu exit timing.
  final Duration? parentReverseDuration;

  /// 关闭菜单回调 / Callback to dismiss the enclosing context menu.
  final VoidCallback? onDismiss;

  @override
  State<ChatContextMenuPanel> createState() => _ChatContextMenuPanelState();
}

/// [ChatContextMenuPanel] 的状态实现，维护内嵌下钻栈、惰性级联协调器与键盘导航。
///
/// State for [ChatContextMenuPanel], managing inline drill-down stack, lazy cascading coordinator, and keyboard traversal.
class _ChatContextMenuPanelState extends State<ChatContextMenuPanel> {
  /// 当前内嵌模式下已下钻的父级子菜单栈 / Stack of active parent submenu actions in inline mode.
  final List<ChatContextMenuAction> _submenuStack = <ChatContextMenuAction>[];

  /// 最近一次内嵌层级切换是否为向前下钻 / Whether the latest inline level transition navigates forward.
  bool _isNavigatingForward = true;

  /// 仅在触发级联展开时懒初始化的独立侧边子面板协调器 / Lazily allocated cascading submenu coordinator.
  CascadingSubmenuCoordinator? _cascadingCoordinator;

  /// 上一次构建时解析出的级联模式开关，用于视口宽度动态切换时安全清理旧状态 / Last resolved cascading mode flag for dynamic viewport breakpoint transitions.
  bool _lastUseCascading = false;

  @override
  void initState() {
    super.initState();
    widget.parentAnimation?.addStatusListener(_handleParentAnimationStatus);
  }

  @override
  void didUpdateWidget(covariant ChatContextMenuPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parentAnimation != widget.parentAnimation) {
      oldWidget.parentAnimation?.removeStatusListener(_handleParentAnimationStatus);
      widget.parentAnimation?.addStatusListener(_handleParentAnimationStatus);
    }
  }

  /// 监听主菜单进退场状态，在主面板退场第 0 帧同步触发级联子面板收起 / Syncs cascading submenu exit on parent reverse frame 0.
  void _handleParentAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse) {
      final Duration? stagger = mounted
          ? ChatContextMenuTheme.resolve(context).motionTheme.cascadingSubmenuExitStagger
          : null;
      _cascadingCoordinator?.dismissAllAnimated(
        exitStagger: stagger,
        parentReverseDuration: widget.parentReverseDuration,
      );
    } else if (status == AnimationStatus.dismissed) {
      _cascadingCoordinator?.closeAll(immediate: true);
    }
  }

  /// 返回当前内嵌层级应展示的操作项列表 / Returns the action list for the currently visible level.
  List<ChatContextMenuAction> get _currentActions {
    if (_submenuStack.isEmpty) return widget.actions;
    return _submenuStack.last.subActions ?? const <ChatContextMenuAction>[];
  }

  /// 级联激活路径变更时刷新顶层面板高亮态 / Rebuilds root panel when active cascading submenu path changes.
  void _handleCascadingStateChanged() {
    if (mounted) setState(() {});
  }

  /// 懒获取独立级联子面板协调器 / Lazily creates and returns [_cascadingCoordinator].
  CascadingSubmenuCoordinator _ensureCascadingCoordinator() {
    if (_cascadingCoordinator != null) return _cascadingCoordinator!;
    final CascadingSubmenuCoordinator coordinator = CascadingSubmenuCoordinator(
      onDismissMenu: widget.onDismiss,
      parentReverseDuration: widget.parentReverseDuration,
    );
    coordinator.activeActionIds.addListener(_handleCascadingStateChanged);
    _cascadingCoordinator = coordinator;
    return coordinator;
  }

  /// 查找包含 [tileContext] 的最近 [ChatContextMenuShell] 祖先上下文，缺省回退至面板自身上下文。
  ///
  /// Resolves the enclosing [ChatContextMenuShell] context for [tileContext], falling back to this panel's [context].
  BuildContext _resolveParentPanelContext(BuildContext tileContext) {
    BuildContext? shellContext;
    tileContext.visitAncestorElements((Element element) {
      if (element.widget is ChatContextMenuShell) {
        shellContext = element;
        return false;
      }
      return true;
    });
    return shellContext ?? context;
  }

  /// 处理操作项激活：按模式执行独立侧边级联、内嵌下钻或叶子回调。
  ///
  /// Handles activating [action] in cascading or inline mode.
  ///
  /// **参数 / Parameters:**
  /// - [action]: 被激活的操作项 / The activated menu action.
  /// - [useCascading]: 当前是否启用独立侧边级联模式 / Whether cascading mode is active.
  /// - [tileContext]: 触发行的构建上下文 / Trigger tile [BuildContext].
  void _handleActionActivate(
    ChatContextMenuAction action, {
    required bool useCascading,
    required BuildContext tileContext,
  }) {
    if (action.hasSubActions) {
      if (useCascading) {
        _ensureCascadingCoordinator().openSubmenuImmediate(
          level: 0,
          action: action,
          triggerContext: tileContext,
          parentPanelContext: _resolveParentPanelContext(tileContext),
          parentIsHorizontalBar: widget.layout == ChatContextMenuPanelLayout.horizontalBar,
          shellStyle: widget.submenuShellStyle ?? const CascadingSubmenuShellStyle(),
          listMinWidth: widget.listMinWidth,
          listMaxWidth: widget.listMaxWidth,
          submenuTransitionBuilder: widget.submenuTransitionBuilder,
        );
        return;
      }
      setState(() {
        _isNavigatingForward = true;
        _submenuStack.add(action);
      });
      return;
    }
    if (action.autoDismiss) {
      final Duration stagger = ChatContextMenuTheme.resolve(context)
          .motionTheme
          .cascadingSubmenuExitStagger;
      _cascadingCoordinator?.dismissAllAnimated(
        exitStagger: stagger,
        parentReverseDuration: widget.parentReverseDuration,
      );
      action.onPressed?.call();
      widget.onDismiss?.call();
    } else {
      _cascadingCoordinator?.closeAll();
      action.onPressed?.call();
    }
  }

  /// 级联模式下处理顶层操作项的桌面悬停展开与收起。
  ///
  /// Handles desktop hover open/close scheduling for root tiles in cascading mode.
  void _handleRootHover(
    ChatContextMenuAction action,
    bool isHovered,
    BuildContext tileContext,
    Duration delay,
  ) {
    if (!isHovered) return;
    if (action.hasSubActions) {
      _ensureCascadingCoordinator().scheduleHoverOpen(
        delay: delay,
        level: 0,
        action: action,
        triggerContext: tileContext,
        parentPanelContext: _resolveParentPanelContext(tileContext),
        parentIsHorizontalBar: widget.layout == ChatContextMenuPanelLayout.horizontalBar,
        shellStyle: widget.submenuShellStyle ?? const CascadingSubmenuShellStyle(),
        listMinWidth: widget.listMinWidth,
        listMaxWidth: widget.listMaxWidth,
        submenuTransitionBuilder: widget.submenuTransitionBuilder,
      );
    } else {
      _cascadingCoordinator?.scheduleHoverCloseFrom(0, delay);
    }
  }

  /// 返回上一级内嵌菜单；若已在顶层则关闭整个菜单。
  ///
  /// Pops the top inline submenu level, or dismisses the menu when already at root.
  void _popSubmenu() {
    if (_submenuStack.isEmpty) {
      widget.onDismiss?.call();
      return;
    }
    setState(() {
      _isNavigatingForward = false;
      _submenuStack.removeLast();
    });
  }

  @override
  void dispose() {
    widget.parentAnimation?.removeStatusListener(_handleParentAnimationStatus);
    _cascadingCoordinator?.activeActionIds.removeListener(_handleCascadingStateChanged);
    _cascadingCoordinator?.dispose();
    _cascadingCoordinator = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuPanelThemeData panel = theme.panelTheme;
    final ChatContextMenuMotionThemeData motion = theme.motionTheme;
    final bool effectiveAutofocusFirstItem = widget.autofocusFirstItem ?? panel.autofocusFirstItem;
    final ChatContextMenuSubmenuMode effectiveMode = widget.submenuMode ?? panel.submenuMode;
    final double viewportWidth = MediaQuery.maybeSizeOf(context)?.width ?? 0.0;
    final bool useCascading = switch (effectiveMode) {
      ChatContextMenuSubmenuMode.inline => false,
      ChatContextMenuSubmenuMode.cascading => true,
      ChatContextMenuSubmenuMode.adaptive => viewportWidth >= panel.adaptiveSubmenuBreakpoint,
    };

    if (_lastUseCascading != useCascading) {
      _lastUseCascading = useCascading;
      if (!useCascading) {
        _cascadingCoordinator?.closeAll(notify: false, immediate: true);
      } else if (_submenuStack.isNotEmpty) {
        _submenuStack.clear();
      }
    }

    final List<ChatContextMenuAction> actions = useCascading ? widget.actions : _currentActions;
    final bool inSubmenu = !useCascading && _submenuStack.isNotEmpty;
    final ChatContextMenuPanelLayout effectiveLayout = inSubmenu
        ? ChatContextMenuPanelLayout.verticalList
        : widget.layout;
    final Duration hoverDelay = motion.cascadingSubmenuHoverDelay;
    final ValueKey<String> activeKey = ValueKey<String>(
      '${effectiveLayout.name}_'
      '${_submenuStack.map((ChatContextMenuAction a) => a.id ?? a.label).join('/')}',
    );

    final ChatContextMenuSubmenuTransitionBuilder? effectiveTransitionBuilder =
        widget.submenuTransitionBuilder ?? motion.submenuTransitionBuilder;
    final double rtlSign =
        (Directionality.maybeOf(context) ?? TextDirection.ltr) == TextDirection.rtl ? -1.0 : 1.0;

    final Widget switcherBody = AnimatedSize(
      duration: motion.submenuSizeDuration,
      reverseDuration: motion.submenuSizeDuration,
      curve: motion.submenuSizeCurve,
      alignment: widget.sizeAlignment,
      clipBehavior: Clip.hardEdge,
      child: AnimatedSwitcher(
        duration: motion.submenuTransitionDuration,
        reverseDuration:
            motion.submenuReverseTransitionDuration ?? motion.submenuTransitionDuration,
        switchInCurve: motion.submenuInCurve,
        switchOutCurve: motion.submenuOutCurve,
        layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
          final bool pinRight = widget.sizeAlignment.x > 0;
          final bool pinBottom = widget.sizeAlignment.y > 0;
          return Stack(
            alignment: widget.sizeAlignment,
            clipBehavior: Clip.none,
            children: <Widget>[
              for (final Widget oldChild in previousChildren)
                Positioned(
                  left: pinRight ? null : 0,
                  right: pinRight ? 0 : null,
                  top: pinBottom ? null : 0,
                  bottom: pinBottom ? 0 : null,
                  child: IgnorePointer(child: oldChild),
                ),
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (Widget child, Animation<double> animation) {
          final bool isIncoming = child.key == activeKey;
          if (effectiveTransitionBuilder != null) {
            return effectiveTransitionBuilder(
              context,
              animation,
              _isNavigatingForward,
              isIncoming,
              child,
            );
          }
          final double forwardSign = (_isNavigatingForward ? 1.0 : -1.0) * rtlSign;
          final double slide = motion.submenuSlideOffset;
          final double beginDx = isIncoming ? forwardSign * slide : -forwardSign * slide;
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(beginDx, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: ChatContextMenuPanelBody(
          key: activeKey,
          layout: effectiveLayout,
          actions: actions,
          inSubmenu: inSubmenu,
          submenuTitle: inSubmenu ? _submenuStack.last.label : null,
          backLabel: widget.backLabel ?? panel.backLabel,
          gridCrossAxisCount: widget.gridCrossAxisCount ?? panel.gridCrossAxisCount,
          gridItemWidth: widget.gridItemWidth ?? panel.gridItemWidth,
          listMinWidth: widget.listMinWidth ?? panel.listMinWidth,
          listMaxWidth: widget.listMaxWidth ?? panel.listMaxWidth,
          autofocusFirstItem: effectiveAutofocusFirstItem,
          useCascading: useCascading,
          activeCascadingActionId: _cascadingCoordinator?.activeActionIdAtLevel(0),
          onPopSubmenu: _popSubmenu,
          onActivateAction: (ChatContextMenuAction action, BuildContext tileCtx) =>
              _handleActionActivate(action, useCascading: useCascading, tileContext: tileCtx),
          onHoverAction: useCascading
              ? (ChatContextMenuAction action, bool h, BuildContext tileCtx) =>
                    _handleRootHover(action, h, tileCtx, hoverDelay)
              : null,
        ),
      ),
    );

    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowRight): NextFocusIntent(),
          SingleActivator(LogicalKeyboardKey.arrowLeft): PreviousFocusIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (DismissIntent _) {
                if (_cascadingCoordinator?.closeDeepest() ?? false) {
                  return null;
                }
                if (_submenuStack.isNotEmpty) {
                  _popSubmenu();
                } else {
                  widget.onDismiss?.call();
                }
                return null;
              },
            ),
          },
          child: Focus(
            autofocus: !effectiveAutofocusFirstItem,
            skipTraversal: true,
            child: switcherBody,
          ),
        ),
      ),
    );
  }
}
