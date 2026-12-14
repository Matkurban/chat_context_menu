import 'dart:ui' as ui;

import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_reaction_item.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

/// 横向可滚动的 Emoji 快速回应胶囊栏组件，支持已选高亮、毛玻璃模糊与可选 `+` 更多按钮。
///
/// Horizontally scrollable quick emoji reaction pill bar with selected state styling, optional frosted-glass blur, and an optional `+` overflow button.
class ChatContextMenuReactionBar extends StatelessWidget {
  /// 创建一个 Emoji 快速回应栏组件。
  ///
  /// Creates a [ChatContextMenuReactionBar].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [reactions]: 要展示的回应项列表 / List of reactions to display.
  /// - [onMoreTap]: 可选的 `+` 更多表情按钮点击回调 / Optional callback for the trailing `+` more-reactions button.
  /// - [onDismiss]: 点击回应项后用于自动关闭菜单的回调 / Optional callback to dismiss the menu after selecting a reaction.
  /// - [backgroundColor]: 可选背景色，为空时使用主题表面色 / Optional background color; inherits theme surface color when null.
  /// - [shadows]: 可选投影列表，为空时使用主题投影 / Optional shadow list; inherits theme shadows when null.
  /// - [border]: 可选描边样式 / Optional outline border side.
  /// - [backdropBlurSigma]: 可选毛玻璃高斯模糊半径（`> 0` 时启用 `BackdropFilter`） / Optional frosted-glass blur sigma (`> 0` enables `BackdropFilter`).
  const ChatContextMenuReactionBar({
    super.key,
    required this.reactions,
    this.onMoreTap,
    this.onDismiss,
    this.backgroundColor,
    this.shadows,
    this.border,
    this.backdropBlurSigma = 0.0,
  });

  /// 回应项列表。
  ///
  /// List of reaction items.
  final List<ChatContextMenuReaction> reactions;

  /// 可选的 `+` 更多按钮点击回调。
  ///
  /// Optional callback when the `+` more button is tapped.
  final VoidCallback? onMoreTap;

  /// 点击回应后的关闭菜单回调。
  ///
  /// Optional menu dismiss callback.
  final VoidCallback? onDismiss;

  /// 可选自定义背景色。
  ///
  /// Optional custom surface color.
  final Color? backgroundColor;

  /// 可选自定义投影列表。
  ///
  /// Optional custom shadows.
  final List<BoxShadow>? shadows;

  /// 可选边框样式。
  ///
  /// Optional border side.
  final BorderSide? border;

  /// 毛玻璃模糊半径（`> 0` 时启用 `BackdropFilter`）。
  ///
  /// Frosted-glass blur sigma (`> 0` enables `BackdropFilter`).
  final double backdropBlurSigma;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final BorderSide resolvedSide =
        border ?? BorderSide(color: theme.borderColor, width: theme.borderWidth);
    final Color resolvedColor = backgroundColor ?? theme.surfaceColor;
    final List<BoxShadow> resolvedShadows = shadows ?? theme.shadows;
    final BorderRadius pillRadius = theme.reactionBarBorderRadius;

    final Widget pillContent = DefaultTextStyle.merge(
      style: theme.resolvedDefaultTextStyle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final ChatContextMenuReaction reaction in reactions)
                ChatContextMenuReactionItem(reaction: reaction, onSelected: onDismiss),
              if (onMoreTap != null)
                Semantics(
                  button: true,
                  label: 'More reactions',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        onMoreTap?.call();
                        onDismiss?.call();
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: theme.hoverColor, shape: BoxShape.circle),
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: Center(
                            child: Icon(
                              CupertinoIcons.add,
                              size: theme.moreReactionIconSize,
                              color: theme.iconColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (backdropBlurSigma <= 0) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: resolvedColor,
          borderRadius: pillRadius,
          border: Border.fromBorderSide(resolvedSide),
          boxShadow: resolvedShadows,
        ),
        child: pillContent,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: pillRadius, boxShadow: resolvedShadows),
      child: ClipRRect(
        borderRadius: pillRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: backdropBlurSigma, sigmaY: backdropBlurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: resolvedColor,
              borderRadius: pillRadius,
              border: Border.fromBorderSide(resolvedSide),
            ),
            child: pillContent,
          ),
        ),
      ),
    );
  }
}
