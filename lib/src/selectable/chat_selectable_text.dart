import 'dart:math';

import 'package:chat_context_menu/src/controllers/chat_context_menu_active_client.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_coordinator.dart';
import 'package:chat_context_menu/src/controllers/chat_context_menu_group_controller.dart';
import 'package:chat_context_menu/src/controllers/chat_selectable_text_controller.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_listener.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_animation_config.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/models/chat_selectable_selection_style.dart';
import 'package:chat_context_menu/src/selectable/selectable_gesture_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_overlay_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_scroll_coordinator.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/selection_highlight_painter.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_active_shortcuts_scope.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级高性能可选择纯文本与富文本组件：闲置零分配，激活时按需挂载并在关闭或滑出视口时完整回收。
///
/// Enterprise high-performance selectable plain and rich text widget with zero idle allocations and full resource reclamation on dismiss or deactivation.
class ChatSelectableText extends StatefulWidget {
  /// 创建一个纯文本可选择组件 / Creates a plain-text [ChatSelectableText].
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
    this.gridCrossAxisCount = 4,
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

  /// 创建一个支持富文本、超链接与 `WidgetSpan` 的可选择组件 / Creates a rich-text [ChatSelectableText].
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
    this.gridCrossAxisCount = 4,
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

  /// 宫格布局每行列数 / Grid column count when using grid layout.
  final int gridCrossAxisCount;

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

/// [ChatSelectableText] 的状态实现，协调排版引擎、手势、浮层与滚动协调器。
///
/// State for [ChatSelectableText], coordinating layout, lazy gesture dispatch, overlays, and scrolling.
class _ChatSelectableTextState extends State<ChatSelectableText>
    with TickerProviderStateMixin
    implements ChatContextMenuActiveClient {
  /// 文本排版引擎 / Text layout and UTF-16 boundary engine.
  final SelectableTextLayoutEngine _engine = SelectableTextLayoutEngine();

  /// 浮层生命周期协调器 / Lazily initialized overlay coordinator.
  SelectableOverlayCoordinator? _overlay;

  /// 多端手势协调器 / Lazily initialized gesture coordinator.
  SelectableGestureCoordinator? _gestures;

  /// 滚动监听与边缘自动滚动协调器 / Lazily initialized scroll coordinator.
  SelectableScrollCoordinator? _scroll;

  /// 激活态 [LayerLink] / Active [LayerLink] anchoring selection handles.
  LayerLink? _layerLink;

  /// 激活态 [FocusNode] / Active [FocusNode] for keyboard shortcuts.
  FocusNode? _focusNode;

  /// 当前选区范围 / Current text selection range.
  TextSelection _selection = const TextSelection.collapsed(offset: -1);

  /// 当前是否处于选区激活态 / Whether selection mode is currently active.
  bool _isActive = false;

  /// 激活或拖拽时的全局指针坐标 / Global pointer position of activation or drag.
  Offset? _activationGlobalPosition;

  /// 当前手柄拖拽的全局坐标 / Current global pointer position during a handle drag.
  Offset? _dragGlobalPosition;

  /// 是否正在拖拽起始端手柄 / Whether dragging the base handle.
  bool _isDraggingBase = false;

  /// 是否正在拖拽结束端手柄 / Whether dragging the extent handle.
  bool _isDraggingExtent = false;

  /// 最近一次手柄拖拽是否为起始端手柄 / Whether the latest handle drag targeted the base handle.
  bool _lastDragIsBase = false;

  /// 鼠标划选起始字符偏移量 / Base character offset during mouse drag selection.
  int? _mouseDragBaseOffset;

  @override
  bool get isActive => _isActive;

  @override
  String get selectedText => _engine.extractText(_selection);

  @override
  void initState() {
    super.initState();
    widget.controller?.attach(this);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.attach(widget.tag!, this);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_syncEngineConfig() && _isActive) _reconcileActiveSelectionAfterChange();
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
    if (_syncEngineConfig() && _isActive) _reconcileActiveSelectionAfterChange();
  }

