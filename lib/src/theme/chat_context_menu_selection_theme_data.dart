import 'package:flutter/widgets.dart';

/// `ChatSelectableText` 选区手柄几何、放大镜外观与内置默认菜单文案子主题。
///
/// Sub-theme defining default selection handle geometry, magnifier lens metrics, and built-in action labels for `ChatSelectableText`.
class ChatContextMenuSelectionThemeData {
  /// 创建选区子主题数据。
  ///
  /// Creates a [ChatContextMenuSelectionThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [handleSize]: 选区手柄默认宽度 / Default selection handle width.
  /// - [handleStrokeWidth]: 手柄竖线描边宽度 / Vertical stem width of selection handles.
  /// - [handleRadiusRatio]: 手柄圆头半径相对宽度的比例 / Circular cap radius ratio relative to handle width.
  /// - [handleTouchPadding]: 手柄四周扩展触摸热区 / Extra touch hit-area padding around handles.
  /// - [magnifierSize]: 放大镜默认尺寸 / Default magnifier lens size.
  /// - [magnifierMagnification]: 放大镜默认倍率 / Default magnifier magnification scale.
  /// - [magnifierVerticalLift]: 放大镜相对拖拽焦点的垂直抬升距离 / Vertical lift keeping the lens above the drag point.
  /// - [magnifierEdgePadding]: 放大镜距视口边缘的安全留白 / Minimum viewport edge clearance for the magnifier.
  /// - [magnifierBorderWidth]: 放大镜外框描边宽度 / Outline border width of the magnifier lens.
  /// - [magnifierBorderRadius]: 放大镜自定义圆角；为 `null` 时默认全胶囊圆角 / Optional custom lens border radius; defaults to pill radius when null.
  /// - [copyLabel]: 默认“复制”操作项文案 / Default label for the built-in Copy action.
  /// - [selectAllLabel]: 默认“全选”操作项文案 / Default label for the built-in Select All action.
  const ChatContextMenuSelectionThemeData({
    this.handleSize = 16.0,
    this.handleStrokeWidth = 2.5,
    this.handleRadiusRatio = 1 / 3,
    this.handleTouchPadding = 8.0,
    this.magnifierSize = const Size(84, 48),
    this.magnifierMagnification = 1.35,
    this.magnifierVerticalLift = 52.0,
    this.magnifierEdgePadding = 8.0,
    this.magnifierBorderWidth = 1.0,
    this.magnifierBorderRadius,
    this.copyLabel = 'Copy',
    this.selectAllLabel = 'Select All',
  });

  /// 选区手柄默认宽度 / Default selection handle width.
  final double handleSize;

  /// 手柄竖线宽度 / Stem stroke width of selection handles.
  final double handleStrokeWidth;

  /// 手柄圆头半径与宽度之比 / Ratio of circular cap radius to handle width.
  final double handleRadiusRatio;

  /// 手柄触摸热区扩展内边距 / Extra touch hit-area padding around handles.
  final double handleTouchPadding;

  /// 放大镜默认尺寸 / Default magnifier lens size.
  final Size magnifierSize;

  /// 放大镜默认倍率 / Default magnifier magnification scale.
  final double magnifierMagnification;

  /// 放大镜相对拖拽焦点的垂直抬升距离 / Vertical lift above the drag focal point.
  final double magnifierVerticalLift;

  /// 放大镜距视口边缘留白 / Viewport edge margin for the magnifier.
  final double magnifierEdgePadding;

  /// 放大镜外框描边宽度 / Border width of the magnifier lens.
  final double magnifierBorderWidth;

  /// 放大镜可选圆角（为空时默认胶囊圆角） / Optional custom magnifier border radius.
  final BorderRadius? magnifierBorderRadius;

  /// 默认复制按钮文案 / Default label for the Copy action.
  final String copyLabel;

  /// 默认全选按钮文案 / Default label for the Select All action.
  final String selectAllLabel;

