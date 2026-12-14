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
import 'package:chat_context_menu/src/selectable/selectable_auto_scroller.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/selection_highlight_painter.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_positioned_menu.dart';
import 'package:chat_context_menu/src/selectable/widgets/selection_handle_follower.dart';
import 'package:chat_context_menu/src/selectable/widgets/selection_magnifier_follower.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_composite_sheet.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 企业级高性能可选择纯文本与富文本组件。
/// 闲置状态下保持零 `TextPainter`、零 `CompositedTransformTarget`、零 `FocusNode`/`Shortcuts`/`CustomPaint` 与零预建手势识别器开销；激活时按需挂载并在关闭或滑出视口时完整回收。
///
/// Enterprise high-performance selectable plain and rich text widget.
/// Maintains zero idle allocations (no `TextPainter`, no `CompositedTransformTarget`, no `FocusNode`/`Shortcuts`/`CustomPaint`, no pre-built gesture recognizers) and reclaims all resources on dismiss or viewport deactivation.
class ChatSelectableText extends StatefulWidget {
  /// 创建一个纯文本可选择组件。
  ///
  /// Creates a plain-text [ChatSelectableText].
  ///
  /// **参数 / Parameters:**
  /// - [data]: 要渲染的纯文本内容 / Plain text string to display.
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [style]: 文本样式 / Optional [TextStyle].
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 文本排版方向 / Optional text direction.
  /// - [maxLines]: 最大行数 / Optional maximum number of lines.
  /// - [overflow]: 文本溢出策略 / Text overflow handling.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度基准 / Text width basis.
  /// - [textHeightBehavior]: 文本高度行为 / Optional text height behavior.
  /// - [strutStyle]: 支柱样式 / Optional strut style.
  /// - [locale]: 区域设置 / Optional locale.
  /// - [softWrap]: 是否自动换行 / Whether soft wrapping is enabled.
  /// - [menuBuilder]: 可选的自定义菜单构建器 / Optional custom menu builder.
  /// - [actionsBuilder]: 可选的动态结构化操作项构建器（未提供时内置 `Copy` 与 `Select All`） / Optional dynamic structured actions builder (defaults to built-in `Copy` and `Select All`).
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式，默认 [ChatContextMenuPanelLayout.horizontalBar] / Default panel layout style, defaults to [ChatContextMenuPanelLayout.horizontalBar].
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of grid columns when using grid layout.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 回调 / Optional `+` callback on the reaction bar.
  /// - [menuStyle]: 菜单外壳、角标与定位样式配置 / Menu shell, arrow, and positioning configuration.
  /// - [selectionStyle]: 选区高亮、手柄、边缘滚动、放大镜与快捷键配置 / Selection highlight, handles, auto-scroll, magnifier, and shortcuts configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Menu transition animation configuration.
  /// - [tag]: 可选的列表业务标识（配合 [groupController] 使用） / Optional lightweight business tag for [groupController].
  /// - [groupController]: 可选的页面级单实例分组控制器 / Optional page-level shared group controller.
  /// - [controller]: 可选的单文本控制器 / Optional single-widget controller.
  /// - [onSelectionChanged]: 选中纯文本变化时的回调 / Callback invoked when selected text changes.
  /// - [onMenuClosed]: 选区与菜单关闭时的回调 / Callback invoked when the selection and menu close.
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

  /// 创建一个支持富文本（`@提及`、多样式、可点击超链接与 `WidgetSpan`）的可选择组件。
  ///
  /// Creates a rich-text [ChatSelectableText] supporting styled spans, clickable links, and `WidgetSpan` placeholders.
  ///
  /// **参数 / Parameters:**
  /// - [textSpan]: 富文本节点树 / Root [InlineSpan] tree.
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [style]: 可选默认合并样式 / Optional base [TextStyle].
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 文本排版方向 / Optional text direction.
  /// - [maxLines]: 最大行数 / Optional maximum number of lines.
  /// - [overflow]: 文本溢出策略 / Text overflow handling.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度基准 / Text width basis.
  /// - [textHeightBehavior]: 文本高度行为 / Optional text height behavior.
  /// - [strutStyle]: 支柱样式 / Optional strut style.
  /// - [locale]: 区域设置 / Optional locale.
  /// - [softWrap]: 是否自动换行 / Whether soft wrapping is enabled.
  /// - [menuBuilder]: 可选的自定义菜单构建器 / Optional custom menu builder.
  /// - [actionsBuilder]: 可选的动态结构化操作项构建器 / Optional dynamic structured actions builder.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick emoji reactions.
  /// - [panelLayout]: 预设操作面板排版样式 / Default panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of grid columns when using grid layout.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 回调 / Optional `+` callback on the reaction bar.
  /// - [menuStyle]: 菜单外壳、角标与定位样式配置 / Menu shell and positioning configuration.
  /// - [selectionStyle]: 选区样式、放大镜与快捷键配置 / Selection style, magnifier, and shortcuts configuration.
  /// - [animationConfig]: 菜单过渡动画配置 / Menu transition animation configuration.
  /// - [tag]: 可选的列表业务标识 / Optional business tag for [groupController].
  /// - [groupController]: 可选的页面级单实例分组控制器 / Optional page-level group controller.
  /// - [controller]: 可选的单文本控制器 / Optional single-widget controller.
  /// - [onSelectionChanged]: 选中纯文本变化时的回调 / Callback invoked when selected text changes.
  /// - [onMenuClosed]: 选区与菜单关闭时的回调 / Callback invoked when selection and menu close.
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