  /// 按需获取滚动协调器 / Returns the lazily instantiated [SelectableScrollCoordinator].
  SelectableScrollCoordinator _ensureScroll() {
    return _scroll ??= SelectableScrollCoordinator(
      vsync: this,
      getContext: () => context,
      isMounted: () => mounted,
      isActive: () => _isActive,
      onScrollStarted: () {
        _overlay?.removeHandleEntries();
        _overlay?.removeMagnifierEntry();
        _overlay?.removeMenuEntry();
      },
      onScrollStopped: () {
        _ensureLayoutFromRenderBox();
        _ensureOverlay()
          ..showHandles()
          ..showMenu();
        if (mounted) setState(() {});
      },
      onAutoScrolled: () {
        final Offset? dragPos = _dragGlobalPosition;
        if (dragPos != null && mounted && _isActive) {
          _updateSelectionFromDrag(dragPos, _lastDragIsBase);
        }
      },
    );
  }

  /// 按需获取浮层协调器 / Returns the lazily instantiated [SelectableOverlayCoordinator].
  SelectableOverlayCoordinator _ensureOverlay() {
    return _overlay ??= SelectableOverlayCoordinator(
      vsync: this,
      engine: _engine,
      getWidget: () => widget,
      getContext: () => context,
      isMounted: () => mounted,
      isActive: () => _isActive,
      getSelection: () => _selection,
      getLayerLink: () => _layerLink,
      buildCustomContent: () => widget.menuBuilder == null
          ? null
          : Builder(
              builder: (BuildContext menuContext) =>
                  widget.menuBuilder!(menuContext, selectedText, _hideMenu, selectAll),
            ),
      resolveActions: _resolveMenuActions,
      ensureLayout: _ensureLayoutFromRenderBox,
      getTextGlobalOffset: _getTextGlobalOffset,
      getViewportRect: () => _scroll?.getViewportRect(),
      getActivationGlobalPosition: () => _activationGlobalPosition,
      getDragGlobalPosition: () => _dragGlobalPosition,
      onHideRequested: _hideMenu,
      onHandleDragStart: _onHandleDragStart,
      onHandleDragUpdate: _onHandleDragUpdate,
      onHandleDragEnd: _onHandleDragEnd,
    );
  }

  /// 合并默认文本样式生成有效 [InlineSpan] / Merges [DefaultTextStyle] into the effective [InlineSpan].
  InlineSpan _resolveEffectiveSpan(BuildContext context) {
    final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    TextStyle effectiveStyle = widget.style ?? defaultTextStyle.style;
    if (widget.style == null || widget.style!.inherit) {
      effectiveStyle = defaultTextStyle.style.merge(effectiveStyle);
    }
    final InlineSpan? rich = widget.textSpan;
    if (rich != null) return TextSpan(style: effectiveStyle, children: <InlineSpan>[rich]);
    return TextSpan(text: widget.data ?? '', style: effectiveStyle);
  }

