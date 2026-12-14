import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// 向下传递 [ChatContextMenuThemeData] 的纯 `InheritedTheme` 组件。
///
/// Pure `InheritedTheme` widget that propagates [ChatContextMenuThemeData] down the widget tree and across routes.
class ChatContextMenuTheme extends InheritedTheme {
  /// 创建一个上下文菜单主题作用域。
  ///
  /// Creates a [ChatContextMenuTheme] scope.
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [data]: 要提供的主题数据 / The [ChatContextMenuThemeData] provided to descendants.
  /// - [child]: 子组件树 / The subtree receiving this theme.
  const ChatContextMenuTheme({super.key, required this.data, required super.child});

  /// 当前作用域提供的主题数据。
  ///
  /// Theme data supplied by this scope.
  final ChatContextMenuThemeData data;

  /// 获取最近的 [ChatContextMenuThemeData]，若未挂载则按平台亮度自动回退。
  ///
  /// Returns the nearest [ChatContextMenuThemeData], or automatically resolves from platform brightness if absent.
  ///
  /// **参数 / Parameters:**
  /// - [context]: 构建上下文 / Build context.
  ///
  /// **返回值 / Returns:**
  /// - 生效的主题数据 / The resolved [ChatContextMenuThemeData].
  static ChatContextMenuThemeData of(BuildContext context) {
    return maybeOf(context) ?? resolve(context);
  }

  /// 尝试获取最近的显式 [ChatContextMenuThemeData]，不存在时返回 `null`。
  ///
  /// Returns the nearest explicit [ChatContextMenuThemeData], or `null` if none is found.
  ///
  /// **参数 / Parameters:**
  /// - [context]: 构建上下文 / Build context.
  ///
  /// **返回值 / Returns:**
  /// - 找到的主题数据或 `null` / The nearest [ChatContextMenuThemeData] or `null`.
  static ChatContextMenuThemeData? maybeOf(BuildContext context) {
    final ChatContextMenuTheme? theme = context
        .dependOnInheritedWidgetOfExactType<ChatContextMenuTheme>();
    return theme?.data;
  }

  /// 解析当前上下文的生效主题（优先显式主题，其次跟随 `MediaQuery.platformBrightnessOf`）。
  ///
  /// Resolves the effective theme from [context] (explicit ancestor theme first, then `MediaQuery.platformBrightnessOf`).
  ///
  /// **参数 / Parameters:**
  /// - [context]: 构建上下文 / Build context.
  ///
  /// **返回值 / Returns:**
  /// - 生效的 [ChatContextMenuThemeData] / The effective [ChatContextMenuThemeData].
  static ChatContextMenuThemeData resolve(BuildContext context) {
    final ChatContextMenuThemeData? inherited = maybeOf(context);
    if (inherited != null) return inherited;
    final Brightness brightness = MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    return ChatContextMenuThemeData.fromBrightness(brightness);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return ChatContextMenuTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(ChatContextMenuTheme oldWidget) => data != oldWidget.data;
}
