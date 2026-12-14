import 'package:chat_context_menu/src/enums/chat_context_menu_animation_style.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';

/// 菜单弹出与关闭过渡动画配置。
///
/// Transition animation configuration for opening and dismissing the context menu.
class ChatContextMenuAnimationConfig {
  /// 创建动画配置对象。
  ///
  /// Creates an animation configuration.
  ///
  /// **参数 / Parameters:**
  /// - [animationStyle]: 内置动画风格，默认 [ChatContextMenuAnimationStyle.scaleFade] / Built-in animation style, defaults to [ChatContextMenuAnimationStyle.scaleFade].
  /// - [duration]: 可选的正向弹出动画时长；为空时由 [animationStyle] 决定 / Optional forward duration; falls back to [animationStyle] default when null.
  /// - [reverseDuration]: 可选的反向关闭动画时长；为空时与正向时长一致 / Optional reverse duration; matches forward duration when null.
  /// - [transitionsBuilder]: 可选的 6 参自定义过渡动画构建器，设置时覆盖内置动画样式 / Optional 6-argument custom transition builder overriding built-in styles.
  const ChatContextMenuAnimationConfig({
    this.animationStyle = ChatContextMenuAnimationStyle.scaleFade,
    this.duration,
    this.reverseDuration,
    this.transitionsBuilder,
  });

  /// 内置动画样式。
  ///
  /// Built-in animation style.
  final ChatContextMenuAnimationStyle animationStyle;

  /// 正向弹出动画时长；为 `null` 时使用 [animationStyle] 默认时长。
  ///
  /// Forward animation duration; uses [animationStyle] default when `null`.
  final Duration? duration;

  /// 反向关闭动画时长；为 `null` 时回退到正向动画时长。
  ///
  /// Reverse animation duration; falls back to the resolved forward duration when `null`.
  final Duration? reverseDuration;

  /// 自定义 6 参过渡动画构建器；非空时优先于 [animationStyle]。
  ///
  /// Custom 6-argument transition builder; takes precedence over [animationStyle] when non-null.
  final ChatContextMenuTransitionBuilder? transitionsBuilder;

  /// 解析最终生效的正向动画时长。
  ///
  /// Resolves the effective forward transition duration.
  ///
  /// **返回值 / Returns:**
  /// - 生效的正向时长 / The effective forward [Duration].
  Duration get resolvedDuration => animationStyle.resolveDuration(duration);

  /// 解析最终生效的反向关闭动画时长。
  ///
  /// Resolves the effective reverse transition duration.
  ///
  /// **返回值 / Returns:**
  /// - 生效的反向时长 / The effective reverse [Duration].
  Duration get resolvedReverseDuration => reverseDuration ?? resolvedDuration;

  /// 是否应启用内置 Cupertino 操作菜单回弹动画。
  ///
  /// Whether the built-in Cupertino sheet transition should be applied.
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
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuAnimationConfig] 实例 / A new [ChatContextMenuAnimationConfig] instance.
  ChatContextMenuAnimationConfig copyWith({
    ChatContextMenuAnimationStyle? animationStyle,
    Duration? duration,
    Duration? reverseDuration,
    ChatContextMenuTransitionBuilder? transitionsBuilder,
  }) {
    return ChatContextMenuAnimationConfig(
      animationStyle: animationStyle ?? this.animationStyle,
      duration: duration ?? this.duration,
      reverseDuration: reverseDuration ?? this.reverseDuration,
      transitionsBuilder: transitionsBuilder ?? this.transitionsBuilder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuAnimationConfig &&
        other.animationStyle == animationStyle &&
        other.duration == duration &&
        other.reverseDuration == reverseDuration &&
        other.transitionsBuilder == transitionsBuilder;
  }

  @override
  int get hashCode => Object.hash(animationStyle, duration, reverseDuration, transitionsBuilder);
}