  /// 同步文本配置至排版引擎 / Syncs text configuration into [_engine].
  bool _syncEngineConfig() {
    final TextDirection td =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    return _engine.updateConfiguration(
      textSpan: _resolveEffectiveSpan(context),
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
  bool _ensureLayoutFromRenderBox() {
    if (!mounted) return false;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return false;
    return _engine.ensureLayout(renderBox.size.width);
  }

  /// 文本或依赖更新后重新钳制激活选区 / Re-clamps active selection after updates.
  void _reconcileActiveSelectionAfterChange() {
    _ensureLayoutFromRenderBox();
    final TextSelection clamped = _engine.clampSelection(_selection);
    if (clamped.isCollapsed || clamped.start < 0) {
      _deactivateSelection();
      return;
    }
    _selection = clamped;
    _notifyControllers();
    _overlay?.updateHandles();
    _overlay?.updateMenu();
  }

  /// 分发底层按压事件给手势协调器 / Forwards pointer-down events to the lazy gesture coordinator.
  void _handleTriggerPointerDown(PointerDownEvent event) {
    final SelectableGestureCoordinator gestures = _gestures ??= SelectableGestureCoordinator(
      debugOwner: this,
      isMounted: () => mounted,
      isActive: () => _isActive,
      onActivate: _activateSelection,
      onSelectWord: _selectWordAt,
      onSelectParagraph: _selectParagraphAt,
      onTapInSelection: _onTapInSelection,
      onMouseDragStart: _onMouseDragStart,
      onMouseDragUpdate: _onMouseDragUpdate,
      onMouseDragEnd: _finishMouseDrag,
    );
    gestures.handlePointerDown(event);
  }

  /// 获取当前文本全局左上角坐标 / Returns the text widget's global origin.
  Offset _getTextGlobalOffset() {
    if (!mounted) return Offset.zero;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    return (renderBox != null && renderBox.attached)
        ? renderBox.localToGlobal(Offset.zero)
        : Offset.zero;
  }

  /// 依据局部坐标激活选区 / Activates selection at [localPosition].
  void _activateSelection(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection target = widget.selectionStyle.selectAllOnActivate
        ? _engine.selectAllRange()
        : _engine.selectWordAt(_engine.getPositionForOffset(localPosition));
    if (!target.isCollapsed && target.start >= 0) _setActiveSelection(target);
  }

  /// 选中指定局部坐标处的词 / Selects the word at [localPosition].
  void _selectWordAt(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection word = _engine.selectWordAt(_engine.getPositionForOffset(localPosition));
    if (!word.isCollapsed && word.start >= 0) _setActiveSelection(word);
  }

  /// 选中指定局部坐标处的段落 / Selects the paragraph at [localPosition].
  void _selectParagraphAt(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection p = _engine.selectParagraphAt(_engine.getPositionForOffset(localPosition));
    if (!p.isCollapsed && p.start >= 0) _setActiveSelection(p);
  }

  /// 激活态下点击或右键重选点击处的词 / Re-selects the word at [localPosition] while active.
  void _onTapInSelection(Offset localPosition) {
    if (!_isActive) return;
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox()) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection word = _engine.selectWordAt(_engine.getPositionForOffset(localPosition));
    if (!word.isCollapsed && word.start >= 0) _updateSelection(word);
  }

  /// 开始鼠标划选 / Starts desktop mouse drag selection.
  void _onMouseDragStart(DragStartDetails details) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    if (widget.selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(this, closeOthers: true);
    }
    _activationGlobalPosition = details.globalPosition;
    _overlay?.removeMenuEntry();
    _overlay?.removeHandleEntries();
    _overlay?.removeMagnifierEntry();
    final int offset = _engine.getPositionForOffset(details.localPosition).offset;
    _mouseDragBaseOffset = offset;
    _layerLink ??= LayerLink();
    setState(() {
      _selection = TextSelection.collapsed(offset: offset);
      _isActive = true;
    });
  }

  /// 更新鼠标划选范围 / Updates desktop mouse drag selection range.
  void _onMouseDragUpdate(DragUpdateDetails details) {
    final int? base = _mouseDragBaseOffset;
    if (base == null || !mounted || !_ensureLayoutFromRenderBox()) return;
    _activationGlobalPosition = details.globalPosition;
    final int extent = _engine
        .getPositionForOffset(details.globalPosition - _getTextGlobalOffset())
        .offset;
    final TextSelection next = _engine.clampSelection(
      TextSelection(baseOffset: min(base, extent), extentOffset: max(base, extent)),
    );
    if (next != _selection) {
      setState(() => _selection = next);
      _notifyControllers();
      final String text = selectedText;
      if (text.isNotEmpty) widget.onSelectionChanged?.call(text);
    }
  }

  /// 结束鼠标划选 / Finishes desktop mouse drag selection.
  void _finishMouseDrag() {
    if (_mouseDragBaseOffset == null) return;
    _mouseDragBaseOffset = null;
    if (!mounted || _selection.isCollapsed || _selection.start < 0) {
      _deactivateSelection();
      return;
    }
    _setActiveSelection(_selection, haptic: false);
  }

  /// 进入激活态并弹出浮层 / Enters active selection mode and presents overlays.
  void _setActiveSelection(TextSelection rawSelection, {bool haptic = true}) {
    if (!mounted) return;
    final TextSelection selection = _engine.clampSelection(rawSelection);
    if (selection.isCollapsed || selection.start < 0) return;
    if (widget.selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(this, closeOthers: true);
    }
    final bool wasActive = _isActive;
    final SelectableOverlayCoordinator overlay = _ensureOverlay();
    overlay.invalidateSession();
    _layerLink ??= LayerLink();
    _selection = selection;
    _isActive = true;
    if (!wasActive && haptic && widget.selectionStyle.enableHapticFeedback) {
      HapticFeedback.mediumImpact();
    }
    _ensureScroll().attach();
    overlay
      ..showBarrier()
      ..showHandles()
      ..showMenu();
    if (mounted) setState(() {});
    _notifyControllers();
    final String text = selectedText;
    if (text.isNotEmpty) widget.onSelectionChanged?.call(text);
  }

