import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_controller.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_coordinator.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_group_controller.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_listener.dart';
import 'package:chat_context_menu/src/layout/anchor_viewport_clipper.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_barrier_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_trigger_config.dart';
import 'package:chat_context_menu/src/route/chat_context_route.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级聊天上下文菜单主组件：支持零侵入包裹任意 `Button` 或气泡、全链路闲置零分配、页面级 `tag` 调度、预设操作面板与 Emoji 回应栏、双向角标定位、毛玻璃模糊与遮罩锚点镂空。
///
/// Enterprise chat context menu widget with zero-intrusion gesture-arena wrapping for buttons/bubbles, zero-allocation idle fast-path, page-level tag orchestration, built-in action panels & emoji reactions, directional arrows, frosted glass, and anchor barrier cutouts.
class ChatContextMenu extends StatefulWidget {
  /// 创建一个直接包裹 [child] 的上下文菜单组件。
  ///
  /// Creates a [ChatContextMenu] wrapping [child] directly.
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [child]: 被包裹的锚点组件（气泡、卡片或任意 Button） / Wrapped anchor widget (chat bubble, card, or button).
  /// - [actions]: 可选的预设结构化操作项列表 / Optional structured action items for the built-in panel.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reactions displayed above the menu body.
  /// - [panelLayout]: 预设操作面板排版样式，默认 [ChatContextMenuPanelLayout.grid] / Layout mode of the built-in action panel.
  /// - [gridCrossAxisCount]: 宫格布局每行列数，默认 `4` / Number of columns per row in grid layout.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 更多按钮回调 / Optional callback for the `+` button on the reaction bar.
  /// - [menuBuilder]: 可选的自定义菜单内容构建器（可与 [reactions] 组合使用） / Optional custom menu body builder (combinable with [reactions]).
  /// - [style]: 菜单外观、角标与定位配置 / Visual shell, arrow, and positioning style configuration.
  /// - [barrierStyle]: 遮罩层颜色、毛玻璃、锚点镂空与按压缩放配置 / Barrier color, blur, cutout, and active scale configuration.
  /// - [animationConfig]: 过渡动画样式与时长配置 / Entrance and exit transition animation configuration.
  /// - [triggerConfig]: 手势触发方式、竞技场优先级与路由配置 / Trigger gestures, arena priority, and navigator configuration.
  /// - [tag]: 可选的业务唯一标识（如 `message.id`），配合 [groupController] 在万级列表中零开销调度 / Optional lightweight business tag (e.g. `message.id`) used with [groupController].
  /// - [groupController]: 可选的页面级单实例分组控制器 / Optional page-level shared group controller.
  /// - [controller]: 可选的单组件控制器 / Optional single-widget controller.
  /// - [onOpen]: 菜单打开时的回调 / Callback invoked when the menu opens.
  /// - [onClose]: 菜单关闭并回传结果时的回调 / Callback invoked when the menu closes with an optional result.
  const ChatContextMenu({
    super.key,
    required Widget this._child,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount = 4,
    this.onMoreReactionsTap,
    this.menuBuilder,
    this.style = const ChatContextMenuStyle(),
    this.barrierStyle = const ChatContextMenuBarrierStyle(),
    this.animationConfig = const ChatContextMenuAnimationConfig(),
    this.triggerConfig = const ChatContextMenuTriggerConfig.chatDefault(),
    this.tag,
    this.groupController,
    this.controller,
    this.onOpen,
    this.onClose,
  }) : _anchorBuilder = null,
       assert(
         actions != null || reactions != null || menuBuilder != null,
         'Provide at least one of actions, reactions, or menuBuilder.',
       );

