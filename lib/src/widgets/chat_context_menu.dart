import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_controller.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_coordinator.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_group_controller.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/gesture/menu_lazy_gesture_dispatcher.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_listener.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_barrier_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_trigger_config.dart';
import 'package:chat_context_menu/src/route/chat_context_route.dart';
import 'package:chat_context_menu/src/route/chat_context_route_factory.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级聊天上下文菜单主组件：支持零侵入包裹任意 `Button` 或气泡、全链路闲置零分配、页面级 `tag` 调度、预设操作面板与独立悬浮 Emoji 回应栏、双向角标定位、毛玻璃模糊、超长自适应/限高滚动预览与渲染层同步缩放遮罩锚点镂空。
///
/// Enterprise chat context menu widget with zero-intrusion gesture-arena wrapping, zero-allocation idle fast-path, page-level tag orchestration, built-in action panels & floating emoji reactions, directional arrows, frosted glass, oversized adaptive/preview modes, and render-layer synchronized anchor barrier cutouts.
class ChatContextMenu extends StatefulWidget {
  /// 创建一个直接包裹 [child] 的上下文菜单组件。
  ///
  /// Creates a [ChatContextMenu] wrapping [child] directly.
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [child]: 被零侵入包裹的锚点子组件 / Anchor child widget wrapped with zero intrusion.
  /// - [actions]: 可选结构化预设操作项列表 / Optional structured built-in action items.
  /// - [reactions]: 可选独立悬浮 Emoji 快速回应项列表 / Optional floating emoji reaction items.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数；为 `null` 时继承主题 / Number of columns per row in grid layout; inherits theme when null.
  /// - [submenuMode]: 可选二级子菜单呈现模式；为 `null` 时继承主题 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme.submenuMode` when null.
  /// - [onMoreReactionsTap]: 可选回应栏 `+` 更多按钮回调 / Optional callback for the `+` button on the reaction bar.
  /// - [menuBuilder]: 可选自定义菜单内容构建器 / Optional custom menu content builder.
  /// - [previewBuilder]: 可选超长锚点限高可滚动预览卡片构建器（仅当外部空间不足时启用） / Optional height-capped scrollable preview card builder activated only when an oversized anchor lacks external space.
  /// - [style]: 菜单外观、角标与定位样式配置 / Menu shell, arrow, and positioning style configuration.
  /// - [barrierStyle]: 遮罩颜色、模糊、锚点镂空与激活缩放配置 / Barrier color, blur, anchor cutout, and active scale configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Transition animation configuration.
  /// - [triggerConfig]: 触发手势与竞技场优先级配置 / Gesture trigger and arena priority configuration.
  /// - [tag]: 列表项唯一业务标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  /// - [groupController]: 页面级单实例分组调度控制器 / Page-level shared group controller.
  /// - [controller]: 可选单组件控制器（默认 `null`） / Optional single-widget controller (`null` by default).
  /// - [onOpen]: 菜单打开时的回调 / Callback invoked when the menu opens.
  /// - [onClose]: 菜单关闭时的回调 / Callback invoked when the menu closes.
  const ChatContextMenu({
    super.key,
    required Widget this._child,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.menuBuilder,
    this.previewBuilder,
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
  /// Legacy 3-argument builder constructor: `anchorBuilder(context, showMenu, hideMenu)`.
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [anchorBuilder]: 三参锚点构建器回调 / 3-argument anchor builder callback.
  /// - [actions]: 可选结构化预设操作项列表 / Optional structured built-in action items.
  /// - [reactions]: 可选独立悬浮 Emoji 快速回应项列表 / Optional floating emoji reaction items.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数；为 `null` 时继承主题 / Number of columns per row in grid layout; inherits theme when null.
  /// - [submenuMode]: 可选二级子菜单呈现模式；为 `null` 时继承主题 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme.submenuMode` when null.
  /// - [onMoreReactionsTap]: 可选回应栏 `+` 更多按钮回调 / Optional callback for the `+` button on the reaction bar.
  /// - [menuBuilder]: 可选自定义菜单内容构建器 / Optional custom menu content builder.
  /// - [previewBuilder]: 可选超长锚点限高可滚动预览卡片构建器（仅当外部空间不足时启用） / Optional height-capped scrollable preview card builder activated only when an oversized anchor lacks external space.
  /// - [style]: 菜单外观、角标与定位样式配置 / Menu shell, arrow, and positioning style configuration.
  /// - [barrierStyle]: 遮罩颜色、模糊、锚点镂空与激活缩放配置 / Barrier color, blur, anchor cutout, and active scale configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Transition animation configuration.
  /// - [triggerConfig]: 触发手势与竞技场优先级配置（默认禁用自动手势） / Gesture trigger config (automatic gestures disabled by default).
  /// - [tag]: 列表项唯一业务标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  /// - [groupController]: 页面级单实例分组调度控制器 / Page-level shared group controller.
  /// - [controller]: 可选单组件控制器（默认 `null`） / Optional single-widget controller (`null` by default).
  /// - [onOpen]: 菜单打开时的回调 / Callback invoked when the menu opens.
  /// - [onClose]: 菜单关闭时的回调 / Callback invoked when the menu closes.
  const ChatContextMenu.builder({
    super.key,
    required ContextMenuAnchorBuilder this._anchorBuilder,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.menuBuilder,
    this.previewBuilder,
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

  /// 直接包裹的子锚点组件 / Directly wrapped anchor child widget.
  final Widget? _child;

  /// 老版本三参锚点构建器回调 / Legacy 3-argument anchor builder callback.
  final ContextMenuAnchorBuilder? _anchorBuilder;

  /// 结构化预设操作项列表 / Structured built-in action items.
  final List<ChatContextMenuAction>? actions;

  /// Emoji 快速回应项列表 / Quick emoji reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 宫格布局每行列数；为 `null` 时继承主题 `panelTheme.gridCrossAxisCount` / Number of columns per row in grid layout; inherits `panelTheme.gridCrossAxisCount` when null.
  final int? gridCrossAxisCount;

  /// 可选二级子菜单呈现模式；为 `null` 时继承主题 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme.submenuMode` when null.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 回应栏 `+` 更多按钮回调 / Optional callback for the `+` button on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 自定义菜单内容构建器 / Optional custom menu content builder.
  final ContextMenuBuilder? menuBuilder;

  /// 可选超长锚点限高可滚动预览卡片构建器 / Optional scrollable preview card builder for oversized anchors.
  final ContextMenuPreviewBuilder? previewBuilder;

  /// 菜单外观、角标与定位样式配置 / Menu visual shell, arrow, and positioning style configuration.
  final ChatContextMenuStyle style;

  /// 遮罩层样式、模糊与锚点镂空配置 / Barrier color, blur, anchor cutout, and active scale configuration.
  final ChatContextMenuBarrierStyle barrierStyle;

  /// 过渡动画配置 / Transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 触发手势与竞技场优先级配置 / Gesture trigger and arena priority configuration.
  final ChatContextMenuTriggerConfig triggerConfig;

  /// 列表项唯一业务标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  final Object? tag;

  /// 页面级单实例分组调度控制器 / Page-level shared group controller.
  final ChatContextMenuGroupController? groupController;

  /// 可选单组件控制器（默认 `null`，不分配兜底控制器） / Optional single-widget controller (`null` by default).
  final ChatContextMenuController? controller;

  /// 菜单打开时的回调 / Callback invoked when the menu opens.
  final VoidCallback? onOpen;

  /// 菜单关闭时的回调 / Callback invoked when the menu closes.
  final ValueChanged<Object?>? onClose;

  /// 在 [context] 所属子树内查找最近的 [ChatContextMenu] 并编程打开其菜单。
  ///
  /// Opens the nearest ancestor [ChatContextMenu] from [context].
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

/// [ChatContextMenu] 的状态实现，负责路由调度、控制器绑定、渲染层同步缩放透传与按需手势分发。
///
/// State for [ChatContextMenu], managing route presentation, controller attachment, render-layer scale forwarding, and lazy gesture dispatch.
class _ChatContextMenuState extends State<ChatContextMenu> implements ChatContextMenuActiveClient {
  /// 当前已推入的模态菜单路由 / Currently pushed modal menu route, or `null` when closed.
  ChatContextRoute<Object?>? _route;

  /// 懒加载手势分发器 / Lazy gesture recognizer dispatcher (allocates zero recognizers while idle).
  MenuLazyGestureDispatcher? _gestureDispatcher;

  /// 当前菜单是否处于打开态 / Whether the context menu is currently open.
  bool _isOpen = false;

  /// 正在驱动锚点渲染层中心缩放的单源路由动画 / Single-source route animation driving render-layer anchor scaling.
  Animation<double>? _activeAnchorScaleAnimation;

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
      _gestureDispatcher?.syncConfig(widget.triggerConfig);
    }
  }

  /// 将底层按压事件交给懒加载分发器 / Forwards raw pointer-down events to [_gestureDispatcher].
  ///
  /// **参数 / Parameters:**
  /// - [event]: 原始指针按下事件 / Raw pointer-down event.
  void _handleTriggerPointerDown(PointerDownEvent event) {
    final MenuLazyGestureDispatcher dispatcher = _gestureDispatcher ??= MenuLazyGestureDispatcher(
      debugOwner: this,
      onTrigger: (Offset? pos) => show(pointerGlobalPosition: pos),
    );
    dispatcher.handlePointerDown(event, widget.triggerConfig);
  }

  /// 提供给 `ChatContextMenu.builder` 的打开回调 / Zero-argument show callback for `.builder`.
  void _showMenuFromBuilder() => show();

  /// 提供给 `ChatContextMenu.builder` 与菜单面板的关闭回调 / Zero-argument dismiss callback.
  void _hideMenuFromBuilder() => dismiss();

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

    final ChatContextRoute<Object?> route = ChatContextRouteFactory.createRoute(
      context: context,
      renderBox: renderBox,
      navigator: navigator,
      widget: widget,
      pointerGlobalPosition: pointerGlobalPosition ?? _gestureDispatcher?.lastPointerDown,
      onDismiss: _hideMenuFromBuilder,
    );

    _route = route;
    _setOpenState(true);
    widget.onOpen?.call();

    final Future<Object?> routeFuture = navigator.push<Object?>(route);
    final Animation<double>? scaleAnim = route.anchorScaleAnimation;
    if (scaleAnim != null) {
      setState(() => _activeAnchorScaleAnimation = scaleAnim);
      route.completed.whenComplete(() {
        if (mounted && identical(_activeAnchorScaleAnimation, scaleAnim)) {
          setState(() => _activeAnchorScaleAnimation = null);
        }
      });
    }

    routeFuture.then((Object? result) {
      if (identical(_route, route)) _route = null;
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
      if (mounted) _setOpenState(false);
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

  /// 更新打开状态并同步至控制器 / Updates [_isOpen] and notifies controllers.
  ///
  /// **参数 / Parameters:**
  /// - [open]: 最新的打开状态 / Updated open state.
  void _setOpenState(bool open) {
    if (_isOpen == open) return;
    _isOpen = open;
    widget.controller?.notifyOpenChanged(open);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.notifyActiveStateChanged(widget.tag!, open);
    }
  }

  @override
  void dispose() {
    ChatContextMenuCoordinator.instance.deactivate(this);
    widget.controller?.detach(this, notify: false);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.detach(widget.tag!, this, notify: false);
    }
    final ChatContextRoute<Object?>? route = _route;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
    _route = null;
    _activeAnchorScaleAnimation = null;
    _gestureDispatcher?.dispose();
    _gestureDispatcher = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget resolvedChild = widget._anchorBuilder != null
        ? widget._anchorBuilder!(context, _showMenuFromBuilder, _hideMenuFromBuilder)
        : widget._child!;

    return MenuTriggerListener(
      childHitBehavior: widget.triggerConfig.childHitBehavior,
      behavior: widget.triggerConfig.hitTestBehavior,
      scaleAnimation: _activeAnchorScaleAnimation,
      onTriggerPointerDown: _handleTriggerPointerDown,
      child: resolvedChild,
    );
  }
}