  /// 更新当前选区并同步浮层 / Updates [_selection] and refreshes overlays.
  void _updateSelection(TextSelection rawSelection) {
    if (!mounted) return;
    final TextSelection next = _engine.clampSelection(rawSelection);
    if (next == _selection) return;
    setState(() => _selection = next);
    _notifyControllers();
    final String text = selectedText;
    if (text.isNotEmpty) widget.onSelectionChanged?.call(text);
    _overlay?.updateHandles();
    _overlay?.updateMenu();
  }

  /// 根据手柄拖拽坐标更新选区 / Updates base or extent offset from global drag position.
  void _updateSelectionFromDrag(Offset globalPosition, bool isBase) {
    if (!mounted || !_ensureLayoutFromRenderBox()) return;
    final int offset = _engine
        .getPositionForOffset(globalPosition - _getTextGlobalOffset())
        .offset;
    final int anchor = isBase ? _selection.extentOffset : _selection.baseOffset;
    if (offset != anchor) {
      _updateSelection(
        TextSelection(baseOffset: min(offset, anchor), extentOffset: max(offset, anchor)),
      );
    }
  }

  /// 手柄开始拖拽时隐藏菜单 / Hides the menu when handle dragging starts.
  void _onHandleDragStart({required bool isBase}) {
    if (isBase) {
      _isDraggingBase = true;
    } else {
      _isDraggingExtent = true;
    }
    _lastDragIsBase = isBase;
    _overlay?.removeMenuEntry();
  }

  /// 手柄拖拽移动时更新选区、自动滚动与放大镜 / Updates selection, auto-scroll, and magnifier during drag.
  void _onHandleDragUpdate(Offset globalPos, {required bool isBase}) {
    if ((isBase && !_isDraggingBase) || (!isBase && !_isDraggingExtent)) return;
    _activationGlobalPosition = globalPos;
    _dragGlobalPosition = globalPos;
    _lastDragIsBase = isBase;
    _ensureScroll().updateAutoScroll(
      globalPosition: globalPos,
      style: widget.selectionStyle,
      isBaseHandle: isBase,
      canContinue: () =>
          isBase ? _selection.baseOffset > 0 : _selection.extentOffset < _engine.textLength,
    );
    _updateSelectionFromDrag(globalPos, isBase);
    if (widget.selectionStyle.enableMagnifier) _ensureOverlay().showOrUpdateMagnifier();
  }

  /// 手柄拖拽结束后恢复菜单 / Restores menu and stops auto-scroll when handle drag ends.
  void _onHandleDragEnd() {
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    _scroll?.stopAutoScroll();
    _overlay?.removeMagnifierEntry();
    if (mounted && _isActive && !_selection.isCollapsed) _ensureOverlay().showMenu();
  }

  /// 解析当前选区菜单操作项 / Resolves built-in or dynamic menu actions.
  List<ChatContextMenuAction> _resolveMenuActions() {
    final String text = selectedText;
    if (widget.actionsBuilder != null) {
      return widget.actionsBuilder!(context, text, _hideMenu, selectAll);
    }
    return <ChatContextMenuAction>[
      ChatContextMenuAction(
        id: 'copy',
        label: 'Copy',
        icon: CupertinoIcons.doc_on_doc,
        shortcutLabel: '⌘C',
        onPressed: () {
          if (text.isNotEmpty) Clipboard.setData(ClipboardData(text: text));
        },
      ),
      if (_selection.start > 0 || _selection.end < _engine.textLength)
        ChatContextMenuAction(
          id: 'select_all',
          label: 'Select All',
          icon: CupertinoIcons.selection_pin_in_out,
          shortcutLabel: '⌘A',
          autoDismiss: false,
          onPressed: selectAll,
        ),
    ];
  }

  /// 带退场动画关闭菜单 / Dismisses the menu with reverse animation.
  void _hideMenu() {
    if (_overlay != null) {
      _overlay!.hideMenuWithAnimation(_deactivateSelection);
    } else {
      _deactivateSelection();
    }
  }

