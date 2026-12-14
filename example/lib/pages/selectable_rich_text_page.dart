import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:example/widgets/chat_message_bubble.dart';
import 'package:example/widgets/demo_mode_toolbar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 可选择纯文本与富文本演示页：展示 `ChatSelectableText`、`ChatSelectableText.rich`（`@提及`、可点击超链接）、手柄实时放大镜、桌面鼠标拖选与快捷键。
///
/// Selectable plain and rich text demo showcasing `ChatSelectableText`, `ChatSelectableText.rich` (`@mention`, clickable links), live handle magnifier, desktop mouse selection, and keyboard shortcuts.
class SelectableRichTextPage extends StatefulWidget {
  /// 创建一个可选择富文本演示页。
  ///
  /// Creates a [SelectableRichTextPage].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [themeIcon]: 主题切换按钮图标 / Theme mode icon.
  /// - [onToggleTheme]: 切换主题回调 / Callback to toggle theme mode.
  const SelectableRichTextPage({super.key, required this.themeIcon, required this.onToggleTheme});

  /// 主题切换图标。
  ///
  /// Theme toggle icon.
  final IconData themeIcon;

  /// 切换亮暗主题回调。
  ///
  /// Callback to toggle theme mode.
  final VoidCallback onToggleTheme;

  @override
  State<SelectableRichTextPage> createState() => _SelectableRichTextPageState();
}

/// [SelectableRichTextPage] 的状态管理类。
///
/// State class for [SelectableRichTextPage].
class _SelectableRichTextPageState extends State<SelectableRichTextPage> {
  /// 富文本内嵌超链接的点击手势识别器。
  ///
  /// Tap gesture recognizer for the inline rich-text hyperlink.
  final TapGestureRecognizer _linkRecognizer = TapGestureRecognizer();

  /// 富文本示例气泡的程序化选区控制器。
  ///
  /// Programmatic selection controller for the rich-text bubble.
  final ChatSelectableTextController _richController = ChatSelectableTextController();

  /// 超长可选择文本气泡的程序化选区控制器。
  ///
  /// Programmatic selection controller for the oversized selectable text bubble.
  final ChatSelectableTextController _oversizedController = ChatSelectableTextController();

  /// 是否启用手柄拖拽实时放大镜。
  ///
  /// Whether the live handle drag magnifier is enabled.
  bool _enableMagnifier = true;

  /// 激活选区时是否默认全选。
  ///
  /// Whether activating selection selects all text by default.
  bool _selectAllOnActivate = true;

  /// 顶部状态栏展示的选区或交互预览文案。
  ///
  /// Status banner preview showing the active selection or interaction.
  String _selectedPreview =
      'Long-press, double-click, triple-click, right-click, or drag to select.';

  @override
  void initState() {
    super.initState();
    _linkRecognizer.onTap = () {
      setState(() => _selectedPreview = 'Tapped inline link: https://flutter.dev');
    };
  }

