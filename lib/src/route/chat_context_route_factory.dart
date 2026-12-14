import 'package:chat_context_menu/src/layout/anchor_viewport_clipper.dart';
import 'package:chat_context_menu/src/models/anchor_clip_result.dart';
import 'package:chat_context_menu/src/route/chat_context_route.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/widgets/chat_context_menu.dart';
import 'package:flutter/widgets.dart';

/// 上下文菜单路由工厂：负责计算锚点视口裁剪结果、坐标换算、主题捕获与 [ChatContextRoute] 组装。
///
/// Factory that computes clipped anchor bounds, overlay-space pointer coordinates, theme capture, and [ChatContextRoute] construction.
class ChatContextRouteFactory {
  /// 私有构造函数，防止实例化 / Private constructor to prevent instantiation.
  const ChatContextRouteFactory._();

  /// 根据当前上下文、锚点渲染盒与组件配置构建模态菜单路由。
  ///
  /// Builds a [ChatContextRoute] for [widget] from [context], [renderBox], and [navigator].
  ///
  /// **参数 / Parameters:**
  /// - [context]: 触发菜单的构建上下文 / Build context of the anchor widget.
  /// - [renderBox]: 锚点渲染盒 / Anchor [RenderBox] with valid size.
  /// - [navigator]: 目标导航器状态 / Target [NavigatorState] that will push the route.
  /// - [widget]: 宿主 [ChatContextMenu] 配置 / Host [ChatContextMenu] configuration.
  /// - [pointerGlobalPosition]: 可选全局按压坐标 / Optional global pointer position.
  /// - [onDismiss]: 关闭菜单回调 / Callback invoked to dismiss the menu.
  ///
  /// **返回值 / Returns:**
  /// - 构建完成的 [ChatContextRoute] 实例 / The constructed [ChatContextRoute].
  static ChatContextRoute<Object?> createRoute({
    required BuildContext context,
    required RenderBox renderBox,
    required NavigatorState navigator,
    required ChatContextMenu widget,
    required Offset? pointerGlobalPosition,
    required VoidCallback onDismiss,
  }) {
    final RenderObject? overlayRenderObject = navigator.overlay?.context.findRenderObject();
    final RenderBox? overlayBox = overlayRenderObject is RenderBox ? overlayRenderObject : null;
    final AnchorClipResult anchorClipResult = AnchorViewportClipper.clipAnchor(
      context: context,
      anchorRect: renderBox.localToGlobal(Offset.zero, ancestor: overlayBox) & renderBox.size,
      anchorRenderBox: renderBox,
      overlayBox: overlayBox,
    );

    final Offset? pointerInOverlay = pointerGlobalPosition == null
        ? null
        : (overlayBox?.globalToLocal(pointerGlobalPosition) ?? pointerGlobalPosition);
    final Rect? pointerRect = pointerInOverlay != null
        ? Rect.fromCenter(center: pointerInOverlay, width: 1, height: 1)
        : null;

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final CapturedThemes capturedThemes = InheritedTheme.capture(
      from: context,
      to: navigator.overlay?.context ?? navigator.context,
    );
    final Widget? customContent = widget.menuBuilder == null
        ? null
        : Builder(
            builder: (BuildContext menuContext) => widget.menuBuilder!(menuContext, onDismiss),
          );

    return ChatContextRoute<Object?>(
      widgetRect: anchorClipResult.visibleRect,
      anchorClipResult: anchorClipResult,
      themeData: theme,
      capturedThemes: capturedThemes,
      actions: widget.actions,
      reactions: widget.reactions,
      panelLayout: widget.panelLayout,
      gridCrossAxisCount: widget.gridCrossAxisCount,
      submenuMode: widget.submenuMode,
      onMoreReactionsTap: widget.onMoreReactionsTap,
      customContent: customContent,
      previewBuilder: widget.previewBuilder,
      onDismiss: onDismiss,
      style: widget.style,
      barrierStyle: widget.barrierStyle,
      animationConfig: widget.animationConfig,
      resolvedBackgroundColor: widget.style.backgroundColor ?? theme.surfaceColor,
      resolvedBorderRadius: widget.style.borderRadius ?? theme.borderRadius,
      resolvedShadows: widget.style.shadows ?? theme.shadows,
      resolvedBarrierColor: widget.barrierStyle.barrierColor ?? theme.barrierColor,
      pointerRect: pointerRect,
      requestFocus: widget.triggerConfig.requestFocus,
    );
  }
}