  /// 兼容老版本三参构建器习惯的命名构造函数：`anchorBuilder(context, showMenu, hideMenu)`。
  ///
  /// Builder constructor compatible with the legacy 3-argument pattern: `anchorBuilder(context, showMenu, hideMenu)`.
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [anchorBuilder]: 接收 `(context, showMenu, hideMenu)` 的锚点构建器 / Anchor builder receiving `(context, showMenu, hideMenu)`.
  /// - [actions]: 可选的预设结构化操作项列表 / Optional structured action items.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式 / Layout mode of the built-in action panel.
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of columns per row in grid layout.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 更多按钮回调 / Optional `+` button callback.
  /// - [menuBuilder]: 可选的自定义菜单内容构建器 / Optional custom menu body builder.
  /// - [style]: 菜单外观、角标与定位配置 / Visual shell and positioning style configuration.
  /// - [barrierStyle]: 遮罩层样式、毛玻璃与锚点镂空配置 / Barrier style configuration.
  /// - [animationConfig]: 过渡动画配置 / Transition animation configuration.
  /// - [triggerConfig]: 触发手势与路由配置（默认关闭自动手势以交给 [anchorBuilder] 手动调用 `showMenu`） / Trigger configuration (automatic gestures disabled by default so [anchorBuilder] controls `showMenu`).
  /// - [tag]: 可选的业务唯一标识 / Optional business tag for [groupController].
  /// - [groupController]: 可选的页面级单实例分组控制器 / Optional page-level group controller.
  /// - [controller]: 可选的单组件控制器 / Optional single-widget controller.
  /// - [onOpen]: 菜单打开时的回调 / Callback invoked when the menu opens.
  /// - [onClose]: 菜单关闭时的回调 / Callback invoked when the menu closes.
  const ChatContextMenu.builder({
    super.key,
    required ContextMenuAnchorBuilder this._anchorBuilder,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount = 4,
    this.onMoreReactionsTap,
    this.menuBuilder,
    this.style = const ChatContextMenuStyle(),
    this.barrierStyle = const ChatContextMenuBarrierStyle(),
    this.animationConfig = const ChatContextMenuAnimationConfig(),
    this.triggerConfig = const ChatContextMenuTriggerConfig(
      enableLongPress: false,
      enableSecondaryTap: false,
      enableTap: false,
      enableDoubleTap: false,
    ),
    this.tag,
    this.groupController,
    this.controller,
    this.onOpen,
    this.onClose,
  }) : _child = null,
       assert(
         actions != null || reactions != null || menuBuilder != null,
         'Provide at least one of actions, reactions, or menuBuilder.',
       );

  final Widget? _child;
  final ContextMenuAnchorBuilder? _anchorBuilder;

  /// 结构化预设操作项列表。
  ///
  /// Structured built-in action items.
  final List<ChatContextMenuAction>? actions;

  /// Emoji 快速回应项列表。
  ///
  /// Quick emoji reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式。
  ///
  /// Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 宫格布局每行列数。
  ///
  /// Number of columns per row in grid layout.
  final int gridCrossAxisCount;

  /// 回应栏 `+` 更多按钮回调。
  ///
  /// Optional callback for the `+` button on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 自定义菜单内容构建器。
  ///
  /// Custom menu content builder.
  final ContextMenuBuilder? menuBuilder;

  /// 菜单外观、角标与定位样式配置。
  ///
  /// Menu visual shell, arrow, and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 遮罩层样式、模糊与锚点镂空配置。
  ///
  /// Barrier color, blur, anchor cutout, and active scale configuration.
  final ChatContextMenuBarrierStyle barrierStyle;

  /// 过渡动画配置。
  ///
  /// Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 触发手势与竞技场优先级配置。
  ///
  /// Gesture trigger and arena priority configuration.
  final ChatContextMenuTriggerConfig triggerConfig;

  /// 列表项唯一业务标识（配合 [groupController] 使用）。
  ///
  /// Lightweight business tag (e.g. message ID) used with [groupController].
  final Object? tag;

  /// 页面级单实例分组调度控制器。
  ///
  /// Page-level shared group controller.
  final ChatContextMenuGroupController? groupController;

  /// 可选单组件控制器（默认 `null`，不分配任何兜底控制器）。
  ///
  /// Optional single-widget controller (`null` by default; no fallback controller is allocated).
  final ChatContextMenuController? controller;

  /// 菜单打开时的回调。
  ///
  /// Callback invoked when the menu opens.
  final VoidCallback? onOpen;