  @override
  void dispose() {
    _linkRecognizer.dispose();
    _richController.dispose();
    _oversizedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextStyle? bodyStyle = Theme.of(context).textTheme.bodyMedium;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Selectable Rich Text'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.themeIcon),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          DemoModeToolbar(
            children: <Widget>[
              FilterChip(
                label: const Text('Magnifier'),
                selected: _enableMagnifier,
                onSelected: (bool value) => setState(() => _enableMagnifier = value),
              ),
              FilterChip(
                label: const Text('Select All On Activate'),
                selected: _selectAllOnActivate,
                onSelected: (bool value) => setState(() => _selectAllOnActivate = value),
              ),
              FilledButton.tonal(
                onPressed: () => _richController.selectAll(),
                child: const Text('Select Rich Bubble'),
              ),
              FilledButton.tonal(
                onPressed: () => _oversizedController.selectAll(),
                child: const Text('Select Long Bubble'),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: colors.secondaryContainer.withValues(alpha: 0.45),
            child: Text(
              _selectedPreview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: ChatMessageBubble(
                      sender: 'Design Bot',
                      timestamp: '11:20',
                      isMe: false,
                      child: ChatSelectableText.rich(
                        TextSpan(
                          style: bodyStyle,
                          children: <InlineSpan>[
                            TextSpan(
                              text: '@Alice ',
                              style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600),
                            ),
                            const TextSpan(
                              text: 'Check the v5.0.0 release notes with Emoji 😀🚀🎉 and tap the live link ',
                            ),
                            TextSpan(
                              text: 'https://flutter.dev',
                              recognizer: _linkRecognizer,
                              style: TextStyle(
                                color: colors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(
                              text: ' — single tap opens the link, while long-press, double-click, or mouse drag activates selection.',
                            ),
                          ],
                        ),
                        controller: _richController,
                        selectionStyle: ChatSelectableSelectionStyle(
                          selectAllOnActivate: _selectAllOnActivate,
                          enableMagnifier: _enableMagnifier,
                        ),
                        reactions: <ChatContextMenuReaction>[
                          for (final String emoji in const <String>['👍', '❤️', '🔥'])
                            ChatContextMenuReaction(
                              id: emoji,
                              emoji: emoji,
                              onTap: () => setState(() => _selectedPreview = 'Reacted with $emoji'),
                            ),
                        ],
                        actionsBuilder:
                            (
                              BuildContext ctx,
                              String selectedText,
                              VoidCallback hideMenu,
                              VoidCallback selectAll,
                            ) {
                              return <ChatContextMenuAction>[
                                ChatContextMenuAction(
                                  label: 'Copy',
                                  icon: Icons.copy,
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: selectedText));
                                    setState(() => _selectedPreview = 'Copied: "$selectedText"');
                                  },
                                ),
                                ChatContextMenuAction(
                                  label: 'Select All',
                                  icon: Icons.select_all,
                                  autoDismiss: false,
                                  onPressed: selectAll,
                                ),
                                ChatContextMenuAction(
                                  label: 'Quote',
                                  icon: Icons.format_quote,
                                  onPressed: () {
                                    setState(() => _selectedPreview = 'Quoted: "$selectedText"');
                                  },
                                ),
                              ];
                            },
                        onSelectionChanged: (String text) {
                          setState(() => _selectedPreview = 'Selected (${text.length}): $text');
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: ChatMessageBubble(
                      sender: 'You',
                      timestamp: '11:22',
                      isMe: true,
                      child: ChatSelectableText(
                        'Multi-paragraph plain selectable message.\n'
                        'Triple-click any line to select the full paragraph, or drag selection handles near viewport edges to trigger smooth auto-scrolling.\n'
                        'Cmd/Ctrl+C copies, Cmd/Ctrl+A selects all, and Escape dismisses.',
                        style: bodyStyle,
                        selectionStyle: ChatSelectableSelectionStyle(
                          selectAllOnActivate: _selectAllOnActivate,
                          enableMagnifier: _enableMagnifier,
                        ),
                        onSelectionChanged: (String text) {
                          setState(() => _selectedPreview = 'Selected (${text.length}): $text');
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: ChatMessageBubble(
                      sender: 'Architecture Bot',
                      timestamp: '11:25',
                      isMe: false,
                      child: ChatSelectableText(
                        _oversizedSelectableDocument,
                        controller: _oversizedController,
                        style: bodyStyle,
                        selectionStyle: ChatSelectableSelectionStyle(
                          selectAllOnActivate: _selectAllOnActivate,
                          enableMagnifier: _enableMagnifier,
                        ),
                        onSelectionChanged: (String text) {
                          setState(
                            () => _selectedPreview = 'Selected oversized (${text.length}): $text',
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 160),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 超过 1,000px 高度的多段落可选择长文样例，用于验证滚动视口裁剪、安全重定位与滚出自动隐藏。
///
/// Oversized (>1,000px) multi-paragraph selectable text sample for verifying viewport clipping, safe repositioning, and offscreen auto-hide.
const String _oversizedSelectableDocument =
    'Oversized Selectable Specification (>1,000px)\n\n'
    'Paragraph 1 — When a selectable chat message exceeds the scroll viewport height, selecting all text previously pushed the floating context menu offscreen above or below the viewport.\n\n'
    'Paragraph 2 — With viewport intersection clipping, the selection bounding box is intersected against the ancestor RenderAbstractViewport rect before computing menu placement.\n\n'
    'Paragraph 3 — If the visible selection band spans the entire viewport, the menu switches to an arrowless overlay mode safely clamped inside the visible safe area.\n\n'
    'Paragraph 4 — Scrolling the ListView while the selection remains active continuously updates the floating menu coordinates without leaking negative Y offsets.\n\n'
    'Paragraph 5 — If the initial pointer activation coordinate scrolls outside the current visible band, the stale pointer Y coordinate is discarded so the menu stays anchored cleanly.\n\n'
    'Paragraph 6 — Once you scroll completely past the end of this long message, the visible selection intersection becomes empty and the floating menu hides automatically.\n\n'
    'Paragraph 7 — Scrolling back into view or tapping Select Long Bubble restores the floating menu cleanly with zero layout overflow.\n\n'
    'Paragraph 8 — Desktop mouse drag selection, double-click word selection, triple-click paragraph selection, and Shift+Click range extension all remain active inside oversized blocks.\n\n'
    'Paragraph 9 — Keyboard shortcuts Cmd/Ctrl+C, Cmd/Ctrl+A, and Escape continue to work seamlessly across macOS, Windows, Linux, and Web.\n\n'
    'Paragraph 10 — Mobile touch drag handles stay synced with the live magnifier and auto-scroll smoothly when dragged toward the top or bottom viewport edge.\n\n'
    'Paragraph 11 — Cascading submenus attached to selectable text also inherit the synchronized deepest-first reverse exit choreography on dismiss.\n\n'
    'Paragraph 12 — End of oversized selectable document sample. Keep scrolling past this paragraph to observe offscreen auto-hide behavior.';
