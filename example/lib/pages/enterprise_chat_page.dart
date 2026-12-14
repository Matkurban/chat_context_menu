import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:example/widgets/demo_mode_toolbar.dart';
import 'package:material_ui/material_ui.dart';

/// 企业级万级消息聊天列表演示页：展示 1,000 条消息仅共享 1 个 `ChatContextMenuGroupController`、零冲突包裹 `IconButton` 与内嵌语音按钮、Emoji 回应栏、宫格/列表/二级子菜单、毛玻璃与锚点镂空缩放。
///
/// Enterprise chat list demo showcasing 1,000 messages sharing a single `ChatContextMenuGroupController`, zero-conflict wrapping of `IconButton` and nested voice buttons, emoji reactions, grid/list/submenu panels, frosted glass, and anchor cutout scaling.
class EnterpriseChatPage extends StatefulWidget {
  /// 创建一个企业级聊天列表演示页。
  ///
  /// Creates an [EnterpriseChatPage].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [themeIcon]: 主题切换按钮图标 / Icon representing the current theme mode.
  /// - [onToggleTheme]: 切换主题回调 / Callback to cycle theme modes.
  const EnterpriseChatPage({
    super.key,
    required this.themeIcon,
    required this.onToggleTheme,
  });

  /// 主题切换图标。
  ///
  /// Theme toggle icon.
  final IconData themeIcon;

  /// 切换亮暗主题回调。
  ///
  /// Callback to toggle theme mode.
  final VoidCallback onToggleTheme;

  @override
  State<EnterpriseChatPage> createState() => _EnterpriseChatPageState();
}

/// [EnterpriseChatPage] 的状态管理类。
///
/// State class for [EnterpriseChatPage].
class _EnterpriseChatPageState extends State<EnterpriseChatPage> {
  /// 全列表共享的页面级单实例菜单组控制器。
  ///
  /// Page-level single-instance group controller shared across all 1,000 list items.
  final ChatContextMenuGroupController _groupController =
      ChatContextMenuGroupController();

  /// 每条消息已选中的 Emoji 回应集合。
  ///
  /// Active reaction emojis keyed by message index.
  final Map<int, Set<String>> _messageReactions = <int, Set<String>>{
    0: <String>{'👍', '🔥'},
    2: <String>{'❤️'},
  };

  /// 当前菜单面板排布模式（宫格或列表）。
  ///
  /// Currently selected menu panel layout mode.
  ChatContextMenuPanelLayout _panelLayout = ChatContextMenuPanelLayout.grid;

  /// 当前二级子菜单呈现模式（自适应、独立级联或内嵌下钻）。
  ///
  /// Currently selected submenu presentation mode.
  ChatContextMenuSubmenuMode _submenuMode = ChatContextMenuSubmenuMode.adaptive;

  /// 是否启用毛玻璃半透明背景。
  ///
  /// Whether frosted-glass backdrop blur is enabled.
  bool _enableFrostedGlass = true;

  /// 是否启用锚点镂空遮罩。
  ///
  /// Whether anchor cutout barrier masking is enabled.
  bool _enableHoleBarrier = true;

  /// 顶部状态栏提示文案。
  ///
  /// Status banner text describing the latest interaction.
  String _statusText =
      'Long-press or right-click any bubble; tap inner voice button freely.';

  @override
  void dispose() {
    _groupController.dispose();
    super.dispose();
  }

  /// 切换指定消息上的表情回应状态。
  ///
  /// Toggles [emoji] reaction on message [index].
  ///
  /// **参数 / Parameters:**
  /// - [index]: 消息索引 / Message index.
  /// - [emoji]: 表情符号 / Emoji string.
  void _toggleReaction(int index, String emoji) {
    setState(() {
      final Set<String> set = _messageReactions.putIfAbsent(
        index,
        () => <String>{},
      );
      if (!set.add(emoji)) {
        set.remove(emoji);
      }
      _statusText = 'Toggled $emoji on msg_$index';
    });
  }