  /// 纯文本数据（使用 `.rich` 构造时为 `null`）。
  ///
  /// Plain text data (`null` when constructed via [ChatSelectableText.rich]).
  final String? data;

  /// 富文本节点（使用默认构造时为 `null`）。
  ///
  /// Rich text span tree (`null` when constructed with plain [data]).
  final InlineSpan? textSpan;

  /// 文本基础样式。
  ///
  /// Optional base text style.
  final TextStyle? style;

  /// 文本对齐方式。
  ///
  /// Text alignment.
  final TextAlign textAlign;

  /// 文本方向。
  ///
  /// Optional text direction.
  final TextDirection? textDirection;

  /// 最大行数。
  ///
  /// Optional maximum line count.
  final int? maxLines;

  /// 文本溢出处理方式。
  ///
  /// Text overflow behavior.
  final TextOverflow overflow;

  /// 文本缩放器。
  ///
  /// Text scaler.
  final TextScaler textScaler;

  /// 文本宽度计算基准。
  ///
  /// Text width basis.
  final TextWidthBasis textWidthBasis;

  /// 行高行为。
  ///
  /// Optional text height behavior.
  final TextHeightBehavior? textHeightBehavior;

  /// 支柱样式。
  ///
  /// Optional strut style.
  final StrutStyle? strutStyle;

  /// 区域设置。
  ///
  /// Optional locale.
  final Locale? locale;

  /// 是否自动换行。
  ///
  /// Whether text soft-wraps.
  final bool softWrap;

  /// 自定义选区菜单构建器。
  ///
  /// Optional custom selection menu builder.
  final SelectableTextMenuBuilder? menuBuilder;

  /// 动态结构化操作项构建器。
  ///
  /// Optional dynamic structured action list builder.
  final SelectableTextActionsBuilder? actionsBuilder;

  /// Emoji 快速回应项列表。
  ///
  /// Optional quick emoji reactions.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板排版样式。
  ///
  /// Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 宫格布局每行列数。
  ///
  /// Grid column count when [panelLayout] is [ChatContextMenuPanelLayout.grid].
  final int gridCrossAxisCount;

  /// 回应栏 `+` 回调。
  ///
  /// Optional `+` button callback on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 菜单外壳与定位样式配置。
  ///
  /// Menu shell, arrow, and positioning style configuration.
  final ChatContextMenuStyle menuStyle;

  /// 选区高亮、手柄、边缘滚动、放大镜与快捷键样式配置。
  ///
  /// Selection highlight, handles, auto-scroll, magnifier, and shortcuts configuration.
  final ChatSelectableSelectionStyle selectionStyle;

  /// 菜单过渡动画配置。
  ///
  /// Menu transition animation configuration.
  final ChatContextMenuAnimationConfig animationConfig;

  /// 列表项业务唯一标识（配合 [groupController] 使用）。
  ///
  /// Lightweight business tag used with [groupController].
  final Object? tag;

  /// 页面级单实例分组调度控制器。
  ///
  /// Page-level shared group controller.
  final ChatContextMenuGroupController? groupController;

  /// 可选单文本控制器（默认 `null`，不分配兜底实例）。
  ///
  /// Optional single-widget controller (`null` by default).
  final ChatSelectableTextController? controller;

  /// 选中文本变化时的回调。
  ///
  /// Callback invoked when the selected text changes.
  final ValueChanged<String>? onSelectionChanged;

  /// 选区与菜单关闭时的回调。
  ///
  /// Callback invoked when selection mode exits.
  final VoidCallback? onMenuClosed;

  @override
  State<ChatSelectableText> createState() => _ChatSelectableTextState();
}

