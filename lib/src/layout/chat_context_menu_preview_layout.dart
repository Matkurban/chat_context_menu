import 'dart:math';

import 'package:chat_context_menu/src/theme/chat_context_menu_shell_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu_sheet_transition.dart';
import 'package:flutter/widgets.dart';

/// 超长锚点在视口无外部空间时的限高可滚动预览卡片与无箭头菜单组合布局组件。
///
/// Layout presenting a height-capped scrollable preview card above a clean arrowless menu sheet
/// whenever an oversized anchor lacks external viewport space.
class ChatContextMenuPreviewLayout extends StatelessWidget {
  /// 创建一个超长预览与菜单组合布局。
  ///
  /// Creates a [ChatContextMenuPreviewLayout].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [widgetRect]: 锚点在目标 Overlay 坐标系中的可见矩形（用于判断左右对齐倾向） / Visible anchor rectangle used to align left or right.
  /// - [previewBuilder]: 限高可滚动预览卡片内容构建器 / Builder creating the content inside the scrollable preview card.
  /// - [menuBuilder]: 构建无箭头菜单主体的回调（传入形变对齐基准） / Builder creating the arrowless menu sheet given the resolved alignment.
  /// - [horizontalMargin]: 左右边缘最小留白 / Minimum horizontal viewport margin.
  /// - [topPadding]: 顶部安全区外额外保留间距 / Extra top viewport clearance.
  /// - [layoutConstraints]: 可选可用布局区域约束 / Optional available layout area constraints.
  /// - [previewBorderRadius]: 可选预览卡片裁剪圆角；为空时继承主题 `shellTheme.previewBorderRadius` / Optional preview clip radius; inherits `shellTheme.previewBorderRadius` when null.
  /// - [animation]: 可选驱动过渡动画 / Optional route animation.
  /// - [applyCupertinoSheetTransition]: 是否包裹 [ChatContextMenuSheetTransition] / Whether to apply [ChatContextMenuSheetTransition].
  const ChatContextMenuPreviewLayout({
    super.key,
    required this.widgetRect,
    required this.previewBuilder,
    required this.menuBuilder,
    required this.horizontalMargin,
    required this.topPadding,
    this.layoutConstraints,
    this.previewBorderRadius,
    this.animation,
    this.applyCupertinoSheetTransition = false,
  });

  /// 锚点可见矩形（Overlay 坐标系） / Visible anchor rectangle in overlay coordinates.
  final Rect widgetRect;

  /// 限高可滚动预览卡片内容构建器 / Builder for the scrollable preview card content.
  final ContextMenuPreviewBuilder previewBuilder;

  /// 无箭头菜单主体构建器 / Builder for the arrowless menu body.
  final Widget Function(BuildContext context, Alignment sizeAlignment) menuBuilder;

  /// 左右最小视口留白 / Minimum horizontal viewport margin.
  final double horizontalMargin;

  /// 顶部额外保留高度 / Extra top viewport clearance.
  final double topPadding;

  /// 可选布局区域约束 / Optional layout area constraints.
  final BoxConstraints? layoutConstraints;

  /// 可选预览卡片裁剪圆角 / Optional preview clip border radius.
  final BorderRadius? previewBorderRadius;

  /// 可选驱动过渡动画 / Optional route animation.
  final Animation<double>? animation;

  /// 是否应用 Cupertino 弹性菜单过渡 / Whether to apply [ChatContextMenuSheetTransition].
  final bool applyCupertinoSheetTransition;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuShellThemeData shellTheme = ChatContextMenuTheme.resolve(context)
        .shellTheme;
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final EdgeInsets mediaPadding = media?.padding ?? EdgeInsets.zero;
    final double viewInsetsBottom = media?.viewInsets.bottom ?? 0.0;

    return LayoutBuilder(
      builder: (BuildContext layoutContext, BoxConstraints constraints) {
        final Size overlaySize = constraints.biggest.isFinite
            ? constraints.biggest
            : (media?.size ?? Size.zero);
        if (overlaySize.isEmpty) return const SizedBox.shrink();

        final double topLimit = mediaPadding.top + topPadding;
        final double screenBottomLimit =
            overlaySize.height - (mediaPadding.bottom + viewInsetsBottom);
        final double constrainedHeight =
            (layoutConstraints != null && layoutConstraints!.maxHeight.isFinite)
            ? layoutConstraints!.maxHeight
            : max(0.0, screenBottomLimit - topLimit);
        final double bottomLimit = topLimit + constrainedHeight;
        final double availableHeight = max(0.0, bottomLimit - topLimit);
        final double bottomMargin = max(0.0, overlaySize.height - bottomLimit);
        final double maxContentWidth = max(0.0, overlaySize.width - horizontalMargin * 2);

        final bool alignEnd = widgetRect.center.dx > overlaySize.width / 2;
        final Alignment sizeAlignment = alignEnd ? Alignment.topRight : Alignment.topLeft;
        final double gap = shellTheme.previewMenuGap;
        final double fraction = shellTheme.previewMaxHeightFraction.clamp(0.15, 0.75);
        final double previewMaxHeight = max(
          0.0,
          min(availableHeight * fraction, availableHeight - gap),
        );
        final BorderRadius resolvedRadius = previewBorderRadius ?? shellTheme.previewBorderRadius;

        final Widget previewCard = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth, maxHeight: previewMaxHeight),
            child: ClipRRect(
              borderRadius: resolvedRadius,
              child: SingleChildScrollView(child: previewBuilder(layoutContext)),
            ),
          ),
        );

        final Widget column = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth, maxHeight: availableHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: <Widget>[
              previewCard,
              SizedBox(height: gap),
              Flexible(child: menuBuilder(layoutContext, sizeAlignment)),
            ],
          ),
        );

        final Animation<double>? activeAnimation = animation;
        final Widget animatedColumn = (applyCupertinoSheetTransition && activeAnimation != null)
            ? ChatContextMenuSheetTransition(
                animation: activeAnimation,
                alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
                child: column,
              )
            : column;

        return Padding(
          padding: EdgeInsets.fromLTRB(horizontalMargin, topLimit, horizontalMargin, bottomMargin),
          child: Align(
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: animatedColumn,
          ),
        );
      },
    );
  }
}