  /// 更新顶部状态提示文案。
  ///
  /// Updates the status banner with [message].
  ///
  /// **参数 / Parameters:**
  /// - [message]: 新的状态提示文本 / New status text.
  void _setStatus(String message) {
    setState(() => _statusText = message);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color? frostedSurface = _enableFrostedGlass
        ? (isDark ? const Color(0xCC24262B) : const Color(0xDDFDFDFE))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enterprise Chat (1,000 Items)'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.themeIcon),
          ),
          // Zero-intrusion tap-triggered button wrapping an IconButton with its own onPressed.
          ChatContextMenu(
            triggerConfig: const ChatContextMenuTriggerConfig.tap(),
            panelLayout: ChatContextMenuPanelLayout.verticalList,
            style: const ChatContextMenuStyle(topPadding: 0),
            actions: <ChatContextMenuAction>[
              ChatContextMenuAction(
                label: 'Open msg_0 remotely',
                icon: Icons.open_in_new,
                onPressed: () {
                  final bool opened = _groupController.showMenu('msg_0');
                  _setStatus(
                    opened
                        ? 'Opened msg_0 via GroupController'
                        : 'msg_0 is offscreen',
                  );
                },
              ),
              ChatContextMenuAction(
                label: 'Mounted tags count',
                icon: Icons.memory,
                onPressed: () {
                  _setStatus(
                    'GroupController mountedTagCount = ${_groupController.mountedTagCount} / 1000',
                  );
                },
              ),
              ChatContextMenuAction(
                label: 'Clear all reactions',
                icon: Icons.cleaning_services_outlined,
                isDestructive: true,
                onPressed: () {
                  setState(() {
                    _messageReactions.clear();
                    _statusText = 'Cleared all message reactions';
                  });
                },
              ),
            ],
            child: IconButton(
              tooltip: 'More options',
              onPressed: () {
                _setStatus(
                  'BUG: child IconButton onPressed should NOT fire when menuFirst tap wins!',
                );
              },
              icon: const Icon(Icons.more_vert),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          DemoModeToolbar(
            children: <Widget>[
              ChoiceChip(
                label: const Text('Grid'),
                selected: _panelLayout == ChatContextMenuPanelLayout.grid,
                onSelected: (_) => setState(
                  () => _panelLayout = ChatContextMenuPanelLayout.grid,
                ),
              ),
              ChoiceChip(
                label: const Text('List + Submenu'),
                selected:
                    _panelLayout == ChatContextMenuPanelLayout.verticalList,
                onSelected: (_) => setState(
                  () => _panelLayout = ChatContextMenuPanelLayout.verticalList,
                ),
              ),
              ChoiceChip(
                label: const Text('Adaptive'),
                selected: _submenuMode == ChatContextMenuSubmenuMode.adaptive,
                onSelected: (_) => setState(
                  () => _submenuMode = ChatContextMenuSubmenuMode.adaptive,
                ),
              ),
              ChoiceChip(
                label: const Text('Cascading'),
                selected: _submenuMode == ChatContextMenuSubmenuMode.cascading,
                onSelected: (_) => setState(
                  () => _submenuMode = ChatContextMenuSubmenuMode.cascading,
                ),
              ),
              ChoiceChip(
                label: const Text('Inline'),
                selected: _submenuMode == ChatContextMenuSubmenuMode.inline,
                onSelected: (_) => setState(
                  () => _submenuMode = ChatContextMenuSubmenuMode.inline,
                ),
              ),
              FilterChip(
                label: const Text('Frosted'),
                selected: _enableFrostedGlass,
                onSelected: (bool v) => setState(() => _enableFrostedGlass = v),
              ),
              FilterChip(
                label: const Text('Hole Cutout'),
                selected: _enableHoleBarrier,
                onSelected: (bool v) => setState(() => _enableHoleBarrier = v),
              ),
              FilledButton.tonalIcon(
                onPressed: () {
                  final bool opened = _groupController.showMenu('msg_1');
                  _setStatus(
                    opened
                        ? 'Opened msg_1 remotely via tag'
                        : 'Scroll to msg_1 first',
                  );
                },
                icon: const Icon(Icons.bolt, size: 16),
                label: const Text('Open msg_1'),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            color: colors.secondaryContainer.withValues(alpha: 0.45),
            child: Text(
              _statusText,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: 1000,
              itemBuilder: (BuildContext context, int index) {
                final bool isMe = index.isOdd;
                final Set<String> activeReactions =
                    _messageReactions[index] ?? const <String>{};
                const BorderRadius bubbleRadius = BorderRadius.all(
                  Radius.circular(14),
                );
                final Color bubbleColor = isMe
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest;
                final String sender = isMe ? 'You' : 'Alice';
                final String timestamp =
                    '10:${(index % 60).toString().padLeft(2, '0')}';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: 4,
                              left: 4,
                              right: 4,
                            ),
                            child: Text(
                              '$sender · $timestamp',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ),
                          ChatContextMenu(
                            tag: 'msg_$index',
                            groupController: _groupController,
                            panelLayout: _panelLayout,
                            submenuMode: _submenuMode,
                            style: ChatContextMenuStyle(
                              backgroundColor: frostedSurface,
                              backdropBlurSigma: _enableFrostedGlass
                                  ? 16.0
                                  : 0.0,
                            ),
                            barrierStyle: ChatContextMenuBarrierStyle(
                              barrierColor: _enableHoleBarrier
                                  ? const Color(0x52000000)
                                  : const Color(0x00000000),
                              barrierBlurSigma:
                                  _enableHoleBarrier && _enableFrostedGlass
                                  ? 3.0
                                  : 0.0,
                              excludeAnchorFromBarrier: _enableHoleBarrier,
                              barrierAnchorBorderRadius: bubbleRadius,
                              activeAnchorScale: 1.0,
                            ),
                            animationConfig:
                                const ChatContextMenuAnimationConfig(
                                  animationStyle: ChatContextMenuAnimationStyle
                                      .cupertinoSheet,
                                ),
                            reactions: <ChatContextMenuReaction>[
                              for (final String emoji in const <String>[
                                '👍',
                                '❤️',
                                '😂',
                                '🔥',
                                '🎉',
                              ])
                                ChatContextMenuReaction(
                                  id: emoji,
                                  emoji: emoji,
                                  isSelected: activeReactions.contains(emoji),
                                  onTap: () => _toggleReaction(index, emoji),
                                ),
                            ],
                            onMoreReactionsTap: () => _setStatus(
                              'Open full emoji picker for msg_$index',
                            ),
                            actions: <ChatContextMenuAction>[
                              ChatContextMenuAction(
                                label: 'Reply',
                                icon: Icons.reply,
                                shortcutLabel: '⌘R',
                                onPressed: () =>
                                    _setStatus('Reply to msg_$index'),
                              ),
                              ChatContextMenuAction(
                                label: 'Copy',
                                icon: Icons.copy_outlined,
                                shortcutLabel: '⌘C',
                                onPressed: () =>
                                    _setStatus('Copied msg_$index'),
                              ),
                              ChatContextMenuAction(
                                label: 'Forward',
                                icon: Icons.shortcut,
                                subActions: <ChatContextMenuAction>[
                                  ChatContextMenuAction(
                                    label: 'Engineering Team',
                                    icon: Icons.groups_outlined,
                                    subActions: <ChatContextMenuAction>[
                                      ChatContextMenuAction(
                                        label: 'Frontend Guild',
                                        icon: Icons.web_outlined,
                                        onPressed: () => _setStatus(
                                          'Forwarded msg_$index to Frontend Guild',
                                        ),
                                      ),
                                      ChatContextMenuAction(
                                        label: 'Core Infra',
                                        icon: Icons.dns_outlined,
                                        onPressed: () => _setStatus(
                                          'Forwarded msg_$index to Core Infra',
                                        ),
                                      ),
                                    ],
                                  ),
                                  ChatContextMenuAction(
                                    label: 'Saved Messages',
                                    icon: Icons.bookmark_outline,
                                    onPressed: () =>
                                        _setStatus('Saved msg_$index'),
                                  ),
                                ],
                              ),
                              ChatContextMenuAction(
                                label: 'Pin',
                                icon: Icons.push_pin_outlined,
                                badge: index == 0 ? 'NEW' : null,
                                onPressed: () =>
                                    _setStatus('Pinned msg_$index'),
                              ),
                              ChatContextMenuAction(
                                label: 'Delete',
                                icon: Icons.delete_outline,
                                isDestructive: true,
                                onPressed: () =>
                                    _setStatus('Deleted msg_$index'),
                              ),
                            ],
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: bubbleColor,
                                borderRadius: bubbleRadius,
                                border: Border.all(
                                  color: colors.outlineVariant.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: _VoiceAndTextBubbleContent(
                                  index: index,
                                  onPlayVoice: () => _setStatus(
                                    'Playing voice note in msg_$index',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (activeReactions.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 4,
                                children: <Widget>[
                                  for (final String emoji in activeReactions)
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.surfaceContainerHigh,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(12),
                                        ),
                                        border: Border.all(
                                          color: colors.outlineVariant
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        child: Text(
                                          emoji,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 单页内复用的聊天气泡内部图文+语音播放按钮内容组件。
///
/// Single-page reusable bubble content combining text with an interactive nested voice play button.
class _VoiceAndTextBubbleContent extends StatelessWidget {
  /// 创建气泡内部内容组件。
  ///
  /// Creates a [_VoiceAndTextBubbleContent].
  ///
  /// **参数 / Parameters:**
  /// - [index]: 消息索引 / Message index.
  /// - [onPlayVoice]: 点击内嵌语音按钮的回调 / Callback invoked when tapping the nested voice play button.
  const _VoiceAndTextBubbleContent({
    required this.index,
    required this.onPlayVoice,
  });

  /// 消息序号。
  ///
  /// Message index.
  final int index;

  /// 语音播放按钮点击回调。
  ///
  /// Callback for the nested voice button.
  final VoidCallback onPlayVoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'Message #$index — Zero idle memory allocations in a 1,000-item chat list.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (index % 3 == 0) ...<Widget>[
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: onPlayVoice,
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('0:12 Voice'),
          ),
        ],
      ],
    );
  }
}
