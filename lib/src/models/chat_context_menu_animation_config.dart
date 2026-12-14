import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';

/// 菜单弹出、关闭与二级子菜单层级切换的过渡动画配置。
///
/// Transition animation configuration for opening, dismissing, and navigating nested submenus.
class ChatContextMenuAnimationConfig {
  /// 创建动画配置对象。
  ///
  /// Creates an animation configuration.
  ///
  /// **参数 / Parameters:**
  /// - [animationStyle]: 内置动画风格，默认 [ChatContextMenuAnimationStyle.scaleFade] / Built-in animation style, defaults to [ChatContextMenuAnimationStyle.scaleFade].
  /// - [duration]: 可选的正向弹出动画时长；为空时由 [animationStyle] 与 `motionTheme` 决定 / Optional forward duration; falls back to [animationStyle] and `motionTheme` when null.
  /// - [reverseDuration]: 可选的反向关闭动画时长；为空时与正向时长一致 / Optional reverse duration; matches forward duration when null.
  /// - [transitionsBuilder]: 可选的 6 参自定义过渡动画构建器，设置时覆盖内置动画样式 / Optional 6-argument custom transition builder overriding built-in styles.
  /// - [submenuTransitionBuilder]: 可选的二级子菜单切换过渡构建器，设置时覆盖 `motionTheme.submenuTransitionBuilder` / Optional custom transition builder for nested submenu navigation overriding `motionTheme`.
  const ChatContextMenuAnimationConfig({
    this.animationStyle = ChatContextMenuAnimationStyle.scaleFade,
    this.duration,
    this.reverseDuration,
    this.transitionsBuilder,
    this.submenuTransitionBuilder,
  });

  /// 内置动画样式 / Built-in animation style.
  final ChatContextMenuAnimationStyle animationStyle;

  /// 正向弹出动画时长；为 `null` 时按 [animationStyle] 与主题解析 / Forward duration; resolved from [animationStyle] and theme when `null`.
  final Duration? duration;

  /// 反向关闭动画时长；为 `null` 时回退到正向动画时长 / Reverse duration; falls back to forward duration when `null`.
  final Duration? reverseDuration;

  /// 自定义 6 参过渡动画构建器；非空时优先于 [animationStyle] / Custom 6-argument transition builder overriding [animationStyle].
  final ChatContextMenuTransitionBuilder? transitionsBuilder;

  /// 单点覆盖的二级子菜单层级切换过渡构建器 / Per-menu override transition builder for nested submenu navigation.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 解析最终生效的正向动画时长（未注入主题时的兼容入口）。
  ///
  /// Resolves the effective forward transition duration without a theme override.
  ///
  /// **返回值 / Returns:**
  /// - 生效的正向时长 / The effective forward [Duration].
  Duration get resolvedDuration => animationStyle.resolveDuration(duration);

  /// 解析最终生效的反向关闭动画时长（未注入主题时的兼容入口）。
  ///
  /// Resolves the effective reverse transition duration without a theme override.
  ///
  /// **返回值 / Returns:**
  /// - 生效的反向时长 / The effective reverse [Duration].
  Duration get resolvedReverseDuration => reverseDuration ?? resolvedDuration;

  /// 结合动效子主题 [motion] 解析最终生效的正向动画时长。
  ///
  /// Resolves the effective forward transition duration using [motion] defaults when [duration] is null.
  ///
  /// **参数 / Parameters:**
  /// - [motion]: 动效子主题数据 / Motion sub-theme data.
  ///
  /// **返回值 / Returns:**
  /// - 生效的正向时长 / The effective forward [Duration].
  Duration resolveDurationWithTheme(ChatContextMenuMotionThemeData motion) {
    if (duration != null) return duration!;
    return switch (animationStyle) {
      ChatContextMenuAnimationStyle.scaleFade => motion.scaleFadeDuration,
      ChatContextMenuAnimationStyle.cupertinoSheet => motion.cupertinoSheetDuration,
      ChatContextMenuAnimationStyle.none => Duration.zero,
    };
  }

  /// 结合动效子主题 [motion] 解析最终生效的反向关闭动画时长。
  ///
  /// Resolves the effective reverse transition duration using [motion] defaults when [reverseDuration] is null.
  ///
  /// **参数 / Parameters:**
  /// - [motion]: 动效子主题数据 / Motion sub-theme data.
  ///
  /// **返回值 / Returns:**
  /// - 生效的反向时长 / The effective reverse [Duration].
  Duration resolveReverseDurationWithTheme(ChatContextMenuMotionThemeData motion) {
    return reverseDuration ?? resolveDurationWithTheme(motion);
  }

  /// 是否应启用内置 Cupertino 操作菜单回弹动画 / Whether the built-in Cupertino sheet transition should be applied.
  bool get usesCupertinoSheet =>
      animationStyle == ChatContextMenuAnimationStyle.cupertinoSheet && transitionsBuilder == null;

  /// 复制并覆盖部分字段生成新的动画配置。
  ///
  /// Returns a copy of this configuration with selected fields overridden.
  ///
  /// **参数 / Parameters:**
  /// - [animationStyle]: 新的动画样式 / New animation style.
  /// - [duration]: 新的正向时长 / New forward duration.
  /// - [reverseDuration]: 新的反向时长 / New reverse duration.
  /// - [transitionsBuilder]: 新的自定义过渡构建器 / New custom transition builder.
  /// - [submenuTransitionBuilder]: 新的二级子菜单切换过渡构建器 / New custom submenu transition builder.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuAnimationConfig] 实例 / A new [ChatContextMenuAnimationConfig] instance.
  ChatContextMenuAnimationConfig copyWith({
    ChatContextMenuAnimationStyle? animationStyle,
    Duration? duration,
    Duration? reverseDuration,
    ChatContextMenuTransitionBuilder? transitionsBuilder,
    ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder,
  }) {
    return ChatContextMenuAnimationConfig(
      animationStyle: animationStyle ?? this.animationStyle,
      duration: duration ?? this.duration,
      reverseDuration: reverseDuration ?? this.reverseDuration,
      transitionsBuilder: transitionsBuilder ?? this.transitionsBuilder,
      submenuTransitionBuilder: submenuTransitionBuilder ?? this.submenuTransitionBuilder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuAnimationConfig &&
        other.animationStyle == animationStyle &&
        other.duration == duration &&
        other.reverseDuration == reverseDuration &&
        other.transitionsBuilder == transitionsBuilder &&
        other.submenuTransitionBuilder == submenuTransitionBuilder;
  }

  @override
  int get hashCode => Object.hash(
    animationStyle,
    duration,
    reverseDuration,
    transitionsBuilder,
    submenuTransitionBuilder,
  );
}
