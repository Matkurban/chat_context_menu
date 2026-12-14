import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_panel.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_reaction_bar.dart';
import 'package:flutter/widgets.dart';

/// 将 Emoji 快速回应栏与预设操作面板或自定义菜单内容组合呈现的复合菜单容器组件。
///
/// Composite menu sheet combining an optional quick emoji reaction bar with either the built-in action panel or custom menu content.
class ChatContextMenuCompositeSheet extends StatelessWidget {
  /// 创建一个复合菜单内容组件。
  ///
  /// Creates a [ChatContextMenuCompositeSheet].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [actions]: 可选的结构化操作项列表 / Optional structured action items.
  /// - [reactions]: 可选的 Emoji 快速回应项列表 / Optional quick reaction items.
  /// - [panelLayout]: 预设操作面板排版样式 / Built-in action panel layout style.
  /// - [gridCrossAxisCount]: 宫格布局每行列数 / Number of columns in grid layout.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 更多回调 / Optional `+` callback on the reaction bar.
  /// - [customContent]: 可选的自定义菜单内容组件（存在时替代预设操作面板） / Optional custom content widget displayed instead of the default panel.
  /// - [onDismiss]: 关闭菜单回调 / Callback invoked to dismiss the menu.
  /// - [reactionBarSpacing]: 回应栏与下方菜单面板之间的垂直间距，默认 `8.0` / Vertical gap between the reaction bar and action panel, defaults to `8.0`.
  const ChatContextMenuCompositeSheet({
    super.key,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount = 4,
    this.onMoreReactionsTap,
    this.customContent,
    this.onDismiss,
    this.reactionBarSpacing = 8.0,
  });

  /// 结构化操作项列表。
  ///
  /// Structured action items.
  final List<ChatContextMenuAction>? actions;

  /// Emoji 快速回应项列表。
  ///
  /// Quick reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板布局样式。
  ///
  /// Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 宫格每行列数。
  ///
  /// Number of grid columns per row.
  final int gridCrossAxisCount;

  /// 回应栏 `+` 更多按钮回调。
  ///
  /// Optional callback for the `+` button on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 自定义菜单内容组件。
  ///
  /// Custom menu content widget.
  final Widget? customContent;

  /// 关闭菜单回调。
  ///
  /// Dismiss callback.
  final VoidCallback? onDismiss;

  /// 回应栏与菜单主体之间的间距。
  ///
  /// Vertical spacing between the reaction bar and menu body.
  final double reactionBarSpacing;

  @override
  Widget build(BuildContext context) {
    final bool hasReactions = reactions != null && reactions!.isNotEmpty;
    final Widget? body =
        customContent ??
        ((actions != null && actions!.isNotEmpty)
            ? ChatContextMenuPanel(
                actions: actions!,
                layout: panelLayout,
                gridCrossAxisCount: gridCrossAxisCount,
                onDismiss: onDismiss,
              )
            : null);

    if (!hasReactions) {
      return body ?? const SizedBox.shrink();
    }

    if (body == null) {
      return ChatContextMenuReactionBar(
        reactions: reactions!,
        onMoreTap: onMoreReactionsTap,
        onDismiss: onDismiss,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ChatContextMenuReactionBar(
          reactions: reactions!,
          onMoreTap: onMoreReactionsTap,
          onDismiss: onDismiss,
        ),
        SizedBox(height: reactionBarSpacing),
        body,
      ],
    );
  }
}
