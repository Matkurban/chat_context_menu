import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 企业级上下文菜单与可选择文本的亮暗自适应主题数据模型。
///
/// Adaptive light and dark theme data model for `ChatContextMenu` and `ChatSelectableText`.
class ChatContextMenuThemeData {
  /// 创建自定义主题数据。
  ///
  /// Creates a custom [ChatContextMenuThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [surfaceColor]: 菜单与回应栏背景色 / Surface color of the menu shell and reaction bar.
  /// - [borderColor]: 菜单与回应栏描边色 / Subtle border color of the menu shell and reaction bar.
  /// - [dividerColor]: 菜单分割线颜色 / Divider color between action rows.
  /// - [textColor]: 常规操作项文字颜色 / Primary text color for menu actions.
  /// - [secondaryTextColor]: 快捷键提示与次要文本颜色 / Secondary text color for shortcuts and hints.
  /// - [iconColor]: 常规图标颜色 / Default icon tint color.
  /// - [destructiveColor]: 危险操作项文字与图标颜色 / Emphasis color for destructive actions.
  /// - [disabledColor]: 禁用操作项文字与图标颜色 / Dimmed color for disabled actions.
  /// - [hoverColor]: 悬停/焦点高亮背景色 / Background color when hovered or focused.
  /// - [pressedColor]: 按压态背景色 / Background color while pressed.
  /// - [selectedReactionBackgroundColor]: 已选 Emoji 回应项的高亮底色 / Highlight fill color for selected reactions.
  /// - [badgeBackgroundColor]: 角标底色 / Background fill color for action badges.
  /// - [badgeTextColor]: 角标文字颜色 / Text color for action badges.
  /// - [selectionColor]: 可选择文本的选区高亮色 / Selection highlight fill color for selectable text.
  /// - [handleColor]: 可选择文本的拖拽手柄颜色 / Selection handle color for selectable text.
  /// - [barrierColor]: 默认遮罩颜色 / Default modal barrier color.
  /// - [borderRadius]: 默认菜单圆角 / Default corner radius for the menu shell.
  /// - [shadows]: 默认菜单投影列表 / Default elevation shadows for the menu shell.
  /// - [labelStyle]: 默认操作项文案样式 / Default text style for action labels.
  /// - [shortcutStyle]: 默认快捷键提示样式 / Default text style for shortcut hints.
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

  /// 菜单外壳与回应栏背景色。
  ///
  /// Surface color of the menu shell and reaction bar.
  final Color surfaceColor;

  /// 外壳边框色。
  ///
  /// Border color of the menu shell.
  final Color borderColor;

  /// 列表分割线颜色。
  ///
  /// Divider color between vertical menu items.
  final Color dividerColor;

  /// 主要文字颜色。
  ///
  /// Primary label text color.
  final Color textColor;

  /// 次要文字与快捷键提示颜色。
  ///
  /// Secondary label and shortcut hint color.
  final Color secondaryTextColor;

  /// 常规图标颜色。
  ///
  /// Default icon color.
  final Color iconColor;

  /// 危险操作高亮色。
  ///
  /// Color used for destructive actions.
  final Color destructiveColor;

  /// 禁用状态文字与图标颜色。
  ///
  /// Color used for disabled actions.
  final Color disabledColor;

  /// 悬停与键盘聚焦背景色。
  ///
  /// Background highlight for hovered or focused actions.
  final Color hoverColor;

  /// 按压状态背景色。
  ///
  /// Background highlight while an action is pressed.
  final Color pressedColor;

  /// 已选中的 Emoji 回应胶囊背景色。
  ///
  /// Background highlight for selected reaction pills.
  final Color selectedReactionBackgroundColor;

  /// 角标背景色。
  ///
  /// Background color for action badges.
  final Color badgeBackgroundColor;

  /// 角标文字颜色。
  ///
  /// Foreground text color for action badges.
  final Color badgeTextColor;

  /// 文本选区高亮色。
  ///
  /// Selection highlight color for selectable text.
  final Color selectionColor;

  /// 文本选区手柄颜色。
  ///
  /// Selection handle color for selectable text.
  final Color handleColor;

  /// 默认模态遮罩颜色。
  ///
  /// Default modal barrier color.
  final Color barrierColor;

  /// 默认菜单圆角。
  ///
  /// Default border radius of the menu shell.
  final BorderRadius borderRadius;

  /// 默认菜单阴影列表。
  ///
  /// Default shadows of the menu shell.
  final List<BoxShadow> shadows;

  /// 默认操作项文字样式。
  ///
  /// Default text style for action labels.
  final TextStyle labelStyle;

  /// 默认快捷键提示文字样式。
  ///
  /// Default text style for shortcut hints.
  final TextStyle shortcutStyle;

  /// 复制并覆盖部分字段生成新的主题数据。
  ///
  /// Returns a copy of this theme data with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [surfaceColor]: 新的菜单表面色 / New surface color.
  /// - [borderColor]: 新的边框色 / New border color.
  /// - [dividerColor]: 新的分割线颜色 / New divider color.
  /// - [textColor]: 新的主文字颜色 / New primary text color.
  /// - [secondaryTextColor]: 新的次要文字颜色 / New secondary text color.
  /// - [iconColor]: 新的图标颜色 / New icon color.
  /// - [destructiveColor]: 新的危险操作色 / New destructive color.
  /// - [disabledColor]: 新的禁用状态色 / New disabled color.
  /// - [hoverColor]: 新的悬停/聚焦色 / New hover/focus color.
  /// - [pressedColor]: 新的按压色 / New pressed color.
  /// - [selectedReactionBackgroundColor]: 新的已选回应底色 / New selected reaction fill color.
  /// - [badgeBackgroundColor]: 新的角标底色 / New badge background color.
  /// - [badgeTextColor]: 新的角标文字色 / New badge text color.
  /// - [selectionColor]: 新的选区高亮色 / New selection highlight color.
  /// - [handleColor]: 新的手柄颜色 / New handle color.
  /// - [barrierColor]: 新的遮罩颜色 / New barrier color.
  /// - [borderRadius]: 新的默认圆角 / New default border radius.
  /// - [shadows]: 新的默认阴影列表 / New default shadows.
  /// - [labelStyle]: 新的操作文案样式 / New action label style.
  /// - [shortcutStyle]: 新的快捷键提示样式 / New shortcut text style.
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
        other.shortcutStyle == shortcutStyle;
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
  ]);
}
