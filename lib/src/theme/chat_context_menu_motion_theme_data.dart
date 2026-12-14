import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:flutter/widgets.dart';

/// 二级子菜单切换、独立级联浮层、锚点按压缩放以及内置弹出/关闭过渡动画的动效子主题。
///
/// Sub-theme defining durations, curves, slide offsets, and transition builders for inline/cascading submenus, anchor scaling, and menu route transitions.
class ChatContextMenuMotionThemeData {
  /// 创建动效子主题数据。
  ///
  /// Creates a [ChatContextMenuMotionThemeData].
  ///
  /// **参数 / Parameters:**
  /// - [submenuTransitionDuration]: 内嵌二级菜单内容推入/淡入时长 / Forward duration of inline submenu content transition.
  /// - [submenuReverseTransitionDuration]: 内嵌二级菜单退场时长；为空时回退 [submenuTransitionDuration] / Reverse duration of inline submenu transition; falls back to [submenuTransitionDuration].
  /// - [submenuSizeDuration]: 容器 `AnimatedSize` 宽高形变时长 / Duration of container size morphing during inline submenu navigation.
  /// - [submenuSizeCurve]: 容器形变曲线 / Curve of container size morphing.
  /// - [submenuInCurve]: 新层级滑入/淡入曲线 / Entrance curve for incoming submenu level.
  /// - [submenuOutCurve]: 旧层级滑出/淡出曲线 / Exit curve for outgoing submenu level.
  /// - [submenuSlideOffset]: 内嵌二级菜单方向滑移比例 / Fractional horizontal slide offset for inline submenu transitions.
  /// - [submenuTransitionBuilder]: 全局可覆盖的二级菜单过渡构建器 / Optional global custom transition builder for submenu navigation.
  /// - [cascadingSubmenuHoverDelay]: 桌面端悬停触发展开/切换级联子面板的防抖延迟 / Desktop hover debounce delay for opening or switching cascading submenus.
  /// - [cascadingSubmenuDuration]: 独立级联子面板淡入轻滑时长 / Entrance transition duration for cascading submenu overlays.
  /// - [cascadingSubmenuCurve]: 独立级联子面板过渡曲线 / Entrance transition curve for cascading submenu overlays.
  /// - [cascadingSubmenuSlideOffset]: 独立级联子面板轻滑淡入偏移比例 / Fractional horizontal slide offset for cascading submenu overlays.
  /// - [cascadingSubmenuExitDuration]: 独立级联子面板反向淡出轻滑退场时长 / Reverse exit transition duration for cascading submenu overlays.
  /// - [cascadingSubmenuExitCurve]: 独立级联子面板退场动画曲线 / Reverse exit animation curve for cascading submenu overlays.
  /// - [cascadingSubmenuExitStagger]: 多级级联同时退场时由最深层向浅层的微交错延迟 / Micro-stagger delay from deepest to shallowest level during cascading exit.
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
    this.cascadingSubmenuHoverDelay = const Duration(milliseconds: 140),
    this.cascadingSubmenuDuration = const Duration(milliseconds: 180),
    this.cascadingSubmenuCurve = Curves.easeOutCubic,
    this.cascadingSubmenuSlideOffset = 0.06,
    this.cascadingSubmenuExitDuration = const Duration(milliseconds: 100),
    this.cascadingSubmenuExitCurve = Curves.easeInCubic,
    this.cascadingSubmenuExitStagger = const Duration(milliseconds: 22),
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

  /// 内嵌二级菜单内容推入/淡入时长 / Forward duration of inline submenu content transition.
  final Duration submenuTransitionDuration;

  /// 内嵌二级菜单退场时长（为空时回退 [submenuTransitionDuration]） / Reverse duration of inline submenu transition.
  final Duration? submenuReverseTransitionDuration;

  /// 容器 `AnimatedSize` 宽高形变时长 / Duration of submenu container size morphing.
  final Duration submenuSizeDuration;

  /// 容器形变曲线 / Curve of submenu container size morphing.
  final Curve submenuSizeCurve;

  /// 新层级滑入/淡入曲线 / Entrance curve for incoming submenu level.
  final Curve submenuInCurve;

  /// 旧层级滑出/淡出曲线 / Exit curve for outgoing submenu level.
  final Curve submenuOutCurve;

  /// 内嵌二级菜单方向滑移比例 / Fractional horizontal slide offset for inline submenu transitions.
  final double submenuSlideOffset;

  /// 全局可覆盖的二级菜单过渡构建器 / Optional global custom transition builder for submenu navigation.
  final ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder;

  /// 桌面端悬停防误触展开/切换级联子面板延迟 / Desktop hover debounce delay for cascading submenus.
  final Duration cascadingSubmenuHoverDelay;

  /// 独立级联子面板淡入轻滑时长 / Transition duration for cascading submenu overlays.
  final Duration cascadingSubmenuDuration;

