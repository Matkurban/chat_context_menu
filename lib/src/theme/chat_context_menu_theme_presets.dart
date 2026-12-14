import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// 内置亮暗主题预设常量集合，供 [ChatContextMenuThemeData.light] 与 [ChatContextMenuThemeData.dark] 复用。
///
/// Built-in light and dark theme preset constants shared by [ChatContextMenuThemeData.light] and [ChatContextMenuThemeData.dark].
class ChatContextMenuThemePresets {
  /// 私有构造函数，防止实例化 / Private constructor to prevent instantiation.
  const ChatContextMenuThemePresets._();

  /// 内置高颜值浅色主题预设 / Built-in light theme preset.
  static const ChatContextMenuThemeData light = ChatContextMenuThemeData(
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

  /// 内置高颜值深色主题预设 / Built-in dark theme preset.
  static const ChatContextMenuThemeData dark = ChatContextMenuThemeData(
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
