import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 企业级上下文菜单与可选择文本的亮暗自适应主题数据模型，集中管理全部颜色、字体排版、圆角、图标尺寸与间距令牌，避免组件内部硬编码不可定制样式。
///
/// Adaptive light and dark theme data model for `ChatContextMenu` and `ChatSelectableText`, centralizing all color, typography, corner radius, icon size, and spacing tokens with zero hardcoded widget-internal styles.
class ChatContextMenuThemeData {
  /// 创建自定义主题数据。
  ///
  /// Creates a custom [ChatContextMenuThemeData].
  const ChatContextMenuThemeData({
    required this.surfaceColor,
    required this.borderColor,
    required this.dividerColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.iconColor,
    required this.destructiveColor,
    required this.disabledColor,
    required this.hoverColor,
    required this.pressedColor,
    required this.selectedReactionBackgroundColor,
    required this.badgeBackgroundColor,
    required this.badgeTextColor,
    required this.selectionColor,
    required this.handleColor,
    required this.barrierColor,
    required this.borderRadius,
    required this.shadows,
    required this.labelStyle,
    required this.shortcutStyle,
    this.defaultTextStyle = const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.25,
      decoration: TextDecoration.none,
    ),
    this.gridLabelStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
      decoration: TextDecoration.none,
    ),
    this.badgeTextStyle = const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      height: 1.1,
      decoration: TextDecoration.none,
    ),
    this.reactionEmojiStyle = const TextStyle(
      fontSize: 20,
      height: 1.1,
      decoration: TextDecoration.none,
    ),
    this.tileBorderRadius = const BorderRadius.all(Radius.circular(8)),
    this.badgeBorderRadius = const BorderRadius.all(Radius.circular(8)),
    this.reactionBarBorderRadius = const BorderRadius.all(Radius.circular(24)),
    this.reactionItemBorderRadius = const BorderRadius.all(Radius.circular(18)),
    this.iconSize = 18.0,
    this.submenuIndicatorSize = 14.0,
    this.moreReactionIconSize = 16.0,
    this.dividerThickness = 0.75,
    this.borderWidth = 0.75,
    this.reactionBarSpacing = 8.0,
  });

  /// 创建内置高颜值浅色主题。
  ///
  /// Creates the built-in light theme preset.
  ///
  /// **返回值 / Returns:**
  /// - 浅色模式 [ChatContextMenuThemeData] / Light-mode [ChatContextMenuThemeData].
  factory ChatContextMenuThemeData.light() {
    return const ChatContextMenuThemeData(
      surfaceColor: Color(0xFFFDFDFE),
      borderColor: Color(0x14000000),
      dividerColor: Color(0x12000000),
      textColor: Color(0xFF18181B),
      secondaryTextColor: Color(0xFF71717A),
      iconColor: Color(0xFF27272A),
      destructiveColor: Color(0xFFDC2626),
      disabledColor: Color(0x6118181B),
      hoverColor: Color(0x0D000000),
      pressedColor: Color(0x18000000),
      selectedReactionBackgroundColor: Color(0x220EA5E9),
      badgeBackgroundColor: Color(0xFFEF4444),
      badgeTextColor: Color(0xFFFFFFFF),
      selectionColor: Color(0x380EA5E9),
      handleColor: Color(0xFF0284C7),
      barrierColor: Color(0x00000000),
      borderRadius: BorderRadius.all(Radius.circular(12)),
      shadows: <BoxShadow>[
        BoxShadow(color: Color(0x1A000000), blurRadius: 20, offset: Offset(0, 8)),
        BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 1)),
      ],
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.25,
        decoration: TextDecoration.none,
      ),
      shortcutStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.2,
        decoration: TextDecoration.none,
      ),
    );
  }

  /// 创建内置高颜值深色主题。
  ///
  /// Creates the built-in dark theme preset.
  ///
  /// **返回值 / Returns:**
  /// - 深色模式 [ChatContextMenuThemeData] / Dark-mode [ChatContextMenuThemeData].
  factory ChatContextMenuThemeData.dark() {
    return const ChatContextMenuThemeData(
      surfaceColor: Color(0xFF24262B),
      borderColor: Color(0x1FFFFFFF),
      dividerColor: Color(0x18FFFFFF),
      textColor: Color(0xFFF4F4F5),
      secondaryTextColor: Color(0xFFA1A1AA),
      iconColor: Color(0xFFE4E4E7),
      destructiveColor: Color(0xFFF87171),
      disabledColor: Color(0x61F4F4F5),
      hoverColor: Color(0x14FFFFFF),
      pressedColor: Color(0x24FFFFFF),
      selectedReactionBackgroundColor: Color(0x3338BDF8),
      badgeBackgroundColor: Color(0xFFEF4444),
      badgeTextColor: Color(0xFFFFFFFF),
      selectionColor: Color(0x4738BDF8),
      handleColor: Color(0xFF38BDF8),
      barrierColor: Color(0x00000000),
      borderRadius: BorderRadius.all(Radius.circular(12)),
      shadows: <BoxShadow>[
        BoxShadow(color: Color(0x52000000), blurRadius: 24, offset: Offset(0, 10)),
        BoxShadow(color: Color(0x26000000), blurRadius: 6, offset: Offset(0, 2)),
      ],
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.25,
        decoration: TextDecoration.none,
      ),
      shortcutStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        height: 1.2,
        decoration: TextDecoration.none,
      ),
    );
  }

  /// 根据系统亮度自动选择内置浅色或深色主题。
  ///
  /// Returns the matching built-in light or dark theme for [brightness].
  ///
  /// **参数 / Parameters:**
  /// - [brightness]: 当前平台或应用亮度 / Platform or application [Brightness].
  ///
  /// **返回值 / Returns:**
  /// - 对应亮度的 [ChatContextMenuThemeData] / Matching [ChatContextMenuThemeData].
  factory ChatContextMenuThemeData.fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark
        ? ChatContextMenuThemeData.dark()
        : ChatContextMenuThemeData.light();
  }

  /// 菜单外壳与回应栏背景色 / Surface color of the menu shell and reaction bar.
  final Color surfaceColor;

  /// 外壳边框色 / Border color of the menu shell and reaction bar.
  final Color borderColor;

  /// 列表分割线颜色 / Divider color between menu items.
  final Color dividerColor;

  /// 主要文字颜色 / Primary label text color.
  final Color textColor;

  /// 次要文字与快捷键提示颜色 / Secondary label and shortcut hint color.
  final Color secondaryTextColor;

  /// 常规图标颜色 / Default icon tint color.
  final Color iconColor;

  /// 危险操作高亮色 / Emphasis color for destructive actions.
  final Color destructiveColor;

  /// 禁用状态文字与图标颜色 / Dimmed color for disabled actions.
  final Color disabledColor;

  /// 悬停与键盘聚焦背景色 / Background highlight for hovered or focused actions.
  final Color hoverColor;

  /// 按压状态背景色 / Background highlight while an action is pressed.
  final Color pressedColor;

  /// 已选中的 Emoji 回应胶囊背景色 / Highlight fill color for selected reactions.
  final Color selectedReactionBackgroundColor;

  /// 角标背景色 / Background color for action badges.
  final Color badgeBackgroundColor;

  /// 角标文字颜色 / Foreground text color for action badges.
  final Color badgeTextColor;

  /// 文本选区高亮色 / Selection highlight fill color for selectable text.
  final Color selectionColor;

  /// 文本选区手柄颜色 / Selection handle color for selectable text.
  final Color handleColor;

  /// 默认模态遮罩颜色 / Default modal barrier color.
  final Color barrierColor;

  /// 默认菜单圆角 / Default border radius of the menu shell.
  final BorderRadius borderRadius;

  /// 默认菜单阴影列表 / Default elevation shadows of the menu shell.
  final List<BoxShadow> shadows;

  /// 默认操作项文字样式（列表与横向栏） / Default text style for list and bar action labels.
  final TextStyle labelStyle;

  /// 默认快捷键提示文字样式 / Default text style for shortcut hints.
  final TextStyle shortcutStyle;

  /// 菜单路由与浮层的默认基础文本样式（用于 `DefaultTextStyle` 隔离） / Base text style injected into menu routes and overlays via `DefaultTextStyle`.
  final TextStyle defaultTextStyle;

  /// 宫格布局操作项文案样式 / Text style for action labels in grid layout.
  final TextStyle gridLabelStyle;

  /// 操作项角标文字样式 / Text style for action badge text.
  final TextStyle badgeTextStyle;

  /// Emoji 快速回应项文字样式 / Text style for emoji glyphs in the reaction bar.
  final TextStyle reactionEmojiStyle;

  /// 单个操作项悬停/按压态圆角 / Corner radius for action tile hover/pressed highlights.
  final BorderRadius tileBorderRadius;

  /// 角标胶囊圆角 / Corner radius for action badge pills.
  final BorderRadius badgeBorderRadius;

  /// 独立悬浮回应栏外轮廓圆角 / Outer corner radius for the floating reaction bar pill.
  final BorderRadius reactionBarBorderRadius;

  /// 单个表情回应项的胶囊圆角 / Corner radius for each reaction item pill.
  final BorderRadius reactionItemBorderRadius;

  /// 菜单操作项默认图标尺寸 / Default icon size for action tiles.
  final double iconSize;

  /// 二级子菜单箭头指示器尺寸 / Icon size for submenu chevron indicators.
  final double submenuIndicatorSize;

  /// 回应栏 `+` 更多按钮图标尺寸 / Icon size for the reaction bar `+` overflow button.
  final double moreReactionIconSize;

  /// 菜单分割线粗细 / Thickness of panel dividers.
  final double dividerThickness;

  /// 菜单与回应栏默认描边宽度 / Default outline stroke width for shells and reaction bars.
  final double borderWidth;

  /// 独立悬浮回应栏与菜单主体外壳之间的默认间距 / Default vertical gap between the floating reaction bar and menu shell.
  final double reactionBarSpacing;

  /// 解析并补齐颜色与无下划线兜底的浮层默认基础文本样式。
  ///
  /// Resolves [defaultTextStyle] with [textColor] fallback and `TextDecoration.none` safeguard.
  TextStyle get resolvedDefaultTextStyle => defaultTextStyle.copyWith(
    color: defaultTextStyle.color ?? textColor,
    decoration: defaultTextStyle.decoration ?? TextDecoration.none,
  );

  /// 复制并覆盖部分字段生成新的主题数据。
  ///
  /// Returns a copy of this theme data with the specified fields replaced.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuThemeData] 实例 / A new [ChatContextMenuThemeData] instance.
  ChatContextMenuThemeData copyWith({
    Color? surfaceColor,
    Color? borderColor,
    Color? dividerColor,
    Color? textColor,
    Color? secondaryTextColor,
    Color? iconColor,
    Color? destructiveColor,
    Color? disabledColor,
    Color? hoverColor,
    Color? pressedColor,
    Color? selectedReactionBackgroundColor,
    Color? badgeBackgroundColor,
    Color? badgeTextColor,
    Color? selectionColor,
    Color? handleColor,
    Color? barrierColor,
    BorderRadius? borderRadius,
    List<BoxShadow>? shadows,
    TextStyle? labelStyle,
    TextStyle? shortcutStyle,
    TextStyle? defaultTextStyle,
    TextStyle? gridLabelStyle,
    TextStyle? badgeTextStyle,
    TextStyle? reactionEmojiStyle,
    BorderRadius? tileBorderRadius,
    BorderRadius? badgeBorderRadius,
    BorderRadius? reactionBarBorderRadius,
    BorderRadius? reactionItemBorderRadius,
    double? iconSize,
    double? submenuIndicatorSize,
    double? moreReactionIconSize,
    double? dividerThickness,
    double? borderWidth,
    double? reactionBarSpacing,
  }) {
    return ChatContextMenuThemeData(
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      dividerColor: dividerColor ?? this.dividerColor,
      textColor: textColor ?? this.textColor,
      secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
      iconColor: iconColor ?? this.iconColor,
      destructiveColor: destructiveColor ?? this.destructiveColor,
      disabledColor: disabledColor ?? this.disabledColor,
      hoverColor: hoverColor ?? this.hoverColor,
      pressedColor: pressedColor ?? this.pressedColor,
      selectedReactionBackgroundColor:
          selectedReactionBackgroundColor ?? this.selectedReactionBackgroundColor,
      badgeBackgroundColor: badgeBackgroundColor ?? this.badgeBackgroundColor,
      badgeTextColor: badgeTextColor ?? this.badgeTextColor,
      selectionColor: selectionColor ?? this.selectionColor,
      handleColor: handleColor ?? this.handleColor,
      barrierColor: barrierColor ?? this.barrierColor,
      borderRadius: borderRadius ?? this.borderRadius,
      shadows: shadows ?? this.shadows,
      labelStyle: labelStyle ?? this.labelStyle,
      shortcutStyle: shortcutStyle ?? this.shortcutStyle,
      defaultTextStyle: defaultTextStyle ?? this.defaultTextStyle,
      gridLabelStyle: gridLabelStyle ?? this.gridLabelStyle,
      badgeTextStyle: badgeTextStyle ?? this.badgeTextStyle,
      reactionEmojiStyle: reactionEmojiStyle ?? this.reactionEmojiStyle,
      tileBorderRadius: tileBorderRadius ?? this.tileBorderRadius,
      badgeBorderRadius: badgeBorderRadius ?? this.badgeBorderRadius,
      reactionBarBorderRadius: reactionBarBorderRadius ?? this.reactionBarBorderRadius,
      reactionItemBorderRadius: reactionItemBorderRadius ?? this.reactionItemBorderRadius,
      iconSize: iconSize ?? this.iconSize,
      submenuIndicatorSize: submenuIndicatorSize ?? this.submenuIndicatorSize,
      moreReactionIconSize: moreReactionIconSize ?? this.moreReactionIconSize,
      dividerThickness: dividerThickness ?? this.dividerThickness,
      borderWidth: borderWidth ?? this.borderWidth,
      reactionBarSpacing: reactionBarSpacing ?? this.reactionBarSpacing,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuThemeData &&
        other.surfaceColor == surfaceColor &&
        other.borderColor == borderColor &&
        other.dividerColor == dividerColor &&
        other.textColor == textColor &&
        other.secondaryTextColor == secondaryTextColor &&
        other.iconColor == iconColor &&
        other.destructiveColor == destructiveColor &&
        other.disabledColor == disabledColor &&
        other.hoverColor == hoverColor &&
        other.pressedColor == pressedColor &&
        other.selectedReactionBackgroundColor == selectedReactionBackgroundColor &&
        other.badgeBackgroundColor == badgeBackgroundColor &&
        other.badgeTextColor == badgeTextColor &&
        other.selectionColor == selectionColor &&
        other.handleColor == handleColor &&
        other.barrierColor == barrierColor &&
        other.borderRadius == borderRadius &&
        listEquals(other.shadows, shadows) &&
        other.labelStyle == labelStyle &&
        other.shortcutStyle == shortcutStyle &&
        other.defaultTextStyle == defaultTextStyle &&
        other.gridLabelStyle == gridLabelStyle &&
        other.badgeTextStyle == badgeTextStyle &&
        other.reactionEmojiStyle == reactionEmojiStyle &&
        other.tileBorderRadius == tileBorderRadius &&
        other.badgeBorderRadius == badgeBorderRadius &&
        other.reactionBarBorderRadius == reactionBarBorderRadius &&
        other.reactionItemBorderRadius == reactionItemBorderRadius &&
        other.iconSize == iconSize &&
        other.submenuIndicatorSize == submenuIndicatorSize &&
        other.moreReactionIconSize == moreReactionIconSize &&
        other.dividerThickness == dividerThickness &&
        other.borderWidth == borderWidth &&
        other.reactionBarSpacing == reactionBarSpacing;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    surfaceColor,
    borderColor,
    dividerColor,
    textColor,
    secondaryTextColor,
    iconColor,
    destructiveColor,
    disabledColor,
    hoverColor,
    pressedColor,
    selectedReactionBackgroundColor,
    badgeBackgroundColor,
    badgeTextColor,
    selectionColor,
    handleColor,
    barrierColor,
    borderRadius,
    Object.hashAll(shadows),
    labelStyle,
    shortcutStyle,
    defaultTextStyle,
    gridLabelStyle,
    badgeTextStyle,
    reactionEmojiStyle,
    tileBorderRadius,
    badgeBorderRadius,
    reactionBarBorderRadius,
    reactionItemBorderRadius,
    iconSize,
    submenuIndicatorSize,
    moreReactionIconSize,
    dividerThickness,
    borderWidth,
    reactionBarSpacing,
  ]);
}
