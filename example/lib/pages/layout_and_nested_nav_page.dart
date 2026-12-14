import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:example/widgets/demo_mode_toolbar.dart';
import 'package:material_ui/material_ui.dart';

/// 定位模式、双向轴向、动画风格与多栏嵌套 `Navigator` 坐标换算综合演示页。
///
/// Comprehensive demo page for `outside` vs `pointer` positioning, vertical vs horizontal axes, `scaleFade` vs `cupertinoSheet` animations, and multi-pane nested `Navigator` coordinate conversion.
class LayoutAndNestedNavPage extends StatefulWidget {
  /// 创建一个布局与嵌套导航演示页。
  ///
  /// Creates a [LayoutAndNestedNavPage].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [themeIcon]: 主题切换按钮图标 / Theme mode icon.
  /// - [onToggleTheme]: 切换主题回调 / Callback to toggle theme mode.
  const LayoutAndNestedNavPage({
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
  State<LayoutAndNestedNavPage> createState() => _LayoutAndNestedNavPageState();
}

/// [LayoutAndNestedNavPage] 的状态管理类。
///
/// State class for [LayoutAndNestedNavPage].
class _LayoutAndNestedNavPageState extends State<LayoutAndNestedNavPage> {
  /// 当前选择的菜单排布轴向。
  ///
  /// Currently selected menu placement axis.
  Axis _axis = Axis.vertical;

  /// 当前选择的菜单定位模式。
  ///
  /// Currently selected menu positioning mode.
  ChatContextMenuPositionMode _positionMode =
      ChatContextMenuPositionMode.outside;

  /// 当前选择的菜单过渡动画风格。
  ///
  /// Currently selected menu transition animation style.
  ChatContextMenuAnimationStyle _animationStyle =
      ChatContextMenuAnimationStyle.cupertinoSheet;

  /// 是否将菜单路由推入根 `Navigator`。
  ///
  /// Whether menu routes are pushed onto the root `Navigator`.
  bool _useRootNavigator = true;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Layout, Animation & Nested Nav'),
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
              ChoiceChip(
                label: const Text('Vertical'),
                selected: _axis == Axis.vertical,
                onSelected: (_) => setState(() => _axis = Axis.vertical),
              ),
              ChoiceChip(
                label: const Text('Horizontal'),
                selected: _axis == Axis.horizontal,
                onSelected: (_) => setState(() => _axis = Axis.horizontal),
              ),
              ChoiceChip(
                label: const Text('Outside'),
                selected: _positionMode == ChatContextMenuPositionMode.outside,
                onSelected: (_) => setState(
                  () => _positionMode = ChatContextMenuPositionMode.outside,
                ),
              ),
              ChoiceChip(
                label: const Text('Pointer'),
                selected: _positionMode == ChatContextMenuPositionMode.pointer,
                onSelected: (_) => setState(
                  () => _positionMode = ChatContextMenuPositionMode.pointer,
                ),
              ),
              ChoiceChip(
                label: const Text('CupertinoSheet'),
                selected:
                    _animationStyle ==
                    ChatContextMenuAnimationStyle.cupertinoSheet,
                onSelected: (_) => setState(
                  () => _animationStyle =
                      ChatContextMenuAnimationStyle.cupertinoSheet,
                ),
              ),
              ChoiceChip(
                label: const Text('ScaleFade'),
                selected:
                    _animationStyle == ChatContextMenuAnimationStyle.scaleFade,
                onSelected: (_) => setState(
                  () =>
                      _animationStyle = ChatContextMenuAnimationStyle.scaleFade,
                ),
              ),
              FilterChip(
                label: const Text('useRootNavigator'),
                selected: _useRootNavigator,
                onSelected: (bool v) => setState(() => _useRootNavigator = v),
              ),
            ],
          ),
          Expanded(
            child: Row(
              children: <Widget>[
                Container(
                  width: 150,
                  color: colors.surfaceContainerLow,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Sidebar Pane',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Right pane hosts a clipped nested Navigator.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: ClipRect(
                    child: Navigator(
                      onGenerateRoute: (RouteSettings settings) {
                        return PageRouteBuilder<void>(
                          settings: settings,
                          pageBuilder:
                              (
                                BuildContext ctx,
                                Animation<double> a,
                                Animation<double> b,
                              ) {
                                return Container(
                                  color: colors.surface,
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          _AnchorCard(
                                            title: 'Top-Left',
                                            axis: _axis,
                                            positionMode: _positionMode,
                                            animationStyle: _animationStyle,
                                            useRootNavigator: _useRootNavigator,
                                          ),
                                          _AnchorCard(
                                            title: 'Top-Right',
                                            axis: _axis,
                                            positionMode: _positionMode,
                                            animationStyle: _animationStyle,
                                            useRootNavigator: _useRootNavigator,
                                          ),
                                        ],
                                      ),
                                      _AnchorCard(
                                        title: 'Center Target (Tap or Right-Click)',
                                        axis: _axis,
                                        positionMode: _positionMode,
                                        animationStyle: _animationStyle,
                                        useRootNavigator: _useRootNavigator,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          _AnchorCard(
                                            title: 'Bottom-Left',
                                            axis: _axis,
                                            positionMode: _positionMode,
                                            animationStyle: _animationStyle,
                                            useRootNavigator: _useRootNavigator,
                                          ),
                                          _AnchorCard(
                                            title: 'Bottom-Right',
                                            axis: _axis,
                                            positionMode: _positionMode,
                                            animationStyle: _animationStyle,
                                            useRootNavigator: _useRootNavigator,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 单页内复用的四象限测试锚点卡片组件。
///
/// Single-page reusable quadrant anchor card widget.
class _AnchorCard extends StatelessWidget {
  /// 创建一个锚点测试卡片。
  ///
  /// Creates an [_AnchorCard].
  ///
  /// **参数 / Parameters:**
  /// - [title]: 卡片标题 / Card title text.
  /// - [axis]: 菜单排布轴向 / Menu placement axis.
  /// - [positionMode]: 菜单定位模式 / Menu positioning mode.
  /// - [animationStyle]: 菜单动画样式 / Menu animation style.
  /// - [useRootNavigator]: 是否推入根 Navigator / Whether to push onto the root navigator.
  const _AnchorCard({
    required this.title,
    required this.axis,
    required this.positionMode,
    required this.animationStyle,
    required this.useRootNavigator,
  });

  /// 卡片标题。
  ///
  /// Card label.
  final String title;

  /// 菜单排布方向。
  ///
  /// Placement axis.
  final Axis axis;

  /// 定位模式。
  ///
  /// Positioning mode.
  final ChatContextMenuPositionMode positionMode;

  /// 动画风格。
  ///
  /// Animation style.
  final ChatContextMenuAnimationStyle animationStyle;

  /// 是否使用根 Navigator。
  ///
  /// Whether to push onto the root navigator.
  final bool useRootNavigator;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ChatContextMenu(
      triggerConfig: ChatContextMenuTriggerConfig.tap(
        enableSecondaryTap: true,
        useRootNavigator: useRootNavigator,
      ),
      style: ChatContextMenuStyle(axis: axis, positionMode: positionMode),
      animationConfig: ChatContextMenuAnimationConfig(
        animationStyle: animationStyle,
      ),
      panelLayout: ChatContextMenuPanelLayout.verticalList,
      actions: const <ChatContextMenuAction>[
        ChatContextMenuAction(label: 'Inspect Bounds', icon: Icons.straighten),
        ChatContextMenuAction(label: 'Duplicate', icon: Icons.copy),
        ChatContextMenuAction(
          label: 'Remove',
          icon: Icons.delete_outline,
          isDestructive: true,
        ),
      ],
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(title, style: Theme.of(context).textTheme.labelLarge),
        ),
      ),
    );
  }
}
