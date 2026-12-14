import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:flutter/widgets.dart';

/// 二级子菜单切换、锚点按压缩放以及内置弹出/关闭过渡动画的动效子主题。
///
/// Sub-theme defining durations, curves, slide offsets, and transition builders for submenu navigation, anchor scaling, and menu route transitions.
class ChatContextMenuMotionThemeData {
  /// 创建动效子主题数据。
  ///
  /// Creates a [ChatContextMenuMotionThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [submenuTransitionDuration]: 二级菜单内容推入/淡入时长 / Forward duration of submenu content transition.
  /// - [submenuReverseTransitionDuration]: 二级菜单退场时长；为空时回退 [submenuTransitionDuration] / Reverse duration of submenu transition; falls back to [submenuTransitionDuration].
  /// - [submenuSizeDuration]: 容器 `AnimatedSize` 宽高形变时长 / Duration of container size morphing during submenu navigation.
  /// - [submenuSizeCurve]: 容器形变曲线 / Curve of container size morphing.
  /// - [submenuInCurve]: 新层级滑入/淡入曲线 / Entrance curve for incoming submenu level.
  /// - [submenuOutCurve]: 旧层级滑出/淡出曲线 / Exit curve for outgoing submenu level.
  /// - [submenuSlideOffset]: 方向滑移比例 / Fractional horizontal slide offset for submenu transitions.
  /// - [submenuTransitionBuilder]: 全局可覆盖的二级菜单过渡构建器 / Optional global custom transition builder for submenu navigation.
  /// - [anchorScaleDuration]: 锚点激活按压缩放时长 / Duration of anchor press-scale animation.
  /// - [anchorScaleCurve]: 锚点按压缩放曲线 / Curve of anchor press-scale animation.
  /// - [scaleFadeDuration]: `scaleFade` 内置风格默认时长 / Default duration for `scaleFade` transition style.
  /// - [scaleFadeCurve]: `scaleFade` 内置曲线 / Default curve for `scaleFade` transition style.
  /// - [cupertinoSheetDuration]: `cupertinoSheet` 内置风格默认时长 / Default duration for `cupertinoSheet` transition style.
  /// - [cupertinoSheetScaleCurve]: `cupertinoSheet` 正向缩放曲线 / Forward scale curve for `cupertinoSheet`.
  /// - [cupertinoSheetReverseScaleCurve]: `cupertinoSheet` 反向缩放曲线 / Reverse scale curve for `cupertinoSheet`.
  /// - [cupertinoSheetOpacityCurve]: `cupertinoSheet` 正向透明度曲线 / Forward opacity curve for `cupertinoSheet`.
  /// - [cupertinoSheetReverseOpacityCurve]: `cupertinoSheet` 反向透明度曲线 / Reverse opacity curve for `cupertinoSheet`.
  const ChatContextMenuMotionThemeData({
    this.submenuTransitionDuration = const Duration(milliseconds: 220),
    this.submenuReverseTransitionDuration,
    this.submenuSizeDuration = const Duration(milliseconds: 220),
    this.submenuSizeCurve = Curves.easeOutCubic,
    this.submenuInCurve = Curves.easeOutCubic,
    this.submenuOutCurve = Curves.easeInCubic,
    this.submenuSlideOffset = 0.08,
    this.submenuTransitionBuilder,
    this.anchorScaleDuration = const Duration(milliseconds: 140),
    this.anchorScaleCurve = Curves.easeOutCubic,
    this.scaleFadeDuration = const Duration(milliseconds: 150),
    this.scaleFadeCurve = Curves.fastOutSlowIn,
    this.cupertinoSheetDuration = const Duration(milliseconds: 335),
    this.cupertinoSheetScaleCurve = Curves.easeOutBack,
    this.cupertinoSheetReverseScaleCurve = Curves.easeInBack,
    this.cupertinoSheetOpacityCurve = Curves.linear,
    this.cupertinoSheetReverseOpacityCurve = const Interval(0.5, 1.0),
  });

  /// 二级菜单内容推入/淡入时长 / Forward duration of submenu content transition.
  final Duration submenuTransitionDuration;

  /// 二级菜单退场时长（为空时回退 [submenuTransitionDuration]） / Reverse duration of submenu transition.
  final Duration? submenuReverseTransitionDuration;

  /// 容器 `AnimatedSize` 宽高形变时长 / Duration of submenu container size morphing.
  final Duration submenuSizeDuration;

  /// 容器形变曲线 / Curve of submenu container size morphing.
  final Curve submenuSizeCurve;