  /// 退出激活态并触发重建 / Exits selection mode and triggers rebuild.
  void _deactivateSelection() {
    if (!_isActive && !(_overlay?.hasActiveEntries ?? false)) return;
    _cleanupSilently(notifyClosed: true);
    if (mounted) setState(() {});
  }

  /// 静默清理全部激活态资源 / Silently reclaims all active resources.
  void _cleanupSilently({required bool notifyClosed}) {
    final bool wasActive = _isActive;
    _isActive = false;
    _selection = const TextSelection.collapsed(offset: -1);
    _overlay?.removeAll();
    _scroll?.stopAutoScroll();
    _scroll?.detach();
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    _mouseDragBaseOffset = null;
    _engine.releasePainter();
    _focusNode?.dispose();
    _focusNode = null;
    _layerLink = null;
    ChatContextMenuCoordinator.instance.deactivate(this);
    _notifyControllers();
    if (notifyClosed && wasActive) widget.onMenuClosed?.call();
  }

  /// 同步状态至绑定控制器 / Syncs selection state to attached controllers.
  void _notifyControllers() {
    widget.controller?.notifySelectionStateChanged(
      isActive: _isActive,
      selection: _selection,
      selectedText: selectedText,
    );
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.notifyActiveStateChanged(widget.tag!, _isActive);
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
    if (pointerGlobalPosition != null) _activationGlobalPosition = pointerGlobalPosition;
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
    if (_isActive) {
      _updateSelection(all);
    } else {
      _setActiveSelection(all);
    }
    return true;
  }

  @override
  void clearSelection() => _deactivateSelection();

  @override
  void deactivate() {
    _cleanupSilently(notifyClosed: false);
    super.deactivate();
  }

  @override
  void dispose() {
    _cleanupSilently(notifyClosed: false);
    widget.controller?.detach(this, notify: false);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.detach(widget.tag!, this, notify: false);
    }
    _scroll?.dispose();
    _scroll = null;
    _gestures?.dispose();
    _gestures = null;
    _overlay = null;
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final InlineSpan effectiveSpan = _resolveEffectiveSpan(context);
    final TextDirection textDirection =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    final String plainText = widget.data ?? effectiveSpan.toPlainText(includePlaceholders: false);

    final Widget rawRichText = RichText(
      text: effectiveSpan,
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
    );

    final Widget richText = plainText.isEmpty
        ? ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1, minHeight: 1),
            child: rawRichText,
          )
        : rawRichText;

    if (!_isActive) {
      return Semantics(
        label: plainText,
        selected: false,
        child: MenuTriggerListener(
          childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
          behavior: HitTestBehavior.opaque,
          onTriggerPointerDown: _handleTriggerPointerDown,
          child: MouseRegion(cursor: SystemMouseCursors.text, child: richText),
        ),
      );
    }

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final Color selectionColor = widget.selectionStyle.selectionColor ?? theme.selectionColor;
    final LayerLink activeLink = _layerLink ??= LayerLink();

    final Widget activeBody = LayoutBuilder(
      builder: (BuildContext layoutContext, BoxConstraints constraints) {
        _engine.ensureLayout(constraints.maxWidth);
        return CompositedTransformTarget(
          link: activeLink,
          child: MouseRegion(
            cursor: SystemMouseCursors.text,
            child: CustomPaint(
              foregroundPainter: !_selection.isCollapsed
                  ? SelectionHighlightPainter(
                      engine: _engine,
                      selection: _selection,
                      selectionColor: selectionColor,
                    )
                  : null,
              child: richText,
            ),
          ),
        );
      },
    );

    final Widget shortcutWrapped = widget.selectionStyle.enableKeyboardShortcuts
        ? SelectableActiveShortcutsScope(
            focusNode: _focusNode ??= FocusNode(debugLabel: 'ChatSelectableText'),
            onCopy: _copySelectedText,
            onSelectAll: selectAll,
            onDismiss: _hideMenu,
            child: activeBody,
          )
        : activeBody;

    return Semantics(
      label: plainText,
      selected: true,
      child: MenuTriggerListener(
        childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
        behavior: HitTestBehavior.opaque,
        onTriggerPointerDown: _handleTriggerPointerDown,
        child: shortcutWrapped,
      ),
    );
  }
}
