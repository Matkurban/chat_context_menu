import 'package:flutter/widgets.dart';

/// 独立悬浮 Emoji 快速回应栏与单胶囊项的尺寸、间距与弹性缩放子主题。
///
/// Sub-theme defining padding, spacing, overflow button styling, and scale feedback tokens for the floating emoji reaction bar.
class ChatContextMenuReactionThemeData {
  /// 创建快速回应栏子主题数据。
  ///
  /// Creates a [ChatContextMenuReactionThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [barPadding]: 回应栏外容器内边距 / Inner padding of the reaction pill bar.
  /// - [itemPadding]: 单个表情胶囊内边距 / Inner padding of each reaction item pill.
  /// - [itemSpacing]: 相邻表情项及与 `+` 按钮之间的横向间距 / Horizontal spacing between reaction items and the `+` button.
  /// - [moreButtonSize]: `+` 更多按钮圆形直径 / Circular diameter of the `+` overflow button.
  /// - [moreButtonBackgroundColor]: `+` 按钮背景色；为 `null` 时回退 `theme.hoverColor` / Optional background color of the `+` button; falls back to `theme.hoverColor`.
  /// - [moreButtonSemanticLabel]: `+` 按钮无障碍语义标签 / Accessibility label for the `+` button.
  /// - [hoverScale]: 悬停态弹性放大倍率 / Scale multiplier while hovered.
  /// - [pressedScale]: 按压态缩放倍率 / Scale multiplier while pressed.
  /// - [scaleDuration]: 悬停/按压缩放过渡时长 / Duration of the hover/press scale animation.
  /// - [scaleCurve]: 悬停/按压缩放曲线 / Curve of the hover/press scale animation.
  const ChatContextMenuReactionThemeData({
    this.barPadding = const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
    this.itemSpacing = 0.0,
    this.moreButtonSize = 30.0,
    this.moreButtonBackgroundColor,
    this.moreButtonSemanticLabel = 'More reactions',
    this.hoverScale = 1.14,
    this.pressedScale = 0.86,
    this.scaleDuration = const Duration(milliseconds: 120),
    this.scaleCurve = Curves.easeOutBack,
  });

  /// 回应栏外容器内边距 / Inner padding of the reaction pill bar.
  final EdgeInsets barPadding;

  /// 单个表情胶囊内边距 / Inner padding of each reaction item.
  final EdgeInsets itemPadding;

  /// 相邻表情项及与 `+` 按钮之间的横向间距 / Horizontal gap between items.
  final double itemSpacing;

  /// `+` 更多按钮圆形直径 / Diameter of the circular `+` button.
  final double moreButtonSize;

  /// `+` 按钮可选背景色 / Optional background color for the `+` button.
  final Color? moreButtonBackgroundColor;

  /// `+` 按钮无障碍语义标签 / Semantic label for the `+` button.
  final String moreButtonSemanticLabel;

  /// 悬停态缩放倍率 / Scale factor when hovered.
  final double hoverScale;

  /// 按压态缩放倍率 / Scale factor when pressed.
  final double pressedScale;

  /// 缩放动画时长 / Duration of hover/press scale animation.
  final Duration scaleDuration;

  /// 缩放动画曲线 / Curve of hover/press scale animation.
  final Curve scaleCurve;

  /// 复制并覆盖部分字段生成新的回应栏子主题。
  ///
  /// Returns a copy of this reaction theme with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [barPadding]: 覆盖回应栏内边距 / Overrides [barPadding].
  /// - [itemPadding]: 覆盖单项内边距 / Overrides [itemPadding].
  /// - [itemSpacing]: 覆盖项间距 / Overrides [itemSpacing].
  /// - [moreButtonSize]: 覆盖 `+` 按钮尺寸 / Overrides [moreButtonSize].
  /// - [moreButtonBackgroundColor]: 覆盖 `+` 按钮背景色 / Overrides [moreButtonBackgroundColor].
  /// - [moreButtonSemanticLabel]: 覆盖 `+` 按钮语义标签 / Overrides [moreButtonSemanticLabel].
  /// - [hoverScale]: 覆盖悬停缩放倍率 / Overrides [hoverScale].
  /// - [pressedScale]: 覆盖按压缩放倍率 / Overrides [pressedScale].
  /// - [scaleDuration]: 覆盖缩放时长 / Overrides [scaleDuration].
  /// - [scaleCurve]: 覆盖缩放曲线 / Overrides [scaleCurve].
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuReactionThemeData] 实例 / A new [ChatContextMenuReactionThemeData] instance.
  ChatContextMenuReactionThemeData copyWith({
    EdgeInsets? barPadding,
    EdgeInsets? itemPadding,
    double? itemSpacing,
    double? moreButtonSize,
    Color? moreButtonBackgroundColor,
    String? moreButtonSemanticLabel,
    double? hoverScale,
    double? pressedScale,
    Duration? scaleDuration,
    Curve? scaleCurve,
  }) {
    return ChatContextMenuReactionThemeData(
      barPadding: barPadding ?? this.barPadding,
      itemPadding: itemPadding ?? this.itemPadding,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      moreButtonSize: moreButtonSize ?? this.moreButtonSize,
      moreButtonBackgroundColor: moreButtonBackgroundColor ?? this.moreButtonBackgroundColor,
      moreButtonSemanticLabel: moreButtonSemanticLabel ?? this.moreButtonSemanticLabel,
      hoverScale: hoverScale ?? this.hoverScale,
      pressedScale: pressedScale ?? this.pressedScale,
      scaleDuration: scaleDuration ?? this.scaleDuration,
      scaleCurve: scaleCurve ?? this.scaleCurve,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuReactionThemeData &&
        other.barPadding == barPadding &&
        other.itemPadding == itemPadding &&
        other.itemSpacing == itemSpacing &&
        other.moreButtonSize == moreButtonSize &&
        other.moreButtonBackgroundColor == moreButtonBackgroundColor &&
        other.moreButtonSemanticLabel == moreButtonSemanticLabel &&
        other.hoverScale == hoverScale &&
        other.pressedScale == pressedScale &&
        other.scaleDuration == scaleDuration &&
        other.scaleCurve == scaleCurve;
  }

  @override
  int get hashCode => Object.hash(
    barPadding,
    itemPadding,
    itemSpacing,
    moreButtonSize,
    moreButtonBackgroundColor,
    moreButtonSemanticLabel,
    hoverScale,
    pressedScale,
    scaleDuration,
    scaleCurve,
  );
}