  /// 新层级滑入/淡入曲线 / Entrance curve for incoming submenu level.
  final Curve submenuInCurve;

  /// 旧层级滑出/淡出曲线 / Exit curve for outgoing submenu level.
  final Curve submenuOutCurve;

  /// 方向滑移比例 / Fractional horizontal slide offset for submenu transitions.
  final double submenuSlideOffset;

  /// 全局可覆盖的二级菜单过渡构建器 / Optional global custom transition builder for submenu navigation.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 锚点激活按压缩放时长 / Duration of anchor press-scale animation.
  final Duration anchorScaleDuration;

  /// 锚点按压缩放曲线 / Curve of anchor press-scale animation.
  final Curve anchorScaleCurve;

  /// `scaleFade` 内置风格默认时长 / Default duration for `scaleFade`.
  final Duration scaleFadeDuration;

  /// `scaleFade` 内置曲线 / Default curve for `scaleFade`.
  final Curve scaleFadeCurve;

  /// `cupertinoSheet` 内置风格默认时长 / Default duration for `cupertinoSheet`.
  final Duration cupertinoSheetDuration;

  /// `cupertinoSheet` 正向缩放曲线 / Forward scale curve for `cupertinoSheet`.
  final Curve cupertinoSheetScaleCurve;

  /// `cupertinoSheet` 反向缩放曲线 / Reverse scale curve for `cupertinoSheet`.
  final Curve cupertinoSheetReverseScaleCurve;

  /// `cupertinoSheet` 正向透明度曲线 / Forward opacity curve for `cupertinoSheet`.
  final Curve cupertinoSheetOpacityCurve;

  /// `cupertinoSheet` 反向透明度曲线 / Reverse opacity curve for `cupertinoSheet`.
  final Curve cupertinoSheetReverseOpacityCurve;

