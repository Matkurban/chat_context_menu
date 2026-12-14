import 'package:flutter/widgets.dart';

/// Emoji 快速回应栏中的单个表情回应数据模型。
///
/// Immutable data model representing a single emoji reaction item in the quick reaction bar.
class ChatContextMenuReaction {
  /// 创建一个快速回应项。
  ///
  /// Creates a quick reaction item.
  ///
  /// **参数 / Parameters:**
  /// - [id]: 回应项唯一标识 / Unique identifier of the reaction.
  /// - [emoji]: 显示的 Emoji 字符（如 `👍`、`❤️`） / Emoji string displayed in the bar.
  /// - [customWidget]: 可选的自定义表情/贴纸组件（优先于 [emoji]） / Optional custom widget rendered instead of [emoji].
  /// - [isSelected]: 当前用户是否已选该回应，默认 `false` / Whether the current user has selected this reaction, defaults to `false`.
  /// - [semanticLabel]: 可选的无障碍语义描述，为空时回退至 [emoji] / Optional accessibility label; falls back to [emoji].
  /// - [onTap]: 点击该回应时触发的回调 / Callback invoked when this reaction is tapped.
  const ChatContextMenuReaction({
    required this.id,
    required this.emoji,
    this.customWidget,
    this.isSelected = false,
    this.semanticLabel,
    this.onTap,
  });

  /// 回应项唯一标识。
  ///
  /// Unique identifier of this reaction.
  final String id;

  /// 回应展示的 Emoji 字符串。
  ///
  /// Emoji text rendered for this reaction.
  final String emoji;

  /// 可选的自定义表情组件（设置时覆盖 [emoji] 文本）。
  ///
  /// Optional custom widget rendered in place of [emoji].
  final Widget? customWidget;

  /// 是否处于已选高亮状态。
  ///
  /// Whether this reaction is currently selected and highlighted.
  final bool isSelected;

  /// 可选的无障碍语义标签。
  ///
  /// Optional semantic label for screen readers.
  final String? semanticLabel;

  /// 点击回应项时触发的回调。
  ///
  /// Callback invoked when the reaction item is tapped.
  final VoidCallback? onTap;

  /// 复制并覆盖部分字段生成新的回应项实例。
  ///
  /// Returns a copy of this reaction with selected fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [id]: 新的唯一标识 / New identifier.
  /// - [emoji]: 新的 Emoji 文本 / New emoji text.
  /// - [customWidget]: 新的自定义组件 / New custom widget.
  /// - [isSelected]: 新的选中状态 / New selected state.
  /// - [semanticLabel]: 新的无障碍标签 / New semantic label.
  /// - [onTap]: 新的点击回调 / New tap callback.
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuReaction] 实例 / A new [ChatContextMenuReaction] instance.
  ChatContextMenuReaction copyWith({
    String? id,
    String? emoji,
    Widget? customWidget,
    bool? isSelected,
    String? semanticLabel,
    VoidCallback? onTap,
  }) {
    return ChatContextMenuReaction(
      id: id ?? this.id,
      emoji: emoji ?? this.emoji,
      customWidget: customWidget ?? this.customWidget,
      isSelected: isSelected ?? this.isSelected,
      semanticLabel: semanticLabel ?? this.semanticLabel,
      onTap: onTap ?? this.onTap,
    );
  }
}
