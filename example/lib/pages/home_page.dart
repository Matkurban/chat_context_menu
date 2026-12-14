import 'package:example/pages/enterprise_chat_page.dart';
import 'package:example/pages/layout_and_nested_nav_page.dart';
import 'package:example/pages/selectable_rich_text_page.dart';
import 'package:material_ui/material_ui.dart';

/// 示例应用主导航页，聚合企业级聊天列表、富文本选择以及双向布局/嵌套路由三大演示场景。
///
/// Main showcase navigation page combining the enterprise chat list, selectable rich text, and layout/nested-navigator demos.
class HomePage extends StatefulWidget {
  /// 创建一个主导航页组件。
  ///
  /// Creates a [HomePage].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [themeMode]: 当前应用主题模式 / Current application [ThemeMode].
  /// - [onToggleTheme]: 切换亮暗主题的回调 / Callback to cycle light/dark/system theme modes.
  const HomePage({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  /// 当前主题模式。
  ///
  /// Active theme mode.
  final ThemeMode themeMode;

  /// 切换亮暗主题回调。
  ///
  /// Callback to toggle theme mode.
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

/// [HomePage] 的状态管理类。
///
/// State class for [HomePage].
class _HomePageState extends State<HomePage> {
  /// 当前选中的底部导航标签索引。
  ///
  /// Currently selected bottom navigation tab index.
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final IconData themeIcon = switch (widget.themeMode) {
      ThemeMode.system => Icons.brightness_auto,
      ThemeMode.dark => Icons.dark_mode,
      ThemeMode.light => Icons.light_mode,
    };

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          EnterpriseChatPage(
            themeIcon: themeIcon,
            onToggleTheme: widget.onToggleTheme,
          ),
          SelectableRichTextPage(
            themeIcon: themeIcon,
            onToggleTheme: widget.onToggleTheme,
          ),
          LayoutAndNestedNavPage(
            themeIcon: themeIcon,
            onToggleTheme: widget.onToggleTheme,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) =>
            setState(() => _selectedIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Enterprise IM',
          ),
          NavigationDestination(
            icon: Icon(Icons.text_fields_outlined),
            selectedIcon: Icon(Icons.text_fields),
            label: 'Selectable Rich',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_customize_outlined),
            selectedIcon: Icon(Icons.dashboard_customize),
            label: 'Layout & Nav',
          ),
        ],
      ),
    );
  }
}