  /// 复制并覆盖部分字段生成新的动效子主题。
  ///
  /// Returns a copy of this motion theme with the specified fields replaced.
  ///
  /// **参数 / Parameters:**
  /// - [submenuTransitionDuration]: 覆盖二级菜单切换时长 / Overrides [submenuTransitionDuration].
  /// - [submenuReverseTransitionDuration]: 覆盖二级菜单退场时长 / Overrides [submenuReverseTransitionDuration].
  /// - [submenuSizeDuration]: 覆盖容器形变时长 / Overrides [submenuSizeDuration].
  /// - [submenuSizeCurve]: 覆盖容器形变曲线 / Overrides [submenuSizeCurve].
  /// - [submenuInCurve]: 覆盖入场曲线 / Overrides [submenuInCurve].
  /// - [submenuOutCurve]: 覆盖退场曲线 / Overrides [submenuOutCurve].
  /// - [submenuSlideOffset]: 覆盖方向滑移比例 / Overrides [submenuSlideOffset].
  /// - [submenuTransitionBuilder]: 覆盖二级菜单过渡构建器 / Overrides [submenuTransitionBuilder].
  /// - [anchorScaleDuration]: 覆盖锚点缩放时长 / Overrides [anchorScaleDuration].
  /// - [anchorScaleCurve]: 覆盖锚点缩放曲线 / Overrides [anchorScaleCurve].
  /// - [scaleFadeDuration]: 覆盖 `scaleFade` 时长 / Overrides [scaleFadeDuration].
  /// - [scaleFadeCurve]: 覆盖 `scaleFade` 曲线 / Overrides [scaleFadeCurve].
  /// - [cupertinoSheetDuration]: 覆盖 `cupertinoSheet` 时长 / Overrides [cupertinoSheetDuration].
  /// - [cupertinoSheetScaleCurve]: 覆盖正向缩放曲线 / Overrides [cupertinoSheetScaleCurve].
  /// - [cupertinoSheetReverseScaleCurve]: 覆盖反向缩放曲线 / Overrides [cupertinoSheetReverseScaleCurve].
  /// - [cupertinoSheetOpacityCurve]: 覆盖正向透明度曲线 / Overrides [cupertinoSheetOpacityCurve].
  /// - [cupertinoSheetReverseOpacityCurve]: 覆盖反向透明度曲线 / Overrides [cupertinoSheetReverseOpacityCurve].
  ///
  /// **返回值 / Returns:**
  /// - 新的 [ChatContextMenuMotionThemeData] 实例 / A new [ChatContextMenuMotionThemeData] instance.
  ChatContextMenuMotionThemeData copyWith({
    Duration? submenuTransitionDuration,
    Duration? submenuReverseTransitionDuration,
    Duration? submenuSizeDuration,
    Curve? submenuSizeCurve,
    Curve? submenuInCurve,
    Curve? submenuOutCurve,
    double? submenuSlideOffset,
    ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder,
    Duration? anchorScaleDuration,
    Curve? anchorScaleCurve,
    Duration? scaleFadeDuration,
    Curve? scaleFadeCurve,
    Duration? cupertinoSheetDuration,
    Curve? cupertinoSheetScaleCurve,
    Curve? cupertinoSheetReverseScaleCurve,
    Curve? cupertinoSheetOpacityCurve,
    Curve? cupertinoSheetReverseOpacityCurve,
  }) {
    return ChatContextMenuMotionThemeData(
      submenuTransitionDuration: submenuTransitionDuration ?? this.submenuTransitionDuration,
      submenuReverseTransitionDuration:
          submenuReverseTransitionDuration ?? this.submenuReverseTransitionDuration,
      submenuSizeDuration: submenuSizeDuration ?? this.submenuSizeDuration,
      submenuSizeCurve: submenuSizeCurve ?? this.submenuSizeCurve,
      submenuInCurve: submenuInCurve ?? this.submenuInCurve,
      submenuOutCurve: submenuOutCurve ?? this.submenuOutCurve,
      submenuSlideOffset: submenuSlideOffset ?? this.submenuSlideOffset,
      submenuTransitionBuilder: submenuTransitionBuilder ?? this.submenuTransitionBuilder,
      anchorScaleDuration: anchorScaleDuration ?? this.anchorScaleDuration,
      anchorScaleCurve: anchorScaleCurve ?? this.anchorScaleCurve,
      scaleFadeDuration: scaleFadeDuration ?? this.scaleFadeDuration,
      scaleFadeCurve: scaleFadeCurve ?? this.scaleFadeCurve,
      cupertinoSheetDuration: cupertinoSheetDuration ?? this.cupertinoSheetDuration,
      cupertinoSheetScaleCurve: cupertinoSheetScaleCurve ?? this.cupertinoSheetScaleCurve,
      cupertinoSheetReverseScaleCurve:
          cupertinoSheetReverseScaleCurve ?? this.cupertinoSheetReverseScaleCurve,
      cupertinoSheetOpacityCurve: cupertinoSheetOpacityCurve ?? this.cupertinoSheetOpacityCurve,
      cupertinoSheetReverseOpacityCurve:
          cupertinoSheetReverseOpacityCurve ?? this.cupertinoSheetReverseOpacityCurve,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatContextMenuMotionThemeData &&
        other.submenuTransitionDuration == submenuTransitionDuration &&
        other.submenuReverseTransitionDuration == submenuReverseTransitionDuration &&
        other.submenuSizeDuration == submenuSizeDuration &&
        other.submenuSizeCurve == submenuSizeCurve &&
        other.submenuInCurve == submenuInCurve &&
        other.submenuOutCurve == submenuOutCurve &&
        other.submenuSlideOffset == submenuSlideOffset &&
        other.submenuTransitionBuilder == submenuTransitionBuilder &&
        other.anchorScaleDuration == anchorScaleDuration &&
        other.anchorScaleCurve == anchorScaleCurve &&
        other.scaleFadeDuration == scaleFadeDuration &&
        other.scaleFadeCurve == scaleFadeCurve &&
        other.cupertinoSheetDuration == cupertinoSheetDuration &&
        other.cupertinoSheetScaleCurve == cupertinoSheetScaleCurve &&
        other.cupertinoSheetReverseScaleCurve == cupertinoSheetReverseScaleCurve &&
        other.cupertinoSheetOpacityCurve == cupertinoSheetOpacityCurve &&
        other.cupertinoSheetReverseOpacityCurve == cupertinoSheetReverseOpacityCurve;
  }

  @override
  int get hashCode => Object.hash(
    submenuTransitionDuration,
    submenuReverseTransitionDuration,
    submenuSizeDuration,
    submenuSizeCurve,
    submenuInCurve,
    submenuOutCurve,
    submenuSlideOffset,
    submenuTransitionBuilder,
    anchorScaleDuration,
    anchorScaleCurve,
    scaleFadeDuration,
    scaleFadeCurve,
    cupertinoSheetDuration,
    cupertinoSheetScaleCurve,
    cupertinoSheetReverseScaleCurve,
    cupertinoSheetOpacityCurve,
    cupertinoSheetReverseOpacityCurve,
  );
}
