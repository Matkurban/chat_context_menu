import 'package:chat_context_menu/src/enums/arrow_horizontal_direction.dart';
import 'package:chat_context_menu/src/enums/arrow_vertical_direction.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_panel_layout.dart';
import 'package:chat_context_menu/src/enums/chat_context_menu_submenu_mode.dart';
import 'package:chat_context_menu/src/models/cascading_submenu_shell_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_reaction.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_style.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_panel.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_reaction_bar.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_shell.dart';
import 'package:flutter/widgets.dart';

/// 将独立悬浮的 Emoji 快速回应栏与带箭头外壳的菜单主体分离组合呈现的复合菜单容器组件（iOS/Telegram 双层悬浮风格）。
///
/// Composite menu sheet rendering a standalone floating quick emoji reaction pill bar alongside
/// an arrowed [ChatContextMenuShell] wrapping only the menu body.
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
  /// - [gridCrossAxisCount]: 可选宫格布局每行列数；为空时继承 `panelTheme.gridCrossAxisCount` / Optional grid columns; inherits `panelTheme` when null.
  /// - [submenuMode]: 可选二级子菜单呈现模式；为空时继承 `panelTheme.submenuMode` / Optional submenu presentation mode; inherits `panelTheme` when null.
  /// - [onMoreReactionsTap]: 可选的回应栏 `+` 更多回调 / Optional `+` callback on the reaction bar.
  /// - [customContent]: 可选的自定义菜单内容组件（存在时替代预设操作面板） / Optional custom content widget displayed instead of the default panel.
  /// - [onDismiss]: 关闭菜单回调 / Callback invoked to dismiss the menu.
  /// - [reactionBarSpacing]: 回应栏与菜单主体外壳之间的垂直间距；为 `null` 时使用主题 `reactionBarSpacing` / Vertical gap between reaction bar and menu shell.
  /// - [style]: 可选的菜单外壳样式配置；传入时自动用 [ChatContextMenuShell] 仅包裹菜单主体 / Optional shell style configuration.
  /// - [resolvedBackgroundColor]: 解析后的表面背景色 / Resolved surface background color.
  /// - [resolvedBorderRadius]: 解析后的菜单主体圆角 / Resolved border radius for the menu body shell.
  /// - [resolvedShadows]: 解析后的阴影列表 / Resolved elevation shadows.
  /// - [arrowOffset]: 传给菜单主体外壳的角标中心偏移量 / Arrow center offset passed to [ChatContextMenuShell].
  /// - [verticalArrowDirection]: 纵向布局时的角标方向 / Vertical arrow direction.
  /// - [horizontalArrowDirection]: 横向布局时的角标方向 / Horizontal arrow direction.
  /// - [arrowFromEnd]: 是否以末边（右/底）为 [arrowOffset] 测量基准 / Whether [arrowOffset] is measured from the trailing edge.
  /// - [panelSizeAlignment]: 面板形变与切换栈的锚点对齐基准 / Anchor alignment for panel size morphing and switcher stacking.
  /// - [submenuTransitionBuilder]: 可选二级子菜单切换过渡构建器 / Optional custom submenu transition builder.
  /// - [enableBackdropBlur]: 是否启用毛玻璃模糊（离屏首帧测量时传 `false`） / Whether backdrop blur is active (`false` on offscreen measurement frames).
  /// - [backdropKey]: 外部提供的稳定 [BackdropKey]，用于 [BackdropGroup] 合并外壳与回应栏背景采样 / Externally owned stable [BackdropKey] for [BackdropGroup].
  /// - [parentAnimation]: 可选父级菜单进退场动画，透传给 [ChatContextMenuPanel] 以联动级联子面板退场 / Optional parent menu animation forwarded to [ChatContextMenuPanel].
  /// - [parentReverseDuration]: 可选父级菜单退场总时长，透传给 [ChatContextMenuPanel] 以钳制级联子面板退场时长 / Optional parent menu reverse duration forwarded to [ChatContextMenuPanel].
  const ChatContextMenuCompositeSheet({
    super.key,
    this.actions,
    this.reactions,
    this.panelLayout = ChatContextMenuPanelLayout.grid,
    this.gridCrossAxisCount,
    this.submenuMode,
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
    this.arrowFromEnd = false,
    this.panelSizeAlignment = Alignment.topLeft,
    this.submenuTransitionBuilder,
    this.enableBackdropBlur = true,
    this.backdropKey,
    this.parentAnimation,
    this.parentReverseDuration,
  });

  /// 结构化操作项列表 / Structured action items.
  final List<ChatContextMenuAction>? actions;

  /// Emoji 快速回应项列表 / Quick reaction items.
  final List<ChatContextMenuReaction>? reactions;

  /// 预设操作面板布局样式 / Built-in action panel layout style.
  final ChatContextMenuPanelLayout panelLayout;

  /// 可选宫格每行列数 / Optional number of grid columns per row.
  final int? gridCrossAxisCount;

  /// 可选二级子菜单呈现模式 / Optional submenu presentation mode.
  final ChatContextMenuSubmenuMode? submenuMode;

  /// 回应栏 `+` 更多按钮回调 / Optional callback for the `+` button on the reaction bar.
  final VoidCallback? onMoreReactionsTap;

  /// 自定义菜单内容组件 / Custom menu content widget.
  final Widget? customContent;

  /// 关闭菜单回调 / Dismiss callback.
  final VoidCallback? onDismiss;

  /// 回应栏与菜单主体之间的可选垂直间距 / Optional vertical spacing between the reaction bar and menu shell.
  final double? reactionBarSpacing;

  /// 可选菜单外壳样式配置 / Optional menu shell style.
  final ChatContextMenuStyle? style;

  /// 解析后的表面背景色 / Resolved surface background color.
  final Color? resolvedBackgroundColor;

  /// 解析后的菜单主体圆角 / Resolved corner radius for the menu body shell.
  final BorderRadius? resolvedBorderRadius;

  /// 解析后的投影列表 / Resolved shadow list.
  final List<BoxShadow>? resolvedShadows;

  /// 菜单主体外壳的角标偏移量 / Arrow center offset for the menu body shell.
  final double? arrowOffset;

  /// 纵向角标方向 / Vertical arrow direction.
  final ArrowVerticalDirection? verticalArrowDirection;

  /// 横向角标方向 / Horizontal arrow direction.
  final ArrowHorizontalDirection? horizontalArrowDirection;

  /// 是否以末边（右/底）为角标偏移测量基准 / Whether [arrowOffset] is measured from the trailing edge.
  final bool arrowFromEnd;

  /// 面板形变与切换栈的锚点对齐基准 / Anchor alignment passed to [ChatContextMenuPanel].
  final Alignment panelSizeAlignment;

  /// 可选二级子菜单切换过渡构建器 / Optional custom transition builder for submenu navigation.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 是否启用毛玻璃背景模糊（离屏首帧测量时为 `false`） / Whether backdrop blur is active (`false` while measuring offscreen).
  final bool enableBackdropBlur;

  /// 外部提供的稳定共享背景采样键 / Externally owned stable [BackdropKey] for [BackdropGroup].
  final BackdropKey? backdropKey;

  /// 可选父级菜单进退场动画 / Optional parent menu transition animation.
  final Animation<double>? parentAnimation;

  /// 可选父级菜单退场总时长 / Optional parent menu reverse duration.
  final Duration? parentReverseDuration;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuStyle? shellStyle = style;
    final bool hasReactions = reactions != null && reactions!.isNotEmpty;
    final Color effectiveBg = resolvedBackgroundColor ?? theme.surfaceColor;
    final BorderRadius effectiveRadius =
        resolvedBorderRadius ?? shellStyle?.borderRadius ?? theme.borderRadius;
    final List<BoxShadow> effectiveShadows = resolvedShadows ?? theme.shadows;
    final double effectiveBlurSigma = enableBackdropBlur
        ? (shellStyle?.backdropBlurSigma ?? theme.shellTheme.backdropBlurSigma)
        : 0.0;
    final double? passedBlurSigma = enableBackdropBlur ? shellStyle?.backdropBlurSigma : 0.0;

    final CascadingSubmenuShellStyle submenuShellStyle = CascadingSubmenuShellStyle(
      backgroundColor: effectiveBg,
      borderRadius: effectiveRadius,
      border: shellStyle?.border,
      padding: shellStyle?.padding,
      shadows: effectiveShadows,
      backdropBlurSigma: shellStyle?.backdropBlurSigma,
      horizontalMargin: shellStyle?.horizontalMargin,
      topPadding: shellStyle?.topPadding,
    );

    final Widget? rawBody =
        customContent ??
        ((actions != null && actions!.isNotEmpty)
            ? ChatContextMenuPanel(
                actions: actions!,
                layout: panelLayout,
                gridCrossAxisCount: gridCrossAxisCount,
                submenuMode: submenuMode,
                submenuShellStyle: submenuShellStyle,
                sizeAlignment: panelSizeAlignment,
                submenuTransitionBuilder: submenuTransitionBuilder,
                parentAnimation: parentAnimation,
                parentReverseDuration: parentReverseDuration,
                onDismiss: onDismiss,
              )
            : null);

    final Widget? body = rawBody == null
        ? null
        : (shellStyle == null
              ? rawBody
              : ChatContextMenuShell(
                  backgroundColor: effectiveBg,
                  borderRadius: effectiveRadius,
                  border: shellStyle.border,
                  padding: shellStyle.padding,
                  shadows: effectiveShadows,
                  backdropBlurSigma: passedBlurSigma,
                  arrowOffset: arrowOffset,
                  verticalArrowDirection: verticalArrowDirection,
                  horizontalArrowDirection: horizontalArrowDirection,
                  arrowHeight: shellStyle.arrowHeight,
                  arrowWidth: shellStyle.arrowWidth,
                  arrowFromEnd: arrowFromEnd,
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
        backdropBlurSigma: passedBlurSigma,
      );

      if (body == null) {
        content = reactionBar;
      } else {
        final double effectiveGap = reactionBarSpacing ?? theme.reactionBarSpacing;
        final bool reactionOnBottom =
            verticalArrowDirection == ArrowVerticalDirection.up || horizontalArrowDirection != null;
        content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: panelSizeAlignment.x > 0
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: reactionOnBottom
              ? <Widget>[body, SizedBox(height: effectiveGap), reactionBar]
              : <Widget>[reactionBar, SizedBox(height: effectiveGap), body],
        );
      }
    }

    final bool useBackdropGroup =
        enableBackdropBlur &&
        hasReactions &&
        body != null &&
        effectiveBlurSigma > 0 &&
        backdropKey != null;
    final Widget groupedContent = useBackdropGroup
        ? BackdropGroup(backdropKey: backdropKey, child: content)
        : content;

    return DefaultTextStyle.merge(style: theme.resolvedDefaultTextStyle, child: groupedContent);
  }
}
