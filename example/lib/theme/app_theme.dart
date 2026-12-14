import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

/// 示例应用的浅色与深色主题配置。
///
/// Light and dark theme definitions for the example application.
abstract final class AppTheme {
  /// 浅色模式主题配置。
  ///
  /// Light-mode [ThemeData] definition.
  static ThemeData light = FlexThemeData.light(
    scheme: FlexScheme.shadGreen,
    fixedColorStyle: FlexFixedColorStyle.seeded,
    lightIsWhite: true,
    subThemesData: const FlexSubThemesData(
      interactionEffects: true,
      tintedDisabledControls: true,
      blendOnColors: true,
      scaffoldBackgroundBaseColor: FlexScaffoldBaseColor.surface,
      useMaterial3Typography: true,
      useM2StyleDividerInM3: true,
      thickBorderWidth: 1.0,
      defaultRadius: 10.0,
      appBarScrolledUnderElevation: 0.0,
      appBarCenterTitle: true,
    ),
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    cupertinoOverrideTheme: const CupertinoThemeData(applyThemeToAll: true),
  );

  /// 深色模式主题配置。
  ///
  /// Dark-mode [ThemeData] definition.
  static ThemeData dark = FlexThemeData.dark(
    scheme: FlexScheme.shadGreen,
    fixedColorStyle: FlexFixedColorStyle.seeded,
    subThemesData: const FlexSubThemesData(
      interactionEffects: true,
      tintedDisabledControls: true,
      blendOnColors: true,
      useMaterial3Typography: true,
      useM2StyleDividerInM3: true,
      thickBorderWidth: 1.0,
      defaultRadius: 10.0,
      appBarScrolledUnderElevation: 0.0,
      appBarCenterTitle: true,
    ),
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    cupertinoOverrideTheme: const CupertinoThemeData(applyThemeToAll: true),
  );
}