  /// 菜单关闭时的回调。
  ///
  /// Callback invoked when the menu closes.
  final ValueChanged<Object?>? onClose;

  /// 在 [context] 所属子树内查找最近的 [ChatContextMenu] 并编程打开其菜单（零 `InheritedWidget` 节点开销）。
  ///
  /// Opens the nearest ancestor [ChatContextMenu] from [context] without requiring an `InheritedWidget`.
  ///
  /// **参数 / Parameters:**
  /// - [context]: 位于目标菜单子树内的构建上下文 / Build context inside the target [ChatContextMenu].
  /// - [pointerGlobalPosition]: 可选的全局指针坐标 / Optional global pointer position.
  ///
  /// **返回值 / Returns:**
  /// - 找到并成功打开返回 `true`，否则返回 `false` / `true` if found and opened, otherwise `false`.
  static bool show(BuildContext context, {Offset? pointerGlobalPosition}) {
    final _ChatContextMenuState? state = context.findAncestorStateOfType<_ChatContextMenuState>();
    if (state == null) return false;
    return state.show(pointerGlobalPosition: pointerGlobalPosition);
  }

  /// 在 [context] 所属子树内查找最近的 [ChatContextMenu] 并关闭其菜单。
  ///
  /// Dismisses the nearest ancestor [ChatContextMenu] from [context].
  ///
  /// **参数 / Parameters:**
  /// - [context]: 位于目标菜单子树内的构建上下文 / Build context inside the target [ChatContextMenu].
  /// - [result]: 可选的关闭回传值 / Optional result value passed to `onClose`.
  static void hide(BuildContext context, [Object? result]) {
    context.findAncestorStateOfType<_ChatContextMenuState>()?.dismiss(result: result);
  }

  @override
  State<ChatContextMenu> createState() => _ChatContextMenuState();
}

class _ChatContextMenuState extends State<ChatContextMenu> implements ChatContextMenuActiveClient {
  ChatContextRoute<Object?>? _route;
  Offset? _lastPointerDown;
  bool _isOpen = false;
  bool _isScaleRecovering = false;

  // Lazy on-demand gesture recognizers: stay null while idle in large lists.
  LongPressGestureRecognizer? _longPressRecognizer;
  TapGestureRecognizer? _secondaryTapRecognizer;
  TapGestureRecognizer? _primaryTapRecognizer;
  DoubleTapGestureRecognizer? _doubleTapRecognizer;

  @override
  bool get isActive => _isOpen;

  @override
  String get selectedText => '';