class _ChatSelectableTextState extends State<ChatSelectableText>
    with TickerProviderStateMixin
    implements ChatContextMenuActiveClient {
  final SelectableTextLayoutEngine _engine = SelectableTextLayoutEngine();
  final GlobalKey _menuMeasureKey = GlobalKey();
  LayerLink? _layerLink;
  FocusNode? _focusNode;
  SelectableAutoScroller? _autoScroller;

  TextSelection _selection = const TextSelection.collapsed(offset: -1);
  bool _isActive = false;
  int _sessionToken = 0;

  OverlayEntry? _barrierEntry;
  OverlayEntry? _handleBaseEntry;
  OverlayEntry? _handleExtentEntry;
  OverlayEntry? _magnifierEntry;
  OverlayEntry? _menuEntry;

  AnimationController? _menuAnimationController;
  Size? _menuSize;
  Offset? _activationGlobalPosition;
  Offset? _dragGlobalPosition;
  bool _isDraggingBase = false;
  bool _isDraggingExtent = false;
  bool _lastDragIsBase = false;
  int? _mouseDragBaseOffset;

  ScrollPosition? _scrollPosition;
  bool _isScrolling = false;

  // Lazy gesture recognizers: created only on first PointerDown.
  SerialTapGestureRecognizer? _serialTapRecognizer;
  LongPressGestureRecognizer? _longPressRecognizer;
  PanGestureRecognizer? _mouseDragRecognizer;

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
    final bool changed = _syncEngineConfig();
    if (changed && _isActive) {
      _reconcileActiveSelectionAfterChange();
    }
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

    final bool changed = _syncEngineConfig();
    if (changed && _isActive) {
      _reconcileActiveSelectionAfterChange();
    }
  }

  InlineSpan _resolveEffectiveSpan(BuildContext context) {
    final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    TextStyle effectiveStyle = widget.style ?? defaultTextStyle.style;
    if (widget.style == null || widget.style!.inherit) {
      effectiveStyle = defaultTextStyle.style.merge(effectiveStyle);
    }
    final InlineSpan? rich = widget.textSpan;
    if (rich != null) {
      return TextSpan(style: effectiveStyle, children: <InlineSpan>[rich]);
    }
    return TextSpan(text: widget.data ?? '', style: effectiveStyle);
  }

  bool _syncEngineConfig() {
    final InlineSpan span = _resolveEffectiveSpan(context);
    final TextDirection td =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    return _engine.updateConfiguration(
      textSpan: span,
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

  bool _ensureLayoutFromRenderBox() {
    if (!mounted) return false;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return false;
    return _engine.ensureLayout(renderBox.size.width);
  }

  void _reconcileActiveSelectionAfterChange() {
    _ensureLayoutFromRenderBox();
    final TextSelection clamped = _engine.clampSelection(_selection);
    if (clamped.isCollapsed || clamped.start < 0) {
      _deactivateSelection();
      return;
    }
    _selection = clamped;
    _notifyControllers();
    _updateHandles();
    _updateMenu();
  }

  void _handleTriggerPointerDown(PointerDownEvent event) {
    if (!mounted) return;
    final bool isSecondary = (event.buttons & kSecondaryButton) != 0;

    final SerialTapGestureRecognizer serialTap = _serialTapRecognizer ??=
        SerialTapGestureRecognizer(debugOwner: this)
          ..onSerialTapDown = (SerialTapDownDetails details) {
            if (!mounted) return;
            if ((details.buttons & kSecondaryButton) != 0) {
              if (_isActive) {
                _onTapInSelection(details.localPosition);
              } else {
                _activateSelection(details.localPosition);
              }
            } else if (details.count == 2) {
              _selectWordAt(details.localPosition);
            } else if (details.count == 3) {
              _selectParagraphAt(details.localPosition);
            } else if (details.count == 1 && _isActive) {
              _onTapInSelection(details.localPosition);
            }
          };
    serialTap.addPointer(event);

    if (!isSecondary) {
      final LongPressGestureRecognizer longPress = _longPressRecognizer ??=
          LongPressGestureRecognizer(debugOwner: this)
            ..onLongPressStart = (LongPressStartDetails details) {
              if (mounted && !_isActive) {
                _activateSelection(details.localPosition);
              }
            };
      longPress.addPointer(event);

      if (event.kind == PointerDeviceKind.mouse) {
        final PanGestureRecognizer mouseDrag = _mouseDragRecognizer ??=
            PanGestureRecognizer(
                debugOwner: this,
                supportedDevices: const <PointerDeviceKind>{PointerDeviceKind.mouse},
              )
              ..dragStartBehavior = DragStartBehavior.down
              ..onStart = _onMouseDragStart
              ..onUpdate = _onMouseDragUpdate
              ..onEnd = _onMouseDragEnd
              ..onCancel = _onMouseDragCancel;
        mouseDrag.addPointer(event);
      }
    }
  }

  Offset _getTextGlobalOffset() {
    if (!mounted) return Offset.zero;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.attached) {
      return renderBox.localToGlobal(Offset.zero);
    }
    return Offset.zero;
  }

  OverlayState? _maybeTargetOverlay() {
    if (!mounted) return null;
    return Overlay.maybeOf(context, rootOverlay: widget.selectionStyle.useRootOverlay);
  }

  RenderBox? _overlayRenderBox() {
    final OverlayState? overlay = _maybeTargetOverlay();
    final RenderObject? ro = overlay?.context.findRenderObject();
    return ro is RenderBox && ro.hasSize ? ro : null;
  }

  Offset _getTextOverlayOffset() {
    if (!mounted) return Offset.zero;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.attached) {
      return renderBox.localToGlobal(Offset.zero, ancestor: _overlayRenderBox());
    }
    return Offset.zero;
  }

  Offset _globalToOverlay(Offset global) {
    return _overlayRenderBox()?.globalToLocal(global) ?? global;
  }

  Rect? _getViewportRect() {
    if (!mounted) return null;
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) return null;
    final RenderBox? scrollBox = scrollable.context.findRenderObject() as RenderBox?;
    if (scrollBox == null || !scrollBox.attached || !scrollBox.hasSize) return null;
    return scrollBox.localToGlobal(Offset.zero) & scrollBox.size;
  }

  void _activateSelection(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;

    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection target;
    if (widget.selectionStyle.selectAllOnActivate) {
      target = _engine.selectAllRange();
    } else {
      final TextPosition pos = _engine.getPositionForOffset(localPosition);
      target = _engine.selectWordAt(pos);
    }
    if (target.isCollapsed || target.start < 0) return;
    _setActiveSelection(target);
  }

  void _selectWordAt(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection word = _engine.selectWordAt(_engine.getPositionForOffset(localPosition));
    if (word.isCollapsed || word.start < 0) return;
    _setActiveSelection(word);
  }

  void _selectParagraphAt(Offset localPosition) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection paragraph = _engine.selectParagraphAt(
      _engine.getPositionForOffset(localPosition),
    );
    if (paragraph.isCollapsed || paragraph.start < 0) return;
    _setActiveSelection(paragraph);
  }

  void _onTapInSelection(Offset localPosition) {
    if (!_isActive) return;
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox()) return;
    _activationGlobalPosition = _getTextGlobalOffset() + localPosition;
    final TextSelection word = _engine.selectWordAt(_engine.getPositionForOffset(localPosition));
    if (!word.isCollapsed && word.start >= 0) {
      _updateSelection(word);
    }
  }

  void _onMouseDragStart(DragStartDetails details) {
    _syncEngineConfig();
    if (!_ensureLayoutFromRenderBox() || _engine.textLength == 0) return;
    if (widget.selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(this, closeOthers: true);
    }
    _activationGlobalPosition = details.globalPosition;
    _removeMenuEntry();
    _removeHandleEntries();
    _removeMagnifierEntry();

    final int offset = _engine.getPositionForOffset(details.localPosition).offset;
    _mouseDragBaseOffset = offset;
    _layerLink ??= LayerLink();
    setState(() {
      _selection = TextSelection.collapsed(offset: offset);
      _isActive = true;
    });
  }

  void _onMouseDragUpdate(DragUpdateDetails details) {
    final int? base = _mouseDragBaseOffset;
    if (base == null || !mounted) return;
    if (!_ensureLayoutFromRenderBox()) return;
    _activationGlobalPosition = details.globalPosition;
    final Offset local = details.globalPosition - _getTextGlobalOffset();
    final int extent = _engine.getPositionForOffset(local).offset;
    final TextSelection next = _engine.clampSelection(
      TextSelection(baseOffset: min(base, extent), extentOffset: max(base, extent)),
    );
    if (next != _selection) {
      setState(() => _selection = next);
      _notifyControllers();
      final String text = selectedText;
      if (text.isNotEmpty) {
        widget.onSelectionChanged?.call(text);
      }
    }
  }

  void _onMouseDragEnd(DragEndDetails details) => _finishMouseDrag();

  void _onMouseDragCancel() => _finishMouseDrag();

  void _finishMouseDrag() {
    if (_mouseDragBaseOffset == null) return;
    _mouseDragBaseOffset = null;
    if (!mounted || _selection.isCollapsed || _selection.start < 0) {
      _deactivateSelection();
      return;
    }
    _setActiveSelection(_selection, haptic: false);
  }

  void _setActiveSelection(TextSelection rawSelection, {bool haptic = true}) {
    if (!mounted) return;
    final TextSelection selection = _engine.clampSelection(rawSelection);
    if (selection.isCollapsed || selection.start < 0) return;

    if (widget.selectionStyle.closeOthersOnOpen) {
      ChatContextMenuCoordinator.instance.activate(this, closeOthers: true);
    }

    final bool wasActive = _isActive;
    _sessionToken++;
    _layerLink ??= LayerLink();
    _selection = selection;
    _isActive = true;

    if (!wasActive && haptic && widget.selectionStyle.enableHapticFeedback) {
      HapticFeedback.mediumImpact();
    }

    _attachScrollListener();
    _showBarrier();
    _showHandles();
    _showMenu();
    if (mounted) {
      setState(() {});
    }
    _notifyControllers();

    final String text = selectedText;
    if (text.isNotEmpty) {
      widget.onSelectionChanged?.call(text);
    }
  }

  void _updateSelection(TextSelection rawSelection) {
    if (!mounted) return;
    final TextSelection next = _engine.clampSelection(rawSelection);
    if (next == _selection) return;
    setState(() => _selection = next);
    _notifyControllers();
    final String text = selectedText;
    if (text.isNotEmpty) {
      widget.onSelectionChanged?.call(text);
    }
    _updateHandles();
    _updateMenu();
  }

  void _updateSelectionFromDrag(Offset globalPosition, bool isBase) {
    if (!mounted || !_ensureLayoutFromRenderBox()) return;
    final Offset local = globalPosition - _getTextGlobalOffset();
    final int offset = _engine.getPositionForOffset(local).offset;
    if (isBase) {
      final int extent = _selection.extentOffset;
      if (offset != extent) {
        _updateSelection(
          TextSelection(baseOffset: min(offset, extent), extentOffset: max(offset, extent)),
        );
      }
    } else {
      final int base = _selection.baseOffset;
      if (offset != base) {
        _updateSelection(
          TextSelection(baseOffset: min(base, offset), extentOffset: max(base, offset)),
        );
      }
    }
  }

  void _attachScrollListener() {
    _detachScrollListener();
    if (!mounted) return;
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    if (scrollable != null) {
      _scrollPosition = scrollable.position;
      _scrollPosition!.isScrollingNotifier.addListener(_onScrollStatusChanged);
      _scrollPosition!.addListener(_onScroll);
    }
  }

  void _detachScrollListener() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition?.isScrollingNotifier.removeListener(_onScrollStatusChanged);
    _scrollPosition = null;
  }

  void _onScroll() {
    if (!mounted || !_isActive) return;
    if (!_isScrolling) {
      _isScrolling = true;
      _removeHandleEntries();
      _removeMagnifierEntry();
      _removeMenuEntry();
    }
  }

  void _onScrollStatusChanged() {
    if (!mounted || !_isActive) return;
    final bool scrolling = _scrollPosition?.isScrollingNotifier.value ?? false;
    if (!scrolling && _isScrolling) {
      _isScrolling = false;
      _ensureLayoutFromRenderBox();
      _showHandles();
      _showMenu();
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _showBarrier() {
    _removeOverlayEntry(_barrierEntry);
    _barrierEntry = null;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;
    _barrierEntry = OverlayEntry(
      builder: (BuildContext _) {
        if (!mounted || !_isActive) return const SizedBox.shrink();
        return Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _hideMenu,
            child: const SizedBox.expand(),
          ),
        );
      },
    );
    overlay.insert(_barrierEntry!);
  }

  void _showHandles() {
    _removeHandleEntries();
    if (!mounted || _selection.isCollapsed || _layerLink == null) return;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;

    _handleBaseEntry = OverlayEntry(
      builder: (BuildContext entryContext) {
        if (!mounted || !_isActive || _selection.isCollapsed || _layerLink == null) {
          return const SizedBox.shrink();
        }
        _ensureLayoutFromRenderBox();
        final Offset caret = _engine.getOffsetForCaret(TextPosition(offset: _selection.baseOffset));
        final double lineHeight = _engine.preferredLineHeight;
        final Rect? viewport = _getViewportRect();
        if (viewport != null) {
          final double handleGlobalY = _getTextGlobalOffset().dy + caret.dy;
          if (handleGlobalY + lineHeight < viewport.top || handleGlobalY > viewport.bottom) {
            return const SizedBox.shrink();
          }
        }
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
        return SelectionHandleFollower(
          layerLink: _layerLink!,
          caretOffset: caret,
          lineHeight: lineHeight,
          handleSize: widget.selectionStyle.handleSize,
          handleColor: widget.selectionStyle.handleColor ?? theme.handleColor,
          isBase: true,
          onDragStart: () => _onHandleDragStart(isBase: true),
          onDragUpdate: (Offset pos) => _onHandleDragUpdate(pos, isBase: true),
          onDragEnd: _onHandleDragEnd,
        );
      },
    );

    _handleExtentEntry = OverlayEntry(
      builder: (BuildContext entryContext) {
        if (!mounted || !_isActive || _selection.isCollapsed || _layerLink == null) {
          return const SizedBox.shrink();
        }
        _ensureLayoutFromRenderBox();
        final Offset caret = _engine.getOffsetForCaret(
          TextPosition(offset: _selection.extentOffset),
        );
        final double lineHeight = _engine.preferredLineHeight;
        final Rect? viewport = _getViewportRect();
        if (viewport != null) {
          final double handleGlobalY = _getTextGlobalOffset().dy + caret.dy;
          if (handleGlobalY + lineHeight < viewport.top || handleGlobalY > viewport.bottom) {
            return const SizedBox.shrink();
          }
        }
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
        return SelectionHandleFollower(
          layerLink: _layerLink!,
          caretOffset: caret,
          lineHeight: lineHeight,
          handleSize: widget.selectionStyle.handleSize,
          handleColor: widget.selectionStyle.handleColor ?? theme.handleColor,
          isBase: false,
          onDragStart: () => _onHandleDragStart(isBase: false),
          onDragUpdate: (Offset pos) => _onHandleDragUpdate(pos, isBase: false),
          onDragEnd: _onHandleDragEnd,
        );
      },
    );

    overlay.insert(_handleBaseEntry!);
    overlay.insert(_handleExtentEntry!);
  }

  void _onHandleDragStart({required bool isBase}) {
    if (isBase) {
      _isDraggingBase = true;
    } else {
      _isDraggingExtent = true;
    }
    _lastDragIsBase = isBase;
    _removeMenuEntry();
  }

  void _onHandleDragUpdate(Offset globalPos, {required bool isBase}) {
    if ((isBase && !_isDraggingBase) || (!isBase && !_isDraggingExtent)) return;
    _activationGlobalPosition = globalPos;
    _dragGlobalPosition = globalPos;
    _lastDragIsBase = isBase;

    _autoScroller ??= SelectableAutoScroller(
      vsync: this,
      onScrolled: () {
        final Offset? dragPos = _dragGlobalPosition;
        if (dragPos != null && mounted && _isActive) {
          _updateSelectionFromDrag(dragPos, _lastDragIsBase);
        }
      },
    );
    _autoScroller!.update(
      globalPosition: globalPos,
      viewport: _getViewportRect(),
      scrollPosition: _scrollPosition,
      edgeExtent: widget.selectionStyle.autoScrollEdgeExtent,
      speed: widget.selectionStyle.autoScrollSpeed,
      isBaseHandle: isBase,
      canContinue: () =>
          isBase ? _selection.baseOffset > 0 : _selection.extentOffset < _engine.textLength,
    );

    _updateSelectionFromDrag(globalPos, isBase);
    if (widget.selectionStyle.enableMagnifier) {
      _showOrUpdateMagnifier();
    }
  }

  void _onHandleDragEnd() {
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    _autoScroller?.stop();
    _removeMagnifierEntry();
    if (mounted && _isActive && !_selection.isCollapsed) {
      _showMenu();
    }
  }

  void _showOrUpdateMagnifier() {
    if (!mounted || _dragGlobalPosition == null) return;
    if (_magnifierEntry != null) {
      _magnifierEntry!.markNeedsBuild();
      return;
    }
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;
    _magnifierEntry = OverlayEntry(
      builder: (BuildContext _) {
        final Offset? dragGlobal = _dragGlobalPosition;
        if (!mounted || !_isActive || dragGlobal == null) {
          return const SizedBox.shrink();
        }
        final Size overlaySize =
            _overlayRenderBox()?.size ?? MediaQuery.maybeSizeOf(context) ?? Size.zero;
        if (overlaySize.isEmpty) return const SizedBox.shrink();
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
        return ChatContextMenuTheme(
          data: theme,
          child: SelectionMagnifierFollower(
            overlayPosition: _globalToOverlay(dragGlobal),
            overlaySize: overlaySize,
            magnifierSize: widget.selectionStyle.magnifierSize,
            magnificationScale: widget.selectionStyle.magnifierMagnification,
          ),
        );
      },
    );
    overlay.insert(_magnifierEntry!);
  }

  void _removeMagnifierEntry() {
    _removeOverlayEntry(_magnifierEntry);
    _magnifierEntry = null;
  }

  void _updateHandles() {
    _handleBaseEntry?.markNeedsBuild();
    _handleExtentEntry?.markNeedsBuild();
  }

  void _removeHandleEntries() {
    _removeOverlayEntry(_handleBaseEntry);
    _handleBaseEntry = null;
    _removeOverlayEntry(_handleExtentEntry);
    _handleExtentEntry = null;
  }

  List<ChatContextMenuAction> _resolveMenuActions() {
    final String text = selectedText;
    if (widget.actionsBuilder != null) {
      return widget.actionsBuilder!(context, text, _hideMenu, selectAll);
    }
    return <ChatContextMenuAction>[
      ChatContextMenuAction(
        id: 'copy',
        label: 'Copy',
        shortcutLabel: '⌘C',
        onPressed: () {
          if (text.isNotEmpty) {
            Clipboard.setData(ClipboardData(text: text));
          }
        },
      ),
      if (_selection.start > 0 || _selection.end < _engine.textLength)
        ChatContextMenuAction(
          id: 'select_all',
          label: 'Select All',
          shortcutLabel: '⌘A',
          autoDismiss: false,
          onPressed: selectAll,
        ),
    ];
  }

  void _showMenu() {
    _removeMenuEntry();
    if (!mounted || _selection.isCollapsed) return;
    final OverlayState? overlay = _maybeTargetOverlay();
    if (overlay == null) return;

    final int token = ++_sessionToken;
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: widget.animationConfig.resolvedDuration,
      reverseDuration: widget.animationConfig.resolvedReverseDuration,
    );
    _menuAnimationController = controller;
    _menuSize = null;

    _menuEntry = OverlayEntry(
      builder: (BuildContext _) {
        final AnimationController? activeController = _menuAnimationController;
        if (!mounted || !_isActive || _selection.isCollapsed || activeController == null) {
          return const SizedBox.shrink();
        }
        final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
        final Color bgColor = widget.menuStyle.backgroundColor ?? theme.surfaceColor;
        final BorderRadius radius = widget.menuStyle.borderRadius ?? theme.borderRadius;
        final List<BoxShadow> shadows = widget.menuStyle.shadows ?? theme.shadows;
        final Widget? customContent = widget.menuBuilder?.call(
          context,
          selectedText,
          _hideMenu,
          selectAll,
        );
        final Widget menuContent = ChatContextMenuTheme(
          data: theme,
          child: ChatContextMenuCompositeSheet(
            actions: customContent == null ? _resolveMenuActions() : null,
            reactions: widget.reactions,
            panelLayout: widget.panelLayout,
            gridCrossAxisCount: widget.gridCrossAxisCount,
            onMoreReactionsTap: widget.onMoreReactionsTap,
            customContent: customContent,
            onDismiss: _hideMenu,
          ),
        );

        final Size? measured = _menuSize;
        if (measured == null) {
          return Positioned(
            left: -9999,
            top: -9999,
            child: Opacity(
              opacity: 0,
              child: ChatContextMenuShell(
                key: _menuMeasureKey,
                backgroundColor: bgColor,
                borderRadius: radius,
                border: widget.menuStyle.border,
                padding: widget.menuStyle.padding,
                shadows: shadows,
                backdropBlurSigma: widget.menuStyle.backdropBlurSigma,
                arrowHeight: widget.menuStyle.arrowHeight,
                arrowWidth: widget.menuStyle.arrowWidth,
                constraints: widget.menuStyle.menuConstraints,
                child: menuContent,
              ),
            ),
          );
        }

        return SelectablePositionedMenu(
          engine: _engine,
          selection: _selection,
          textOverlayOffset: _getTextOverlayOffset(),
          pointerOverlayPosition: _activationGlobalPosition != null
              ? _globalToOverlay(_activationGlobalPosition!)
              : null,
          overlaySize: _overlayRenderBox()?.size,
          handleSize: widget.selectionStyle.handleSize,
          menuSize: measured,
          menuChild: menuContent,
          animation: activeController,
          animationConfig: widget.animationConfig,
          style: widget.menuStyle,
          resolvedBackgroundColor: bgColor,
          resolvedBorderRadius: radius,
          resolvedShadows: shadows,
        );
      },
    );

    overlay.insert(_menuEntry!);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || token != _sessionToken || !_isActive) return;
      final RenderBox? renderBox = _menuMeasureKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        _menuSize = renderBox.size;
        _menuEntry?.markNeedsBuild();
        _menuAnimationController?.forward();
      }
    });
  }

  void _updateMenu() {
    _menuEntry?.markNeedsBuild();
  }

  void _removeMenuEntry() {
    _menuAnimationController?.dispose();
    _menuAnimationController = null;
    _removeOverlayEntry(_menuEntry);
    _menuEntry = null;
    _menuSize = null;
  }

  void _hideMenu() {
    final AnimationController? controller = _menuAnimationController;
    final int token = _sessionToken;
    if (controller != null && controller.value > 0 && controller.duration != Duration.zero) {
      controller.reverse().then((_) {
        if (!mounted || token != _sessionToken) return;
        _deactivateSelection();
      });
    } else {
      _deactivateSelection();
    }
  }

  void _deactivateSelection() {
    if (!_isActive && _barrierEntry == null && _menuEntry == null) return;
    _cleanupSilently(notifyClosed: true);
    if (mounted) {
      setState(() {});
    }
  }

  void _cleanupSilently({required bool notifyClosed}) {
    _sessionToken++;
    _removeHandleEntries();
    _removeMagnifierEntry();
    _removeMenuEntry();
    _removeOverlayEntry(_barrierEntry);
    _barrierEntry = null;
    _autoScroller?.stop();
    _detachScrollListener();
    _isScrolling = false;
    _isDraggingBase = false;
    _isDraggingExtent = false;
    _dragGlobalPosition = null;
    _mouseDragBaseOffset = null;
    _selection = const TextSelection.collapsed(offset: -1);
    final bool wasActive = _isActive;
    _isActive = false;
    _engine.releasePainter();
    _focusNode?.dispose();
    _focusNode = null;
    _layerLink = null;
    ChatContextMenuCoordinator.instance.deactivate(this);
    _notifyControllers();
    if (notifyClosed && wasActive) {
      widget.onMenuClosed?.call();
    }
  }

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

  void _removeOverlayEntry(OverlayEntry? entry) {
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  FocusNode _ensureFocusNode() {
    return _focusNode ??= FocusNode(debugLabel: 'ChatSelectableText');
  }

  @override
  bool show({Offset? pointerGlobalPosition}) {
    if (pointerGlobalPosition != null) {
      _activationGlobalPosition = pointerGlobalPosition;
    }
    return selectAll();
  }

  @override
  void dismiss({Object? result}) {
    clearSelection();
  }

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
  void clearSelection() {
    _deactivateSelection();
  }

  @override
  void deactivate() {
    _cleanupSilently(notifyClosed: false);
    super.deactivate();
  }

  @override
  void dispose() {
    _cleanupSilently(notifyClosed: false);
    widget.controller?.detach(this);
    if (widget.groupController != null && widget.tag != null) {
      widget.groupController!.detach(widget.tag!, this);
    }
    _autoScroller?.dispose();
    _autoScroller = null;
    _serialTapRecognizer?.dispose();
    _serialTapRecognizer = null;
    _longPressRecognizer?.dispose();
    _longPressRecognizer = null;
    _mouseDragRecognizer?.dispose();
    _mouseDragRecognizer = null;
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final InlineSpan effectiveSpan = _resolveEffectiveSpan(context);
    final TextDirection textDirection =
        widget.textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;

    final Widget richText = RichText(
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

    // Idle fast-path: zero CompositedTransformTarget, zero CustomPaint, zero Focus/Shortcuts.
    if (!_isActive) {
      return MenuTriggerListener(
        childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
        behavior: HitTestBehavior.opaque,
        onTriggerPointerDown: _handleTriggerPointerDown,
        child: MouseRegion(cursor: SystemMouseCursors.text, child: richText),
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
        ? Shortcuts(
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.keyC, meta: true): CopySelectionTextIntent.copy,
              SingleActivator(LogicalKeyboardKey.keyC, control: true): CopySelectionTextIntent.copy,
              SingleActivator(LogicalKeyboardKey.keyA, meta: true): SelectAllTextIntent(
                SelectionChangedCause.keyboard,
              ),
              SingleActivator(LogicalKeyboardKey.keyA, control: true): SelectAllTextIntent(
                SelectionChangedCause.keyboard,
              ),
              SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                CopySelectionTextIntent: CallbackAction<CopySelectionTextIntent>(
                  onInvoke: (CopySelectionTextIntent _) {
                    final String text = selectedText;
                    if (text.isNotEmpty) {
                      Clipboard.setData(ClipboardData(text: text));
                    }
                    return null;
                  },
                ),
                SelectAllTextIntent: CallbackAction<SelectAllTextIntent>(
                  onInvoke: (SelectAllTextIntent _) {
                    selectAll();
                    return null;
                  },
                ),
                DismissIntent: CallbackAction<DismissIntent>(
                  onInvoke: (DismissIntent _) {
                    _hideMenu();
                    return null;
                  },
                ),
              },
              child: Focus(focusNode: _ensureFocusNode(), autofocus: true, child: activeBody),
            ),
          )
        : activeBody;

    return MenuTriggerListener(
      childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
      behavior: HitTestBehavior.opaque,
      onTriggerPointerDown: _handleTriggerPointerDown,
      child: shortcutWrapped,
    );
  }
}
