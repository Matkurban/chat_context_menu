import 'package:chat_context_menu/src/enums/chat_context_menu_child_hit_behavior.dart';
import 'package:chat_context_menu/src/gesture/menu_trigger_listener.dart';
import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:chat_context_menu/src/selectable/selection_highlight_painter.dart';
import 'package:chat_context_menu/src/selectable/widgets/selectable_active_shortcuts_scope.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// 可选择文本的纯渲染视图组件：闲置态仅渲染 `RichText` 与轻量按压监听，激活态按需挂载选区高亮、手柄锚点与快捷键作用域。
///
/// Pure rendering widget for `ChatSelectableText`: renders only `RichText` and pointer trigger while idle, and mounts highlight painting, handle anchor, and shortcuts scope only when active.
class SelectableRichTextContent extends StatelessWidget {
  /// 创建可选择文本渲染视图。
  ///
  /// Creates a [SelectableRichTextContent].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [effectiveSpan]: 已合并默认样式的有效 [InlineSpan] / Resolved [InlineSpan] merged with [DefaultTextStyle].
  /// - [plainText]: 用于无障碍标签与空文本检测的纯文本 / Plain text for semantics and empty-text sizing.
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 文本排版方向 / Resolved text direction.
  /// - [maxLines]: 可选最大行数 / Optional maximum line count.
  /// - [overflow]: 文本溢出策略 / Text overflow behavior.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度基准 / Text width basis.
  /// - [textHeightBehavior]: 可选行高行为 / Optional text height behavior.
  /// - [strutStyle]: 可选支柱样式 / Optional strut style.
  /// - [locale]: 可选区域设置 / Optional locale.
  /// - [softWrap]: 是否自动换行 / Whether text soft-wraps.
  /// - [isActive]: 当前是否处于选区激活态 / Whether selection mode is active.
  /// - [engine]: 文本排版引擎 / Text layout engine.
  /// - [selection]: 当前选区范围 / Current text selection.
  /// - [selectionColor]: 可选自定义选区高亮色 / Optional custom selection highlight color.
  /// - [layerLink]: 激活态手柄跟随锚点 / Active [LayerLink] for selection handles.
  /// - [enableKeyboardShortcuts]: 是否启用桌面快捷键 / Whether desktop shortcuts are enabled.
  /// - [focusNode]: 激活态焦点节点 / Active [FocusNode] for keyboard shortcuts.
  /// - [onTriggerPointerDown]: 底层按压事件回调 / Raw pointer-down callback.
  /// - [onCopy]: 复制快捷键回调 / Copy shortcut callback.
  /// - [onSelectAll]: 全选快捷键回调 / Select-all shortcut callback.
  /// - [onDismiss]: 关闭快捷键回调 / Dismiss shortcut callback.
  const SelectableRichTextContent({
    super.key,
    required this.effectiveSpan,
    required this.plainText,
    required this.textAlign,
    required this.textDirection,
    required this.maxLines,
    required this.overflow,
    required this.textScaler,
    required this.textWidthBasis,
    required this.textHeightBehavior,
    required this.strutStyle,
    required this.locale,
    required this.softWrap,
    required this.isActive,
    required this.engine,
    required this.selection,
    required this.selectionColor,
    required this.layerLink,
    required this.enableKeyboardShortcuts,
    required this.focusNode,
    required this.onTriggerPointerDown,
    required this.onCopy,
    required this.onSelectAll,
    required this.onDismiss,
  });

  /// 合并默认文本样式生成有效 [InlineSpan]。
  ///
  /// Merges [DefaultTextStyle] from [context] into the effective [InlineSpan].
  ///
  /// **参数 / Parameters:**
  /// - [context]: 构建上下文 / Build context used to resolve [DefaultTextStyle].
  /// - [data]: 可选纯文本内容 / Optional plain text string.
  /// - [textSpan]: 可选富文本节点树 / Optional rich [InlineSpan] tree.
  /// - [style]: 可选基础文本样式 / Optional base [TextStyle].
  ///
  /// **返回值 / Returns:**
  /// - 合并默认样式后的 [InlineSpan] / Resolved [InlineSpan].
  static InlineSpan resolveEffectiveSpan(
    BuildContext context, {
    required String? data,
    required InlineSpan? textSpan,
    required TextStyle? style,
  }) {
    final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    TextStyle effectiveStyle = style ?? defaultTextStyle.style;
    if (style == null || style.inherit) {
      effectiveStyle = defaultTextStyle.style.merge(effectiveStyle);
    }
    if (textSpan != null) {
      return TextSpan(style: effectiveStyle, children: <InlineSpan>[textSpan]);
    }
    return TextSpan(text: data ?? '', style: effectiveStyle);
  }

