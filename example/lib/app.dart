import 'package:example/pages/home_page.dart';
import 'package:example/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// `chat_context_menu` v5.0.0 演示根应用组件，支持亮暗主题实时切换。
///
/// Root application widget for the `chat_context_menu` v5.0.0 showcase with live light/dark theme switching.
class ExampleApp extends StatefulWidget {
  /// 创建一个示例根应用组件。
  ///
  /// Creates an [ExampleApp].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

/// [ExampleApp] 的状态管理类。
///
/// State class for [ExampleApp].
class _ExampleAppState extends State<ExampleApp> {
  /// 当前应用主题模式（跟随系统、暗色或亮色）。
  ///
  /// Current application [ThemeMode].
  ThemeMode _themeMode = ThemeMode.system;

  /// 循环切换应用亮暗主题模式。
  ///
  /// Cycles between system, dark, and light theme modes.
  void _toggleTheme() {
    setState(() {
      _themeMode = switch (_themeMode) {
        ThemeMode.system => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.light,
        ThemeMode.light => ThemeMode.system,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat Context Menu v5.0.0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: HomePage(themeMode: _themeMode, onToggleTheme: _toggleTheme),
    );
  }
}