  /// 独立级联子面板过渡曲线 / Transition curve for cascading submenu overlays.
  final Curve cascadingSubmenuCurve;

  /// 独立级联子面板轻滑淡入偏移比例 / Fractional slide offset for cascading submenu overlays.
  final double cascadingSubmenuSlideOffset;

  /// 独立级联子面板反向淡出轻滑退场时长 / Reverse exit transition duration for cascading submenu overlays.
  final Duration cascadingSubmenuExitDuration;

  /// 独立级联子面板退场动画曲线 / Reverse exit animation curve for cascading submenu overlays.
  final Curve cascadingSubmenuExitCurve;

  /// 多级级联同时退场时由最深层向浅层的微交错延迟 / Micro-stagger delay from deepest to shallowest level during cascading exit.
  final Duration cascadingSubmenuExitStagger;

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
  /// - [submenuTransitionDuration], [submenuReverseTransitionDuration], [submenuSizeDuration], [submenuSizeCurve], [submenuInCurve], [submenuOutCurve], [submenuSlideOffset], [submenuTransitionBuilder]: 内嵌二级菜单动效覆盖 / Inline submenu motion overrides.
  /// - [cascadingSubmenuHoverDelay], [cascadingSubmenuDuration], [cascadingSubmenuCurve], [cascadingSubmenuSlideOffset], [cascadingSubmenuExitDuration], [cascadingSubmenuExitCurve], [cascadingSubmenuExitStagger]: 独立级联子面板动效覆盖 / Cascading submenu motion overrides.
  /// - [anchorScaleDuration], [anchorScaleCurve]: 锚点缩放动效覆盖 / Anchor scale motion overrides.
  /// - [scaleFadeDuration], [scaleFadeCurve], [cupertinoSheetDuration], [cupertinoSheetScaleCurve], [cupertinoSheetReverseScaleCurve], [cupertinoSheetOpacityCurve], [cupertinoSheetReverseOpacityCurve]: 路由过渡动效覆盖 / Route transition motion overrides.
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
    Duration? cascadingSubmenuHoverDelay,
    Duration? cascadingSubmenuDuration,
    Curve? cascadingSubmenuCurve,
    double? cascadingSubmenuSlideOffset,
    Duration? cascadingSubmenuExitDuration,
    Curve? cascadingSubmenuExitCurve,
    Duration? cascadingSubmenuExitStagger,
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
      cascadingSubmenuHoverDelay: cascadingSubmenuHoverDelay ?? this.cascadingSubmenuHoverDelay,
      cascadingSubmenuDuration: cascadingSubmenuDuration ?? this.cascadingSubmenuDuration,
      cascadingSubmenuCurve: cascadingSubmenuCurve ?? this.cascadingSubmenuCurve,
      cascadingSubmenuSlideOffset: cascadingSubmenuSlideOffset ?? this.cascadingSubmenuSlideOffset,
      cascadingSubmenuExitDuration:
          cascadingSubmenuExitDuration ?? this.cascadingSubmenuExitDuration,
      cascadingSubmenuExitCurve: cascadingSubmenuExitCurve ?? this.cascadingSubmenuExitCurve,
      cascadingSubmenuExitStagger: cascadingSubmenuExitStagger ?? this.cascadingSubmenuExitStagger,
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
        other.cascadingSubmenuHoverDelay == cascadingSubmenuHoverDelay &&
        other.cascadingSubmenuDuration == cascadingSubmenuDuration &&
        other.cascadingSubmenuCurve == cascadingSubmenuCurve &&
        other.cascadingSubmenuSlideOffset == cascadingSubmenuSlideOffset &&
        other.cascadingSubmenuExitDuration == cascadingSubmenuExitDuration &&
        other.cascadingSubmenuExitCurve == cascadingSubmenuExitCurve &&
        other.cascadingSubmenuExitStagger == cascadingSubmenuExitStagger &&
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
  int get hashCode => Object.hashAll(<Object?>[
    submenuTransitionDuration,
    submenuReverseTransitionDuration,
    submenuSizeDuration,
    submenuSizeCurve,
    submenuInCurve,
    submenuOutCurve,
    submenuSlideOffset,
    submenuTransitionBuilder,
    cascadingSubmenuHoverDelay,
    cascadingSubmenuDuration,
    cascadingSubmenuCurve,
    cascadingSubmenuSlideOffset,
    cascadingSubmenuExitDuration,
    cascadingSubmenuExitCurve,
    cascadingSubmenuExitStagger,
    anchorScaleDuration,
    anchorScaleCurve,
    scaleFadeDuration,
    scaleFadeCurve,
    cupertinoSheetDuration,
    cupertinoSheetScaleCurve,
    cupertinoSheetReverseScaleCurve,
    cupertinoSheetOpacityCurve,
    cupertinoSheetReverseOpacityCurve,
  ]);
}