  /// 复制并覆盖部分字段生成新的选区子主题。
  ///
  /// Returns a copy of this selection theme with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [handleSize]: 覆盖手柄宽度 / Overrides [handleSize].
  /// - [handleStrokeWidth]: 覆盖手柄竖线宽度 / Overrides [handleStrokeWidth].
  /// - [handleRadiusRatio]: 覆盖圆头半径比例 / Overrides [handleRadiusRatio].
  /// - [handleTouchPadding]: 覆盖触摸热区内边距 / Overrides [handleTouchPadding].
  /// - [magnifierSize]: 覆盖放大镜尺寸 / Overrides [magnifierSize].
  /// - [magnifierMagnification]: 覆盖放大镜倍率 / Overrides [magnifierMagnification].
  /// - [magnifierVerticalLift]: 覆盖放大镜垂直抬升距离 / Overrides [magnifierVerticalLift].
  /// - [magnifierEdgePadding]: 覆盖放大镜视口留白 / Overrides [magnifierEdgePadding].
  /// - [magnifierBorderWidth]: 覆盖放大镜描边宽度 / Overrides [magnifierBorderWidth].
  /// - [magnifierBorderRadius]: 覆盖放大镜圆角 / Overrides [magnifierBorderRadius].
  /// - [copyLabel]: 覆盖复制文案 / Overrides [copyLabel].
  /// - [selectAllLabel]: 覆盖全选文案 / Overrides [selectAllLabel].
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuSelectionThemeData] 实例 / A new [ChatContextMenuSelectionThemeData] instance.
  ChatContextMenuSelectionThemeData copyWith({
    double? handleSize,
    double? handleStrokeWidth,
    double? handleRadiusRatio,
    double? handleTouchPadding,
    Size? magnifierSize,
    double? magnifierMagnification,
    double? magnifierVerticalLift,
    double? magnifierEdgePadding,
    double? magnifierBorderWidth,
    BorderRadius? magnifierBorderRadius,
    String? copyLabel,
    String? selectAllLabel,
  }) {
    return ChatContextMenuSelectionThemeData(
      handleSize: handleSize ?? this.handleSize,
      handleStrokeWidth: handleStrokeWidth ?? this.handleStrokeWidth,
      handleRadiusRatio: handleRadiusRatio ?? this.handleRadiusRatio,
      handleTouchPadding: handleTouchPadding ?? this.handleTouchPadding,
      magnifierSize: magnifierSize ?? this.magnifierSize,
      magnifierMagnification: magnifierMagnification ?? this.magnifierMagnification,
      magnifierVerticalLift: magnifierVerticalLift ?? this.magnifierVerticalLift,
      magnifierEdgePadding: magnifierEdgePadding ?? this.magnifierEdgePadding,
      magnifierBorderWidth: magnifierBorderWidth ?? this.magnifierBorderWidth,
      magnifierBorderRadius: magnifierBorderRadius ?? this.magnifierBorderRadius,
      copyLabel: copyLabel ?? this.copyLabel,
      selectAllLabel: selectAllLabel ?? this.selectAllLabel,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuSelectionThemeData &&
        other.handleSize == handleSize &&
        other.handleStrokeWidth == handleStrokeWidth &&
        other.handleRadiusRatio == handleRadiusRatio &&
        other.handleTouchPadding == handleTouchPadding &&
        other.magnifierSize == magnifierSize &&
        other.magnifierMagnification == magnifierMagnification &&
        other.magnifierVerticalLift == magnifierVerticalLift &&
        other.magnifierEdgePadding == magnifierEdgePadding &&
        other.magnifierBorderWidth == magnifierBorderWidth &&
        other.magnifierBorderRadius == magnifierBorderRadius &&
        other.copyLabel == copyLabel &&
        other.selectAllLabel == selectAllLabel;
  }

  @override
  int get hashCode => Object.hash(
    handleSize,
    handleStrokeWidth,
    handleRadiusRatio,
    handleTouchPadding,
    magnifierSize,
    magnifierMagnification,
    magnifierVerticalLift,
    magnifierEdgePadding,
    magnifierBorderWidth,
    magnifierBorderRadius,
    copyLabel,
    selectAllLabel,
  );
}
