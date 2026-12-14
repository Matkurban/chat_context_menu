import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// Emoji 快速回应栏中的单个表情胶囊项组件，内置悬停高亮、按压弹性缩放与已选态指示。
///
/// Individual emoji reaction pill item with hover highlight, press scale feedback, and selected state styling.
class ChatContextMenuReactionItem extends StatefulWidget {
  /// 创建一个快速回应项组件。
  ///
  /// Creates a [ChatContextMenuReactionItem].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [reaction]: 回应项数据模型 / Reaction data model.
  /// - [onSelected]: 点击该回应项后执行的外部回调（如自动关闭菜单） / Optional callback invoked after tapping the reaction (e.g. dismissing the menu).
  const ChatContextMenuReactionItem({super.key, required this.reaction, this.onSelected});

  /// 回应项数据模型。
  ///
  /// Reaction item data model.
  final ChatContextMenuReaction reaction;

  /// 点击回应项后的外部回调。
  ///
  /// Optional post-tap callback (such as auto-dismissing the menu).
  final VoidCallback? onSelected;

  @override
  State<ChatContextMenuReactionItem> createState() => _ChatContextMenuReactionItemState();
}

/// [ChatContextMenuReactionItem] 的交互状态实现，维护悬停与按压弹性缩放反馈。
///
/// State for [ChatContextMenuReactionItem], managing hover and press scale feedback.
class _ChatContextMenuReactionItemState extends State<ChatContextMenuReactionItem> {
  /// 鼠标指针是否正悬停在当前表情胶囊上。
  ///
  /// Whether a pointer is currently hovering over this reaction pill.
  bool _hovered = false;

  /// 当前表情胶囊是否正处于按压状态。
  ///
  /// Whether this reaction pill is currently pressed down.
  bool _pressed = false;

  /// 处理表情点击：先执行外部回应回调，再触发可选的菜单关闭回调。
  ///
  /// Handles tapping the reaction by invoking its callback and then the optional dismiss callback.
  void _handleTap() {
    widget.reaction.onTap?.call();
    widget.onSelected?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final Color backgroundColor = widget.reaction.isSelected
        ? theme.selectedReactionBackgroundColor
        : _pressed
        ? theme.pressedColor
        : _hovered
        ? theme.hoverColor
        : const Color(0x00000000);

    final double scale = _pressed
        ? 0.86
        : _hovered
        ? 1.14
        : 1.0;

    return Semantics(
      button: true,
      selected: widget.reaction.isSelected,
      label: widget.reaction.semanticLabel ?? widget.reaction.emoji,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _handleTap,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutBack,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.all(Radius.circular(18)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                child:
                    widget.reaction.customWidget ??
                    Text(
                      widget.reaction.emoji,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        decoration: TextDecoration.none,
                      ),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
