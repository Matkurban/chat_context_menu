import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_panel.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_reaction_bar.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/widgets.dart';

/// 将独立悬浮的 Emoji 快速回应栏与带箭头外壳的菜单主体分离组合呈现的复合菜单容器组件（iOS/Telegram 双层悬浮风格）。
///
/// Composite menu sheet rendering a standalone floating quick emoji reaction pill bar alongside an arrowed [ChatContextMenuShell] wrapping only the menu body (iOS/Telegram split floating layout).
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
  /// - [reactionBarSpacing]: 回应栏与菜单主体外壳之间的垂直间距；为 `null` 时使用主题 `reactionBarSpacing` / Vertical gap between the reaction bar and the menu body shell; falls back to theme `reactionBarSpacing` when null.
  /// - [style]: 可选的菜单外壳样式配置；传入时自动用 [ChatContextMenuShell] 仅包裹菜单主体 / Optional shell style configuration; when provided, wraps only the menu body in [ChatContextMenuShell].
  /// - [resolvedBackgroundColor]: 解析后的表面背景色 / Resolved surface background color.
  /// - [resolvedBorderRadius]: 解析后的菜单主体圆角 / Resolved border radius for the menu body shell.
  /// - [resolvedShadows]: 解析后的阴影列表 / Resolved elevation shadows.
  /// - [arrowOffset]: 传给菜单主体外壳的角标中心偏移量 / Arrow center offset passed to [ChatContextMenuShell].
  /// - [verticalArrowDirection]: 纵向布局时的角标方向 / Vertical arrow direction.
  /// - [horizontalArrowDirection]: 横向布局时的角标方向 / Horizontal arrow direction.
  const ChatContextMenuCompositeSheet({
    super.key,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount = 4,
    this.onMoreReactionsTap,
    this.customContent,
    this.onDismiss,
    this.reactionBarSpacing,
    this.style,
    this.resolvedBackgroundColor,
    this.resolvedBorderRadius,
    this.resolvedShadows,
    this.arrowOffset,
    this.verticalArrowDirection,
    this.horizontalArrowDirection,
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

  /// 回应栏与菜单主体之间的可选垂直间距（为空时继承主题配置）。
  ///
  /// Optional vertical spacing between the reaction bar and the menu body shell (defaults to theme).
  final double? reactionBarSpacing;

  /// 可选菜单外壳样式配置；提供时由本组件内部仅用 [ChatContextMenuShell] 包裹菜单主体。
  ///
  /// Optional menu shell style; when non-null, wraps only the menu body in [ChatContextMenuShell].
  final ChatContextMenuStyle? style;

  /// 解析后的表面背景色。
  ///
  /// Resolved surface background color.
  final Color? resolvedBackgroundColor;

  /// 解析后的菜单主体圆角。
  ///
  /// Resolved corner radius for the menu body shell.
  final BorderRadius? resolvedBorderRadius;

  /// 解析后的投影列表。
  ///
  /// Resolved shadow list.
  final List<BoxShadow>? resolvedShadows;

  /// 菜单主体外壳的角标偏移量。
  ///
  /// Arrow center offset for the menu body shell.
  final double? arrowOffset;

  /// 纵向角标方向。
  ///
  /// Vertical arrow direction.
  final ArrowVerticalDirection? verticalArrowDirection;

  /// 横向角标方向。
  ///
  /// Horizontal arrow direction.
  final ArrowHorizontalDirection? horizontalArrowDirection;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final bool hasReactions = reactions != null && reactions!.isNotEmpty;
    final Widget? rawBody =
        customContent ??
        ((actions != null && actions!.isNotEmpty)
            ? ChatContextMenuPanel(
                actions: actions!,
                layout: panelLayout,
                gridCrossAxisCount: gridCrossAxisCount,
                onDismiss: onDismiss,
              )
            : null);

    final ChatContextMenuStyle? shellStyle = style;
    final Widget? body = rawBody == null
        ? null
        : (shellStyle == null
              ? rawBody
              : ChatContextMenuShell(
                  backgroundColor: resolvedBackgroundColor ?? theme.surfaceColor,
                  borderRadius:
                      resolvedBorderRadius ?? shellStyle.borderRadius ?? theme.borderRadius,
                  border: shellStyle.border,
                  padding: shellStyle.padding,
                  shadows: resolvedShadows ?? theme.shadows,
                  backdropBlurSigma: shellStyle.backdropBlurSigma,
                  arrowOffset: arrowOffset,
                  verticalArrowDirection: verticalArrowDirection,
                  horizontalArrowDirection: horizontalArrowDirection,
                  arrowHeight: shellStyle.arrowHeight,
                  arrowWidth: shellStyle.arrowWidth,
                  constraints: shellStyle.menuConstraints,
                  child: rawBody,
                ));

    final Widget content;
    if (!hasReactions) {
      content = body ?? const SizedBox.shrink();
    } else {
      final Widget reactionBar = ChatContextMenuReactionBar(
        reactions: reactions!,
        onMoreTap: onMoreReactionsTap,
        onDismiss: onDismiss,
        backgroundColor: resolvedBackgroundColor,
        shadows: resolvedShadows,
        border: shellStyle?.border,
        backdropBlurSigma: shellStyle?.backdropBlurSigma ?? 0.0,
      );

      if (body == null) {
        content = reactionBar;
      } else {
        final double effectiveGap = reactionBarSpacing ?? theme.reactionBarSpacing;
        final bool reactionOnBottom =
            verticalArrowDirection == ArrowVerticalDirection.up || horizontalArrowDirection != null;
        content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: reactionOnBottom
              ? <Widget>[body, SizedBox(height: effectiveGap), reactionBar]
              : <Widget>[reactionBar, SizedBox(height: effectiveGap), body],
        );
      }
    }

    return DefaultTextStyle.merge(style: theme.resolvedDefaultTextStyle, child: content);
  }
}