  @override
  void initState() {
    super.initState();
    widget.controller?.attach(this);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.attach(widget.tag!, this);
    }
  }

  @override
  void didUpdateWidget(ChatContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(this);
    }
    if (oldWidget.groupController != widget.groupController || oldWidget.tag != widget.tag) {
      if (oldWidget.groupController != null && oldWidget.tag != null) {
        oldWidget.groupController!.detach(oldWidget.tag!, this);
      }
      if (widget.groupController != null && widget.tag != null) {
        widget.groupController!.attach(widget.tag!, this);
      }
    }
    if (oldWidget.triggerConfig != widget.triggerConfig) {
      _disposeDisabledRecognizers();
    }
  }

  void _disposeDisabledRecognizers() {
    if (!widget.triggerConfig.enableLongPress) {
      _longPressRecognizer?.dispose();
      _longPressRecognizer = null;
    }
    if (!widget.triggerConfig.enableSecondaryTap) {
      _secondaryTapRecognizer?.dispose();
      _secondaryTapRecognizer = null;
    }
    if (!widget.triggerConfig.enableTap) {
      _primaryTapRecognizer?.dispose();
      _primaryTapRecognizer = null;
    }
    if (!widget.triggerConfig.enableDoubleTap) {
      _doubleTapRecognizer?.dispose();
      _doubleTapRecognizer = null;
    }
  }

  void _disposeAllRecognizers() {
    _longPressRecognizer?.dispose();
    _longPressRecognizer = null;
    _secondaryTapRecognizer?.dispose();
    _secondaryTapRecognizer = null;
    _primaryTapRecognizer?.dispose();
    _primaryTapRecognizer = null;
    _doubleTapRecognizer?.dispose();
    _doubleTapRecognizer = null;
  }

  void _handleTriggerPointerDown(PointerDownEvent event) {
    _lastPointerDown = event.position;
    final ChatContextMenuTriggerConfig config = widget.triggerConfig;
    if (!config.hasAnyGestureTrigger) return;

    final bool isSecondaryButton = (event.buttons & kSecondaryButton) != 0;
    if (isSecondaryButton) {
      if (config.enableSecondaryTap) {
        final TapGestureRecognizer recognizer = _secondaryTapRecognizer ??=
            TapGestureRecognizer(debugOwner: this)
              ..onSecondaryTapUp = (TapUpDetails details) {
                show(pointerGlobalPosition: details.globalPosition);
              };
        recognizer.addPointer(event);
      }
      return;
    }

    final bool isPrimaryOrTouch = (event.buttons & kPrimaryButton) != 0 || event.buttons == 0;
    if (!isPrimaryOrTouch) return;

    if (config.enableLongPress) {
      final LongPressGestureRecognizer recognizer = _longPressRecognizer ??=
          LongPressGestureRecognizer(debugOwner: this)
            ..onLongPressStart = (LongPressStartDetails details) {
              show(pointerGlobalPosition: details.globalPosition);
            };
      recognizer.addPointer(event);
    }

    if (config.enableTap) {
      final TapGestureRecognizer recognizer = _primaryTapRecognizer ??=
          TapGestureRecognizer(debugOwner: this)
            ..onTapUp = (TapUpDetails details) {
              show(pointerGlobalPosition: details.globalPosition);
            };
      recognizer.addPointer(event);
    }

    if (config.enableDoubleTap) {
      final DoubleTapGestureRecognizer recognizer = _doubleTapRecognizer ??=
          DoubleTapGestureRecognizer(debugOwner: this)
            ..onDoubleTapDown = (TapDownDetails details) {
              _lastPointerDown = details.globalPosition;
            }
            ..onDoubleTap = () {
              show(pointerGlobalPosition: _lastPointerDown);
            };
      recognizer.addPointer(event);
    }
  }

  void _showMenuFromBuilder() {
    show();
  }

  void _hideMenuFromBuilder() {
    dismiss();
  }

  @override
  bool show({Offset? pointerGlobalPosition}) {
    if (!mounted || _route != null) return false;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return false;

    final NavigatorState? navigator = Navigator.maybeOf(
      context,
      rootNavigator: widget.triggerConfig.useRootNavigator,
    );
    if (navigator == null) return false;

    if (widget.triggerConfig.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(this, closeOthers: true);
    }

    if (widget.triggerConfig.enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }

    final RenderObject? overlayRenderObject = navigator.overlay?.context.findRenderObject();
    final RenderBox? overlayBox = overlayRenderObject is RenderBox ? overlayRenderObject : null;

    final Offset offset = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final Rect rawWidgetRect = offset & renderBox.size;
    final Rect widgetRect = AnchorViewportClipper.clipForHole(
      context: context,
      anchorRect: rawWidgetRect,
      anchorRenderBox: renderBox,
      overlayBox: overlayBox,
    );

    final Offset? effectivePointerGlobal = pointerGlobalPosition ?? _lastPointerDown;
    final Offset? pointerInOverlay = effectivePointerGlobal == null
        ? null
        : (overlayBox?.globalToLocal(effectivePointerGlobal) ?? effectivePointerGlobal);
    final Rect? pointerRect = pointerInOverlay != null
        ? Rect.fromCenter(center: pointerInOverlay, width: 1, height: 1)
        : null;

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final Color resolvedBackgroundColor = widget.style.backgroundColor ?? theme.surfaceColor;
    final BorderRadius resolvedBorderRadius = widget.style.borderRadius ?? theme.borderRadius;
    final List<BoxShadow> resolvedShadows = widget.style.shadows ?? theme.shadows;
    final Color resolvedBarrierColor = widget.barrierStyle.barrierColor ?? theme.barrierColor;

    final Widget? customContent = widget.menuBuilder?.call(context, _hideMenuFromBuilder);
    final Widget menuContent = ChatContextMenuTheme(
      data: theme,
      child: ChatContextMenuCompositeSheet(
        actions: widget.actions,
        reactions: widget.reactions,
        panelLayout: widget.panelLayout,
        gridCrossAxisCount: widget.gridCrossAxisCount,
        onMoreReactionsTap: widget.onMoreReactionsTap,
        customContent: customContent,
        onDismiss: _hideMenuFromBuilder,
      ),
    );

    final ChatContextRoute<Object?> route = ChatContextRoute<Object?>(
      widgetRect: widgetRect,
      menuItems: menuContent,
      style: widget.style,
      barrierStyle: widget.barrierStyle,
      animationConfig: widget.animationConfig,
      resolvedBackgroundColor: resolvedBackgroundColor,
      resolvedBorderRadius: resolvedBorderRadius,
      resolvedShadows: resolvedShadows,
      resolvedBarrierColor: resolvedBarrierColor,
      pointerRect: pointerRect,
      requestFocus: widget.triggerConfig.requestFocus,
    );

    _route = route;
    _setOpenState(true);
    widget.onOpen?.call();

    navigator.push<Object?>(route).then((Object? result) {
      if (identical(_route, route)) {
        _route = null;
      }
      ChatContextMenuCoordinator.instance.deactivate(this);
      if (!mounted) return;
      _setOpenState(false);
      widget.onClose?.call(result);
    });

    return true;
  }

  @override
  void dismiss({Object? result}) {
    final ChatContextRoute<Object?>? route = _route;
    if (route == null) return;
    final NavigatorState? navigator = route.navigator;
    if (navigator == null) {
      _route = null;
      ChatContextMenuCoordinator.instance.deactivate(this);
      if (mounted) {
        _setOpenState(false);
      }
      return;
    }
    if (route.isCurrent) {
      navigator.pop<Object?>(result);
    } else if (route.isActive) {
      navigator.removeRoute(route);
    }
  }

  @override
  bool selectAll() => false;

  @override
  void clearSelection() => dismiss();

  void _setOpenState(bool open) {
    if (_isOpen == open) return;
    final bool needsScaleAnimation = widget.barrierStyle.activeAnchorScale != 1.0;
    if (needsScaleAnimation) {
      setState(() {
        _isOpen = open;
        if (!open) {
          _isScaleRecovering = true;
        }
      });
    } else {
      _isOpen = open;
    }
    widget.controller?.notifyOpenChanged(open);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.notifyActiveStateChanged(widget.tag!, open);
    }
  }

  @override
  void dispose() {
    ChatContextMenuCoordinator.instance.deactivate(this);
    widget.controller?.detach(this);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.detach(widget.tag!, this);
    }
    final ChatContextRoute<Object?>? route = _route;
    if (route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }
    _route = null;
    _disposeAllRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget resolvedChild = widget._anchorBuilder != null
        ? widget._anchorBuilder!(context, _showMenuFromBuilder, _hideMenuFromBuilder)
        : widget._child!;

    final bool shouldMountScale =
        widget.barrierStyle.activeAnchorScale != 1.0 && (_isOpen || _isScaleRecovering);

    final Widget triggerChild = shouldMountScale
        ? AnimatedScale(
            scale: _isOpen ? widget.barrierStyle.activeAnchorScale : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            onEnd: () {
              if (!_isOpen && _isScaleRecovering && mounted) {
                setState(() => _isScaleRecovering = false);
              }
            },
            child: resolvedChild,
          )
        : resolvedChild;

    return MenuTriggerListener(
      childHitBehavior: widget.triggerConfig.childHitBehavior,
      behavior: widget.triggerConfig.hitTestBehavior,
      onTriggerPointerDown: _handleTriggerPointerDown,
      child: triggerChild,
    );
  }
}
