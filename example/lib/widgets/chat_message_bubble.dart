import 'package:material_ui/material_ui.dart';

/// 跨多个演示页面复用的聊天气泡卡片组件。
///
/// Reusable chat message bubble widget shared across multiple example pages.
class ChatMessageBubble extends StatelessWidget {
  /// 创建一个聊天气泡组件。
  ///
  /// Creates a [ChatMessageBubble].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [sender]: 发送者昵称 / Sender display name.
  /// - [timestamp]: 发送时间标签 / Timestamp label.
  /// - [isMe]: 是否为本人发送的消息 / Whether this message was sent by the current user.
  /// - [child]: 气泡内部正文内容组件 / Inner content widget inside the bubble.
  /// - [borderRadius]: 气泡圆角，默认 `BorderRadius.all(Radius.circular(14))` / Bubble corner radius.
  /// - [reactions]: 可选的已添加表情计数展示 / Optional reaction pills shown below the bubble.
  const ChatMessageBubble({
    super.key,
    required this.sender,
    required this.timestamp,
    required this.isMe,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.reactions = const <String>[],
  });

  /// 发送者名称。
  ///
  /// Sender name.
  final String sender;

  /// 消息时间戳文案。
  ///
  /// Message timestamp text.
  final String timestamp;

  /// 是否为当前用户发送。
  ///
  /// Whether this message belongs to the current user.
  final bool isMe;

  /// 气泡内部正文组件。
  ///
  /// Inner bubble content widget.
  final Widget child;

  /// 气泡圆角半径。
  ///
  /// Bubble corner radius.
  final BorderRadius borderRadius;

  /// 已选中的表情列表。
  ///
  /// Selected reaction emojis rendered beneath the bubble.
  final List<String> reactions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color bubbleColor = isMe
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: isMe
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
          child: Text(
            '$sender · $timestamp',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: borderRadius,
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: child,
          ),
        ),
        if (reactions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 4,
              children: <Widget>[
                for (final String emoji in reactions)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
