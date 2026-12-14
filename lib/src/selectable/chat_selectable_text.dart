import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_coordinator.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_group_controller.dart';
import 'package:chat_context_menu/src/controllers/chat_selectable_text_controller.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/chat_selectable_selection_style.dart';
import 'package:chat_context_menu/src/selectable/selectable_coordinator_bundle.dart';
import 'package:chat_context_menu/src/selectable/selectable_selection_session.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_rich_text_content.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级高性能可选择纯文本与富文本组件：闲置零分配，激活时按需挂载并在关闭或滑出视口时完整回收。
///
/// Enterprise high-performance selectable plain and rich text widget with zero idle allocations and full resource reclamation on dismiss or deactivation.
class ChatSelectableText extends StatefulWidget {
  /// 创建一个纯文本可选择组件。
  ///
  /// Creates a plain-text [ChatSelectableText].
  ///
  /// **参数 / Parameters:**
  /// - [data]: 要展示的纯文本字符串 / Plain text string to display.
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [style]: 可选文本基础样式 / Optional base text style.
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 可选文本排版方向 / Optional text direction.
  /// - [maxLines]: 可选最大行数 / Optional maximum number of lines.
  /// - [overflow]: 文本溢出处理方式 / Text overflow behavior.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度计算基准 / Text width basis.
  /// - [textHeightBehavior]: 可选行高行为 / Optional text height behavior.
  /// - [strutStyle]: 可选支柱行高样式 / Optional strut style.
  /// - [locale]: 可选区域设置 / Optional locale.
  /// - [softWrap]: 是否允许自动换行 / Whether text soft-wraps.
  /// - [menuBuilder]: 可选自定义选区菜单构建器 / Optional custom selection menu builder.
  /// - [actionsBuilder]: 可选动态结构化操作项构建器 / Optional dynamic structured actions builder.
  /// - [reactions]: 可选 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of grid columns when using grid layout.
  /// - [onMoreReactionsTap]: 可选回应栏 `+` 更多按钮回调 / Optional `+` button callback on the reaction bar.
  /// - [menuStyle]: 菜单外壳、角标与定位样式配置 / Menu shell, arrow, and positioning style configuration.
  /// - [selectionStyle]: 选区高亮、手柄、边缘滚动、放大镜与快捷键配置 / Selection highlight, handles, auto-scroll, magnifier, and shortcuts configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Menu transition animation configuration.
  /// - [tag]: 列表项唯一业务标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  /// - [groupController]: 页面级单实例分组调度控制器 / Page-level shared group controller.
  /// - [controller]: 可选单文本控制器（默认 `null`） / Optional single-widget controller (`null` by default).
  /// - [onSelectionChanged]: 选中文本变化回调 / Callback invoked when selected text changes.
  /// - [onMenuClosed]: 选区与菜单关闭回调 / Callback invoked when selection mode exits.
  const ChatSelectableText(
    String this.data, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textScaler = TextScaler.noScaling,
    this.textWidthBasis = TextWidthBasis.parent,
    this.textHeightBehavior,
    this.strutStyle,
    this.locale,
    this.softWrap = true,
    this.menuBuilder,
    this.actionsBuilder,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.horizontalBar,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.menuStyle = const ChatContextMenuStyle(spacing: 0.0, topPadding: 0.0),
    this.selectionStyle = const ChatSelectableSelectionStyle(),
    this.animationConfig = const ChatContextMenuAnimationConfig(),
    this.tag,
    this.groupController,
    this.controller,
    this.onSelectionChanged,
    this.onMenuClosed,
  }) : textSpan = null;

  /// 创建一个支持富文本、超链接与 `WidgetSpan` 的可选择组件。
  ///
  /// Creates a rich-text [ChatSelectableText].
  ///
  /// **参数 / Parameters:**
  /// - [textSpan]: 富文本节点树 / Rich text [InlineSpan] tree.
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [style]: 可选文本基础样式 / Optional base text style.
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 可选文本排版方向 / Optional text direction.
  /// - [maxLines]: 可选最大行数 / Optional maximum number of lines.
  /// - [overflow]: 文本溢出处理方式 / Text overflow behavior.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度计算基准 / Text width basis.
  /// - [textHeightBehavior]: 可选行高行为 / Optional text height behavior.
  /// - [strutStyle]: 可选支柱行高样式 / Optional strut style.
  /// - [locale]: 可选区域设置 / Optional locale.
  /// - [softWrap]: 是否允许自动换行 / Whether text soft-wraps.
  /// - [menuBuilder]: 可选自定义选区菜单构建器 / Optional custom selection menu builder.
  /// - [actionsBuilder]: 可选动态结构化操作项构建器 / Optional dynamic structured actions builder.
  /// - [reactions]: 可选 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of grid columns when using grid layout.
  /// - [onMoreReactionsTap]: 可选回应栏 `+` 更多按钮回调 / Optional `+` button callback on the reaction bar.
  /// - [menuStyle]: 菜单外壳、角标与定位样式配置 / Menu shell, arrow, and positioning style configuration.
  /// - [selectionStyle]: 选区高亮、手柄、边缘滚动、放大镜与快捷键配置 / Selection highlight, handles, auto-scroll, magnifier, and shortcuts configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Menu transition animation configuration.
  /// - [tag]: 列表项唯一业务标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  /// - [groupController]: 页面级单实例分组调度控制器 / Page-level shared group controller.
  /// - [controller]: 可选单文本控制器（默认 `null`） / Optional single-widget controller (`null` by default).
  /// - [onSelectionChanged]: 选中文本变化回调 / Callback invoked when selected text changes.
  /// - [onMenuClosed]: 选区与菜单关闭回调 / Callback invoked when selection mode exits.
  const ChatSelectableText.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textScaler = TextScaler.noScaling,
    this.textWidthBasis = TextWidthBasis.parent,
    this.textHeightBehavior,
    this.strutStyle,
    this.locale,
    this.softWrap = true,
    this.menuBuilder,
    this.actionsBuilder,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.horizontalBar,
    this.gridCrossAxisCount,
    this.submenuMode,
    this.onMoreReactionsTap,
    this.menuStyle = const ChatContextMenuStyle(spacing: 0.0, topPadding: 0.0),
    this.selectionStyle = const ChatSelectableSelectionStyle(),
    this.animationConfig = const ChatContextMenuAnimationConfig(),
    this.tag,
    this.groupController,
    this.controller,
    this.onSelectionChanged,
    this.onMenuClosed,
  }) : data = null;

  /// 纯文本数据 / Plain text data (`null` when using `.rich`).
  final String? data;

  /// 富文本节点树 / Rich text [InlineSpan] tree (`null` when using plain [data]).
  final InlineSpan? textSpan;

  /// 文本基础样式 / Optional base text style.
  final TextStyle? style;

  /// 文本对齐方式 / Text alignment.
  final TextAlign textAlign;

  /// 文本方向 / Optional text direction.
  final TextDirection? textDirection;

  /// 最大行数 / Optional maximum line count.
  final int? maxLines;

  /// 文本溢出处理方式 / Text overflow behavior.
  final TextOverflow overflow;

  /// 文本缩放器 / Text scaler.
  final TextScaler textScaler;

  /// 文本宽度计算基准 / Text width basis.
  final TextWidthBasis textWidthBasis;

  /// 行高行为 / Optional text height behavior.
  final TextHeightBehavior? textHeightBehavior;

  /// 支柱样式 / Optional strut style.
  final StrutStyle? strutStyle;

  /// 区域设置 / Optional locale.
  final Locale? locale;

  /// 是否自动换行 / Whether text soft-wraps.
  final bool softWrap;

  /// 自定义选区菜单构建器 / Optional custom selection menu builder.
  final SelectableTextMenuBuilder? menuBuilder;

  /// 动态结构化操作项构建器 / Optional dynamic structured actions builder.
  final SelectableTextActionsBuilder? actionsBuilder;

  /// Emoji 快速回应项列表 / Optional quick emoji reactions.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 宫格布局每行列数；为 `null` 时继承主题 `panelTheme.gridCrossAxisCount` / Grid column count when using grid layout; inherits `panelTheme.gridCrossAxisCount` when null.
  final int? gridCrossAxisCount;

  /// 可选二级子菜单呈现模式；为 `null` 时继承主题 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme.submenuMode` when null.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 回应栏 `+` 按钮回调 / Optional `+` callback on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 菜单外壳与定位样式配置 / Menu shell, arrow, and positioning style configuration.
  final ChatContextMenuStyle menuStyle;

  /// 选区高亮、手柄、边缘滚动、放大镜与快捷键配置 / Selection highlight, handles, auto-scroll, magnifier, and shortcuts configuration.
  final ChatSelectableSelectionStyle selectionStyle;

  /// 菜单过渡动画配置 / Menu transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 列表项业务唯一标识（配合 [groupController] 使用） / Lightweight business tag used with [groupController].
  final Object? tag;

  /// 页面级单实例分组调度控制器 / Page-level shared group controller.
  final ChatContextMenuGroupController? groupController;

  /// 可选单文本控制器 / Optional single-widget controller (`null` by default).
  final ChatSelectableTextController? controller;

  /// 选中文本变化时的回调 / Callback invoked when selected text changes.
  final ValueChanged<String>? onSelectionChanged;

  /// 选区与菜单关闭时的回调 / Callback invoked when selection mode exits.
  final VoidCallback? onMenuClosed;

  @override
  State<ChatSelectableText> createState() => _ChatSelectableTextState();
}

