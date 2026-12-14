import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:flutter/widgets.dart';

/// 单个已展开的独立侧边级联二级子面板运行态记录。
///
/// Internal runtime record tracking a single open cascading submenu overlay level.
class CascadingSubmenuEntry {
  /// 创建一个级联子面板运行态记录。
  ///
  /// Creates a [CascadingSubmenuEntry].
  ///
  /// **参数 / Parameters:**
  /// - [action]: 触发该级子面板的父级操作项 / Parent action that opened this submenu level.
  /// - [triggerRect]: 触发行在 Overlay 坐标系中的矩形 / Trigger tile rectangle in overlay coordinates.
  /// - [parentPanelRect]: 父面板外壳在 Overlay 坐标系中的矩形 / Parent panel shell rectangle in overlay coordinates.
  /// - [openedToLeft]: 该级子面板是否已翻转至左侧展开 / Whether this submenu level opened on the left side.
  /// - [overlayEntry]: 承载该级子面板的 [OverlayEntry] / The [OverlayEntry] hosting this submenu level.
  /// - [shellKey]: 绑定到该级子面板外壳的 [GlobalKey]（供更深层级读取其矩形） / [GlobalKey] attached to this level's shell for deeper nested levels.
  CascadingSubmenuEntry({
    required this.action,
    required this.triggerRect,
    required this.parentPanelRect,
    required this.openedToLeft,
    required this.overlayEntry,
    required this.shellKey,
  });

  /// 触发该级子面板的父级操作项 / Parent action that opened this submenu level.
  final ChatContextMenuAction action;

  /// 触发行在 Overlay 坐标系中的矩形 / Trigger tile rectangle in overlay coordinates.
  final Rect triggerRect;

  /// 父面板外壳在 Overlay 坐标系中的矩形 / Parent panel shell rectangle in overlay coordinates.
  final Rect parentPanelRect;

  /// 该级子面板是否已翻转至左侧展开 / Whether this submenu level opened on the left side.
  bool openedToLeft;

  /// 承载该级子面板的 [OverlayEntry] / The [OverlayEntry] hosting this submenu level.
  final OverlayEntry overlayEntry;

  /// 绑定到该级子面板外壳的 [GlobalKey] / [GlobalKey] attached to this submenu level's shell.
  final GlobalKey shellKey;

  /// 该级子面板是否已进入反向退场动画阶段 / Whether this submenu level is currently playing its exit animation.
  bool isExiting = false;

  /// 由子面板状态注册的反向退场触发回调（支持交错延迟与单级时长上限钳制） / Exit animation trigger registered by the overlay state, supporting stagger delay and max reverse duration clamping.
  void Function({
    required Duration delay,
    Duration? maxReverseDuration,
    required VoidCallback onFinished,
  })?
  startExit;
}
