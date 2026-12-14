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

class _ExampleAppState extends State<ExampleApp> {
  ThemeMode _themeMode = ThemeMode.system;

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
