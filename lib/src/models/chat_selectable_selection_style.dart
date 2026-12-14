import 'package:flutter/widgets.dart';

/// 可选择文本的选区高亮、手柄、边缘滚动、放大镜与快捷键样式配置。
///
/// Selection highlight, handle, edge auto-scroll, magnifier, and keyboard shortcut configuration for `ChatSelectableText`.
class ChatSelectableSelectionStyle {
  /// 创建可选择文本的选区样式配置。
  ///
  /// Creates a selection style configuration.
  ///
  /// **参数 / Parameters:**
  /// - [selectionColor]: 选中区域背景高亮色；为空时继承主题默认值 / Selection highlight fill color; inherits theme when null.
  /// - [handleColor]: 选区起止手柄颜色；为空时继承主题默认值 / Selection handle color; inherits theme when null.
  /// - [handleSize]: 手柄宽度（像素），默认 `16.0` / Selection handle width in logical pixels, defaults to `16.0`.
  /// - [selectAllOnActivate]: 长按/右键激活时是否默认全选，默认 `true` / Whether initial activation selects all text, defaults to `true`.
  /// - [autoScrollEdgeExtent]: 拖拽手柄距视口上下边缘多少像素触发自动滚动，默认 `48.0` / Edge threshold in pixels to trigger auto-scroll while dragging handles, defaults to `48.0`.
  /// - [autoScrollSpeed]: 边缘自动滚动速度（每帧像素数），默认 `10.0` / Auto-scroll speed in logical pixels per frame, defaults to `10.0`.
  /// - [enableMagnifier]: 拖拽手柄时是否展示实时放大镜 `RawMagnifier`，默认 `true` / Whether to display a live [RawMagnifier] while dragging selection handles, defaults to `true`.
  /// - [magnifierSize]: 放大镜尺寸，默认 `Size(84, 48)` / Logical size of the magnifier lens, defaults to `Size(84, 48)`.
  /// - [magnifierMagnification]: 放大镜倍率，默认 `1.35` / Magnification scale factor of the lens, defaults to `1.35`.
  /// - [enableKeyboardShortcuts]: 激活态是否启用桌面快捷键（Cmd/Ctrl+C/A、Esc），默认 `true` / Whether desktop keyboard shortcuts are enabled while active, defaults to `true`.
  /// - [enableHapticFeedback]: 激活选区时是否触发触感反馈，默认 `true` / Whether haptic feedback plays on selection activation, defaults to `true`.
  /// - [closeOthersOnOpen]: 激活时是否关闭全局其他菜单/选区，默认 `true` / Whether activating dismisses other active menus or selections, defaults to `true`.
  /// - [useRootOverlay]: 是否把手柄、放大镜、菜单与遮罩插入根 Overlay，默认 `false` / Whether to insert overlay entries into the root [Overlay], defaults to `false`.
  const ChatSelectableSelectionStyle({
    this.selectionColor,
    this.handleColor,
    this.handleSize = 16.0,
    this.selectAllOnActivate = true,
    this.autoScrollEdgeExtent = 48.0,
    this.autoScrollSpeed = 10.0,
    this.enableMagnifier = true,
    this.magnifierSize = const Size(84, 48),
    this.magnifierMagnification = 1.35,
    this.enableKeyboardShortcuts = true,
    this.enableHapticFeedback = true,
    this.closeOthersOnOpen = true,
    this.useRootOverlay = false,
  });

  /// 选区高亮色。
  ///
  /// Selection highlight color.
  final Color? selectionColor;

  /// 选区手柄颜色。
  ///
  /// Selection handle color.
  final Color? handleColor;

  /// 手柄视觉宽度。
  ///
  /// Handle visual width.
  final double handleSize;

  /// 首次激活选区时是否全选文本；为 `false` 时仅选中点击处的词语。
  ///
  /// Whether activation selects all text; selects the tapped word when `false`.
  final bool selectAllOnActivate;

  /// 拖拽手柄触发边缘自动滚动的视口边缘阈值（逻辑像素）。
  ///
  /// Distance from the scrollable viewport edge that triggers auto-scrolling during handle drags.
  final double autoScrollEdgeExtent;

  /// 边缘自动滚动速度（每帧逻辑像素）。
  ///
  /// Auto-scroll step in logical pixels per frame.
  final double autoScrollSpeed;

  /// 拖拽手柄期间是否显示实时放大镜。
  ///
  /// Whether a live magnifier is shown while dragging selection handles.
  final bool enableMagnifier;

  /// 放大镜镜片尺寸。
  ///
  /// Size of the magnifier lens.
  final Size magnifierSize;

  /// 放大镜缩放倍率。
  ///
  /// Magnification factor of the magnifier lens.
  final double magnifierMagnification;