  /// 合并默认样式后的富文本树 / Resolved [InlineSpan].
  final InlineSpan effectiveSpan;

  /// 纯文本内容 / Plain text for semantics and empty sizing.
  final String plainText;

  /// 文本对齐方式 / Text alignment.
  final TextAlign textAlign;

  /// 文本方向 / Resolved text direction.
  final TextDirection textDirection;

  /// 最大行数 / Optional maximum line count.
  final int? maxLines;

  /// 溢出处理方式 / Text overflow behavior.
  final TextOverflow overflow;

  /// 文本缩放器 / Text scaler.
  final TextScaler textScaler;

  /// 文本宽度基准 / Text width basis.
  final TextWidthBasis textWidthBasis;

  /// 行高行为 / Optional text height behavior.
  final TextHeightBehavior? textHeightBehavior;

  /// 支柱样式 / Optional strut style.
  final StrutStyle? strutStyle;

  /// 区域设置 / Optional locale.
  final Locale? locale;

  /// 是否自动换行 / Whether text soft-wraps.
  final bool softWrap;

  /// 是否处于激活态 / Whether selection mode is active.
  final bool isActive;

  /// 排版引擎 / Text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 当前选区 / Current selection range.
  final TextSelection selection;

  /// 可选自定义高亮色 / Optional custom selection color.
  final Color? selectionColor;

  /// 激活态 [LayerLink] / Active [LayerLink] for handles.
  final LayerLink? layerLink;

  /// 是否启用快捷键 / Whether keyboard shortcuts are enabled.
  final bool enableKeyboardShortcuts;

  /// 激活态焦点节点 / Active [FocusNode] for keyboard shortcuts.
  final FocusNode? focusNode;

  /// 底层按压回调 / Pointer-down callback.
  final ValueChanged<PointerDownEvent> onTriggerPointerDown;

  /// 复制回调 / Copy shortcut callback.
  final VoidCallback onCopy;

  /// 全选回调 / Select-all shortcut callback.
  final VoidCallback onSelectAll;

  /// 关闭回调 / Dismiss shortcut callback.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final Widget rawRichText = RichText(
      text: effectiveSpan,
      textAlign: textAlign,
      textDirection: textDirection,
      maxLines: maxLines,
      overflow: overflow,
      textScaler: textScaler,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      strutStyle: strutStyle,
      locale: locale,
      softWrap: softWrap,
    );
    final Widget richText = plainText.isEmpty
        ? ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1, minHeight: 1),
            child: rawRichText,
          )
        : rawRichText;

    if (!isActive || layerLink == null) {
      return Semantics(
        label: plainText,
        selected: false,
        child: MenuTriggerListener(
          childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
          behavior: HitTestBehavior.opaque,
          onTriggerPointerDown: onTriggerPointerDown,
          child: MouseRegion(cursor: SystemMouseCursors.text, child: richText),
        ),
      );
    }

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final Color effectiveSelectionColor = selectionColor ?? theme.selectionColor;

    final Widget activeBody = LayoutBuilder(
      builder: (BuildContext layoutContext, BoxConstraints constraints) {
        engine.ensureLayout(constraints.maxWidth);
        return CompositedTransformTarget(
          link: layerLink!,
          child: MouseRegion(
            cursor: SystemMouseCursors.text,
            child: CustomPaint(
              foregroundPainter: !selection.isCollapsed
                  ? SelectionHighlightPainter(
                      engine: engine,
                      selection: selection,
                      selectionColor: effectiveSelectionColor,
                    )
                  : null,
              child: richText,
            ),
          ),
        );
      },
    );

    final Widget shortcutWrapped = enableKeyboardShortcuts && focusNode != null
        ? SelectableActiveShortcutsScope(
            focusNode: focusNode!,
            onCopy: onCopy,
            onSelectAll: onSelectAll,
            onDismiss: onDismiss,
            child: activeBody,
          )
        : activeBody;

    return Semantics(
      label: plainText,
      selected: true,
      child: MenuTriggerListener(
        childHitBehavior: ChatContextMenuChildHitBehavior.childFirst,
        behavior: HitTestBehavior.opaque,
        onTriggerPointerDown: onTriggerPointerDown,
        child: shortcutWrapped,
      ),
    );
  }
}