/// [ChatSelectableText] 的状态实现，负责生命周期桥接、控制器同步、延迟释放 [FocusNode] 与视图组装。
///
/// State for [ChatSelectableText], managing lifecycle bridging, controller syncing, deferred [FocusNode] disposal, and view assembly.
class _ChatSelectableTextState extends State<ChatSelectableText>
    with TickerProviderStateMixin
    implements ChatContextMenuActiveClient {
  /// 文本排版引擎 / Text layout and UTF-16 boundary engine.
  final SelectableTextLayoutEngine _engine = SelectableTextLayoutEngine();

  /// 待在子组件 `Focus` 完成卸载后安全销毁的焦点节点队列 / Focus nodes queued for deferred disposal after child `Focus` unmounts.
  final List<FocusNode> _pendingFocusNodesToDispose = <FocusNode>[];

  /// 惰性协调器容器 / Lazy coordinator bundle.
  late final SelectableCoordinatorBundle _bundle;

  /// 激活态 [FocusNode] / Active [FocusNode] for keyboard shortcuts.
  FocusNode? _focusNode;

  /// 当前是否处于选区激活态 / Whether selection mode is currently active.
  bool _isActive = false;

  @override
  bool get isActive => _isActive;

  @override
  String get selectedText => _bundle.selectedText;

  @override
  void initState() {
    super.initState();
    _bundle = SelectableCoordinatorBundle(
      vsync: this,
      client: this,
      engine: _engine,
      getWidget: () => widget,
      getContext: () => context,
      isMounted: () => mounted,
      isActive: () => _isActive,
      setActive: (bool active) => _isActive = active,
      syncEngineConfig: _syncEngineConfig,
      ensureLayout: _ensureLayoutFromRenderBox,
      getTextGlobalOffset: _getTextGlobalOffset,
      requestRebuild: () {
        if (mounted) setState(() {});
      },
      notifyControllers: () => _notifyControllers(notify: true),
      onDeactivate: _deactivateSelection,
      onHideMenu: _hideMenu,
      onSelectAll: selectAll,
    );
    widget.controller?.attach(this);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.attach(widget.tag!, this);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_syncEngineConfig() && _isActive) _bundle.ensureSession().reconcileAfterChange();
  }

  @override
  void didUpdateWidget(ChatSelectableText oldWidget) {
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
    if (_syncEngineConfig() && _isActive) _bundle.ensureSession().reconcileAfterChange();
  }

  /// 同步文本配置至排版引擎 / Syncs text configuration into [_engine].
  ///
  /// **返回值 / Returns:**
  /// - 配置是否发生变化 / `true` if layout configuration changed.
  bool _syncEngineConfig() {
    final TextDirection td =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    return _engine.updateConfiguration(
      textSpan: SelectableRichTextContent.resolveEffectiveSpan(
        context,
        data: widget.data,
        textSpan: widget.textSpan,
        style: widget.style,
      ),
      textAlign: widget.textAlign,
      textDirection: td,
      maxLines: widget.maxLines,
      textScaler: widget.textScaler,
      textWidthBasis: widget.textWidthBasis,
      textHeightBehavior: widget.textHeightBehavior,
      strutStyle: widget.strutStyle,
      locale: widget.locale,
    );
  }

  /// 按当前 [RenderBox] 宽度触发排版 / Ensures [_engine] is laid out for the current box width.
  ///
  /// **返回值 / Returns:**
  /// - 排版是否成功 / `true` if layout succeeded.
  bool _ensureLayoutFromRenderBox() {
    if (!mounted) return false;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return false;
    return _engine.ensureLayout(renderBox.size.width);
  }

  /// 获取当前文本全局左上角坐标 / Returns the text widget's global origin.
  ///
  /// **返回值 / Returns:**
  /// - 全局左上角偏移量 / Global origin [Offset].
  Offset _getTextGlobalOffset() {
    if (!mounted) return Offset.zero;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    return (renderBox != null && renderBox.attached)
        ? renderBox.localToGlobal(Offset.zero)
        : Offset.zero;
  }

  /// 带退场动画关闭菜单 / Dismisses the menu with reverse animation.
  void _hideMenu() => _bundle.hideMenuWithAnimation(_deactivateSelection);

  /// 退出激活态并触发重建 / Exits selection mode and triggers rebuild.
  void _deactivateSelection() {
    if (!_isActive && !_bundle.hasActiveEntries) return;
    _cleanupSilently(notifyClosed: true, notifyControllers: true);
    if (mounted) setState(() {});
  }

  /// 静默清理全部激活态资源，延迟释放 [FocusNode] 并在锁树期跳过同步通知。
  ///
  /// Reclaims active resources with deferred [FocusNode] disposal and optional controller notification suppression during tree lock.
  ///
  /// **参数 / Parameters:**
  /// - [notifyClosed]: 是否触发 `onMenuClosed` 回调 / Whether to invoke `onMenuClosed`.
  /// - [notifyControllers]: 是否通知控制器监听者（在 `deactivate`/`dispose` 期间传 `false`） / Whether to notify controller listeners (`false` in `deactivate`/`dispose`).
  void _cleanupSilently({required bool notifyClosed, bool notifyControllers = true}) {
    final bool wasActive = _isActive;
    _isActive = false;
    _bundle.cleanupActive();
    _engine.releasePainter();
    _scheduleFocusNodeDisposal();
    ChatContextMenuCoordinator.instance.deactivate(this);
    _notifyControllers(notify: notifyControllers);
    if (notifyClosed && wasActive) widget.onMenuClosed?.call();
  }

  /// 先取消焦点再延后至帧末销毁当前 [_focusNode]，防止子组件 `Focus` 卸载前访问已销毁节点。
  ///
  /// Unfocuses and schedules post-frame disposal of [_focusNode] so child `Focus` widgets cleanly remove listeners before disposal.
  void _scheduleFocusNodeDisposal() {
    final FocusNode? node = _focusNode;
    if (node == null) return;
    node.unfocus();
    _focusNode = null;
    _pendingFocusNodesToDispose.add(node);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pendingFocusNodesToDispose.remove(node)) node.dispose();
    });
  }

  /// 同步状态至绑定控制器 / Syncs selection state to attached controllers.
  ///
  /// **参数 / Parameters:**
  /// - [notify]: 是否通知监听者 / Whether to notify listeners.
  void _notifyControllers({required bool notify}) {
    widget.controller?.notifySelectionStateChanged(
      isActive: _isActive,
      selection: _bundle.selection,
      selectedText: selectedText,
      notify: notify,
    );
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.notifyActiveStateChanged(widget.tag!, _isActive, notify: notify);
    }
  }

  /// 复制选中文本至剪贴板并关闭选区 / Copies selected text to clipboard and dismisses selection.
  void _copySelectedText() {
    final String text = selectedText;
    if (text.isNotEmpty) Clipboard.setData(ClipboardData(text: text));
    _hideMenu();
  }

  @override
  bool show({Offset? pointerGlobalPosition}) {
    if (pointerGlobalPosition != null) {
      _bundle.ensureSession().activationGlobalPosition = pointerGlobalPosition;
    }
    return selectAll();
  }

  @override
  void dismiss({Object? result}) => clearSelection();

  @override
  bool selectAll() {
    if (!mounted) return false;
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return false;
    final TextSelection all = _engine.selectAllRange();
    if (all.isCollapsed) return false;
    final SelectableSelectionSession session = _bundle.ensureSession();
    if (_isActive) {
      session.updateSelection(all);
    } else {
      session.setActiveSelection(all);
    }
    return true;
  }

  @override
  void clearSelection() => _deactivateSelection();

  @override
  void deactivate() {
    _cleanupSilently(notifyClosed: false, notifyControllers: false);
    super.deactivate();
  }

  @override
  void dispose() {
    _cleanupSilently(notifyClosed: false, notifyControllers: false);
    widget.controller?.detach(this, notify: false);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.detach(widget.tag!, this, notify: false);
    }
    _bundle.dispose();
    _engine.dispose();
    super.dispose();
    for (final FocusNode node in _pendingFocusNodesToDispose) {
      node.dispose();
    }
    _pendingFocusNodesToDispose.clear();
  }

  @override
  Widget build(BuildContext context) {
    final InlineSpan effectiveSpan = SelectableRichTextContent.resolveEffectiveSpan(
      context,
      data: widget.data,
      textSpan: widget.textSpan,
      style: widget.style,
    );
    final TextDirection textDirection =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    final String plainText = widget.data ?? effectiveSpan.toPlainText(includePlaceholders: false);

    return SelectableRichTextContent(
      effectiveSpan: effectiveSpan,
      plainText: plainText,
      textAlign: widget.textAlign,
      textDirection: textDirection,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      textScaler: widget.textScaler,
      textWidthBasis: widget.textWidthBasis,
      textHeightBehavior: widget.textHeightBehavior,
      strutStyle: widget.strutStyle,
      locale: widget.locale,
      softWrap: widget.softWrap,
      isActive: _isActive,
      engine: _engine,
      selection: _bundle.selection,
      selectionColor: widget.selectionStyle.selectionColor,
      layerLink: _isActive ? _bundle.ensureLayerLink() : null,
      enableKeyboardShortcuts: widget.selectionStyle.enableKeyboardShortcuts,
      focusNode: _isActive && widget.selectionStyle.enableKeyboardShortcuts
          ? (_focusNode ??= FocusNode(debugLabel: 'ChatSelectableText'))
          : null,
      onTriggerPointerDown: _bundle.handlePointerDown,
      onCopy: _copySelectedText,
      onSelectAll: selectAll,
      onDismiss: _hideMenu,
    );
  }
}