  /// 激活态是否响应桌面快捷键（复制、全选、Esc 关闭）。
  ///
  /// Whether desktop keyboard shortcuts (Copy, Select All, Escape) are active.
  final bool enableKeyboardShortcuts;

  /// 是否在激活选区时触发触感反馈。
  ///
  /// Whether haptic feedback is triggered upon selection activation.
  final bool enableHapticFeedback;

  /// 激活时是否互斥关闭全局其他菜单或选区。
  ///
  /// Whether activation closes other active menus or selections globally.
  final bool closeOthersOnOpen;

  /// 是否将手柄、放大镜、菜单和遮罩插入根 Overlay。
  ///
  /// Whether handles, magnifier, menu, and barrier are inserted into the root [Overlay].
  final bool useRootOverlay;

  /// 复制并覆盖部分字段生成新的选区样式配置。
  ///
  /// Returns a copy of this selection style with selected fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [selectionColor]: 新的选区高亮色 / New selection highlight color.
  /// - [handleColor]: 新的手柄颜色 / New handle color.
  /// - [handleSize]: 新的手柄尺寸 / New handle size.
  /// - [selectAllOnActivate]: 新的激活全选开关 / New select-all-on-activate flag.
  /// - [autoScrollEdgeExtent]: 新的边缘滚动触发阈值 / New auto-scroll edge threshold.
  /// - [autoScrollSpeed]: 新的边缘滚动速度 / New auto-scroll speed.
  /// - [enableMagnifier]: 新的放大镜开关 / New magnifier flag.
  /// - [magnifierSize]: 新的放大镜尺寸 / New magnifier size.
  /// - [magnifierMagnification]: 新的放大镜倍率 / New magnifier magnification.
  /// - [enableKeyboardShortcuts]: 新的快捷键开关 / New keyboard shortcuts flag.
  /// - [enableHapticFeedback]: 新的触感反馈开关 / New haptic feedback flag.
  /// - [closeOthersOnOpen]: 新的全局互斥开关 / New close-others flag.
  /// - [useRootOverlay]: 新的根 Overlay 开关 / New root-overlay flag.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatSelectableSelectionStyle] 实例 / A new [ChatSelectableSelectionStyle] instance.
  ChatSelectableSelectionStyle copyWith({
    Color? selectionColor,
    Color? handleColor,
    double? handleSize,
    bool? selectAllOnActivate,
    double? autoScrollEdgeExtent,
    double? autoScrollSpeed,
    bool? enableMagnifier,
    Size? magnifierSize,
    double? magnifierMagnification,
    bool? enableKeyboardShortcuts,
    bool? enableHapticFeedback,
    bool? closeOthersOnOpen,
    bool? useRootOverlay,
  }) {
    return ChatSelectableSelectionStyle(
      selectionColor: selectionColor ?? this.selectionColor,
      handleColor: handleColor ?? this.handleColor,
      handleSize: handleSize ?? this.handleSize,
      selectAllOnActivate: selectAllOnActivate ?? this.selectAllOnActivate,
      autoScrollEdgeExtent: autoScrollEdgeExtent ?? this.autoScrollEdgeExtent,
      autoScrollSpeed: autoScrollSpeed ?? this.autoScrollSpeed,
      enableMagnifier: enableMagnifier ?? this.enableMagnifier,
      magnifierSize: magnifierSize ?? this.magnifierSize,
      magnifierMagnification: magnifierMagnification ?? this.magnifierMagnification,
      enableKeyboardShortcuts: enableKeyboardShortcuts ?? this.enableKeyboardShortcuts,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      closeOthersOnOpen: closeOthersOnOpen ?? this.closeOthersOnOpen,
      useRootOverlay: useRootOverlay ?? this.useRootOverlay,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatSelectableSelectionStyle &&
        other.selectionColor == selectionColor &&
        other.handleColor == handleColor &&
        other.handleSize == handleSize &&
        other.selectAllOnActivate == selectAllOnActivate &&
        other.autoScrollEdgeExtent == autoScrollEdgeExtent &&
        other.autoScrollSpeed == autoScrollSpeed &&
        other.enableMagnifier == enableMagnifier &&
        other.magnifierSize == magnifierSize &&
        other.magnifierMagnification == magnifierMagnification &&
        other.enableKeyboardShortcuts == enableKeyboardShortcuts &&
        other.enableHapticFeedback == enableHapticFeedback &&
        other.closeOthersOnOpen == closeOthersOnOpen &&
        other.useRootOverlay == useRootOverlay;
  }

  @override
  int get hashCode => Object.hash(
    selectionColor,
    handleColor,
    handleSize,
    selectAllOnActivate,
    autoScrollEdgeExtent,
    autoScrollSpeed,
    enableMagnifier,
    magnifierSize,
    magnifierMagnification,
    enableKeyboardShortcuts,
    enableHapticFeedback,
    closeOthersOnOpen,
    useRootOverlay,
  );
}
