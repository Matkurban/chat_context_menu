import 'dart:async';

import 'package:chat_context_menu/src/models/cascading_submenu_shell_style.dart';
import 'package:chat_context_menu/src/models/chat_context_menu_action.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:chat_context_menu/src/typedefs/chat_context_menu_typedefs.dart';
import 'package:chat_context_menu/src/widgets/cascading_submenu_entry.dart';
import 'package:chat_context_menu/src/widgets/cascading_submenu_overlay.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// 管理独立侧边级联二级子面板浮层栈、桌面悬停防抖定时器与帧相位安全回收的协调器。
///
/// Coordinator managing the stack of independent cascading submenu overlays, desktop hover debounce timers, and build-phase-safe cleanup.
class CascadingSubmenuCoordinator {
  /// 创建一个独立级联二级子面板协调器。
  ///
  /// Creates a [CascadingSubmenuCoordinator].
  ///
  /// **参数 / Parameters:**
  /// - [onDismissMenu]: 执行带 `autoDismiss: true` 的叶子操作项时关闭整个菜单树的回调 / Callback dismissing the entire context menu when a leaf auto-dismiss action runs.
  CascadingSubmenuCoordinator({this.onDismissMenu});

  /// 关闭整个上下文菜单树的回调 / Callback invoked to dismiss the entire enclosing context menu.
  final VoidCallback? onDismissMenu;

  /// 已展开的各级独立子面板记录栈（索引 `0` 对应第一级侧边子面板） / Stack of active cascading submenu entries.
  final List<CascadingSubmenuEntry> _entries = <CascadingSubmenuEntry>[];

  /// 各父级（`0` 为主面板，`1` 为一级子面板……）当前展开项 ID 映射，供高亮父行使用 / Map from parent level index to currently open action ID for row highlighting.
  final ValueNotifier<Map<int, String>> activeActionIds = ValueNotifier<Map<int, String>>(
    const <int, String>{},
  );

  /// 桌面端悬停防抖定时器 / Debounce timer for desktop hover open/close transitions.
  Timer? _hoverTimer;

  /// 协调器是否已销毁 / Whether this coordinator has been disposed.
  bool _disposed = false;

  /// 当前是否存在至少一个已展开的独立级联子面板 / Whether at least one cascading submenu overlay is open.
  bool get hasOpenSubmenus => _entries.isNotEmpty;

  /// 查询指定父级（`0` 为主面板）当前处于展开态的操作项 ID / Returns the open action ID at parent [level], or `null`.
  ///
  /// **参数 / Parameters:**
  /// - [level]: 父级面板层级索引 / Parent panel level index (`0` for root panel).
  ///
  /// **返回值 / Returns:**
  /// - 当前已展开子菜单的操作项 ID，未展开时返回 `null` / Active action ID at [level], or `null`.
  String? activeActionIdAtLevel(int level) => activeActionIds.value[level];

  /// 取消尚未触发的悬停防抖定时器 / Cancels any pending hover debounce timer.
  void cancelHoverTimer() {
    _hoverTimer?.cancel();
    _hoverTimer = null;
  }

  /// 立即在指定层级展开独立侧边级联子面板（点击触发或悬停防抖到期后调用）。
  ///
  /// Immediately opens a cascading submenu overlay at [level] beside [triggerContext].
  ///
  /// **参数 / Parameters:**
  /// - [level]: 目标子面板在栈中的索引（`0` 表示主面板触发的第一级侧边子面板） / Target submenu stack index (`0` for first cascading submenu).
  /// - [action]: 包含 `subActions` 的父级操作项 / Parent action containing `subActions`.
  /// - [triggerContext]: 触发操作项的 [BuildContext] / [BuildContext] of the trigger action tile.
  /// - [parentPanelContext]: 触发行所属父面板外壳的 [BuildContext] / [BuildContext] of the enclosing parent panel shell.
  /// - [parentIsHorizontalBar]: 父面板是否为横向栏布局 / Whether the parent panel uses `horizontalBar` layout.
  /// - [shellStyle]: 从主菜单继承的外壳视觉样式 / Shell visual tokens inherited from the root menu.
  /// - [listMinWidth]: 可选列表最小宽度 / Optional minimum list width.
  /// - [listMaxWidth]: 可选列表最大宽度 / Optional maximum list width.
  /// - [submenuTransitionBuilder]: 可选自定义二级菜单过渡构建器 / Optional custom submenu transition builder.
  void openSubmenuImmediate({
    required int level,
    required ChatContextMenuAction action,
    required BuildContext triggerContext,
    required BuildContext parentPanelContext,
    required bool parentIsHorizontalBar,
    required CascadingSubmenuShellStyle shellStyle,
    double? listMinWidth,
    double? listMaxWidth,
    ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder,
  }) {
    if (_disposed || !action.hasSubActions) return;
    cancelHoverTimer();

    final String actionKey = action.id ?? action.label;
    if (_entries.length > level &&
        (_entries[level].action.id ?? _entries[level].action.label) == actionKey) {
      closeFromLevel(level + 1);
      return;
    }

    closeFromLevel(level);
    if (!triggerContext.mounted || !parentPanelContext.mounted) return;

    final OverlayState? overlay = Overlay.maybeOf(triggerContext);
    if (overlay == null) return;
    final RenderObject? overlayRo = overlay.context.findRenderObject();
    final RenderBox? overlayBox = overlayRo is RenderBox && overlayRo.hasSize ? overlayRo : null;
    if (overlayBox == null) return;

    final RenderBox? triggerBox = triggerContext.findRenderObject() as RenderBox?;
    final RenderBox? parentBox = parentPanelContext.findRenderObject() as RenderBox?;
    if (triggerBox == null || !triggerBox.hasSize || parentBox == null || !parentBox.hasSize) {
      return;
    }

    final Rect triggerRect =
        triggerBox.localToGlobal(Offset.zero, ancestor: overlayBox) & triggerBox.size;
    final Rect parentPanelRect =
        parentBox.localToGlobal(Offset.zero, ancestor: overlayBox) & parentBox.size;
    final bool preferLeft = level > 0 ? _entries[level - 1].openedToLeft : false;

    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(triggerContext);
    final CapturedThemes capturedThemes = InheritedTheme.capture(
      from: triggerContext,
      to: overlay.context,
    );
    final GlobalKey shellKey = GlobalKey();
    late final CascadingSubmenuEntry record;

    final OverlayEntry overlayEntry = OverlayEntry(
      builder: (BuildContext _) {
        return capturedThemes.wrap(
          ChatContextMenuTheme(
            data: theme,
            child: DefaultTextStyle.merge(
              style: theme.resolvedDefaultTextStyle,
              child: CascadingSubmenuOverlay(
                level: level + 1,
                actions: action.subActions!,
                triggerRect: triggerRect,
                parentPanelRect: parentPanelRect,
                parentIsHorizontalBar: parentIsHorizontalBar,
                preferLeft: preferLeft,
                overlaySize: overlayBox.size,
                shellStyle: shellStyle,
                listMinWidth: listMinWidth,
                listMaxWidth: listMaxWidth,
                submenuTransitionBuilder: submenuTransitionBuilder,
                shellKey: shellKey,
                activeActionIds: activeActionIds,
                onOpenedDirectionResolved: (bool openedToLeft) {
                  record.openedToLeft = openedToLeft;
                },
                onPanelMouseEnter: cancelHoverTimer,
                onActionTap: (ChatContextMenuAction tapped, BuildContext tileCtx) {
                  if (tapped.hasSubActions) {
                    final BuildContext? currentShellCtx = shellKey.currentContext;
                    if (currentShellCtx != null) {
                      openSubmenuImmediate(
                        level: level + 1,
                        action: tapped,
                        triggerContext: tileCtx,
                        parentPanelContext: currentShellCtx,
                        parentIsHorizontalBar: false,
                        shellStyle: shellStyle,
                        listMinWidth: listMinWidth,
                        listMaxWidth: listMaxWidth,
                        submenuTransitionBuilder: submenuTransitionBuilder,
                      );
                    }
                    return;
                  }
                  tapped.onPressed?.call();
                  if (tapped.autoDismiss) {
                    closeAll();
                    onDismissMenu?.call();
                  }
                },
                onActionHover:
                    (ChatContextMenuAction hovered, bool isHovered, BuildContext tileCtx) {
                      if (!isHovered) return;
                      final Duration delay = theme.motionTheme.cascadingSubmenuHoverDelay;
                      if (hovered.hasSubActions) {
                        final BuildContext? currentShellCtx = shellKey.currentContext;
                        if (currentShellCtx != null) {
                          scheduleHoverOpen(
                            delay: delay,
                            level: level + 1,
                            action: hovered,
                            triggerContext: tileCtx,
                            parentPanelContext: currentShellCtx,
                            parentIsHorizontalBar: false,
                            shellStyle: shellStyle,
                            listMinWidth: listMinWidth,
                            listMaxWidth: listMaxWidth,
                            submenuTransitionBuilder: submenuTransitionBuilder,
                          );
                        }
                      } else {
                        scheduleHoverCloseFrom(level + 1, delay);
                      }
                    },
              ),
            ),
          ),
        );
      },
    );

    record = CascadingSubmenuEntry(
      action: action,
      triggerRect: triggerRect,
      parentPanelRect: parentPanelRect,
      openedToLeft: preferLeft,
      overlayEntry: overlayEntry,
      shellKey: shellKey,
    );
    _entries.add(record);
    _syncActiveIds();
    overlay.insert(overlayEntry);
  }

  /// 桌面端悬停在带子菜单项上时，延迟 [delay] 后自动展开级联子面板。
  ///
  /// Schedules opening a cascading submenu after [delay] for desktop hover interaction.
  ///
  /// **参数 / Parameters:**
  /// - [delay]: 悬停防抖延迟 / Hover debounce delay.
  /// - [level]: 目标子面板栈索引 / Target submenu stack index.
  /// - [action]: 父级操作项 / Parent action with `subActions`.
  /// - [triggerContext]: 触发行上下文 / Trigger tile [BuildContext].
  /// - [parentPanelContext]: 父面板外壳上下文 / Parent panel shell [BuildContext].
  /// - [parentIsHorizontalBar]: 父面板是否为横向栏布局 / Whether parent panel is `horizontalBar`.
  /// - [shellStyle]: 外壳视觉样式 / Shell visual tokens.
  /// - [listMinWidth]: 可选列表最小宽度 / Optional minimum list width.
  /// - [listMaxWidth]: 可选列表最大宽度 / Optional maximum list width.
  /// - [submenuTransitionBuilder]: 可选自定义过渡构建器 / Optional custom submenu transition builder.
  void scheduleHoverOpen({
    required Duration delay,
    required int level,
    required ChatContextMenuAction action,
    required BuildContext triggerContext,
    required BuildContext parentPanelContext,
    required bool parentIsHorizontalBar,
    required CascadingSubmenuShellStyle shellStyle,
    double? listMinWidth,
    double? listMaxWidth,
    ChatContextMenuSubmenuTransitionBuilder? submenuTransitionBuilder,
  }) {
    if (_disposed) return;
    cancelHoverTimer();
    _hoverTimer = Timer(delay, () {
      if (_disposed) return;
      openSubmenuImmediate(
        level: level,
        action: action,
        triggerContext: triggerContext,
        parentPanelContext: parentPanelContext,
        parentIsHorizontalBar: parentIsHorizontalBar,
        shellStyle: shellStyle,
        listMinWidth: listMinWidth,
        listMaxWidth: listMaxWidth,
        submenuTransitionBuilder: submenuTransitionBuilder,
      );
    });
  }

  /// 桌面端悬停在同级普通项上时，延迟 [delay] 后关闭第 [level] 级及更深子面板。
  ///
  /// Schedules closing submenu levels from [level] downward after [delay].
  ///
  /// **参数 / Parameters:**
  /// - [level]: 起始关闭层级索引 / First submenu level index to close.
  /// - [delay]: 悬停防抖延迟 / Hover debounce delay.
  void scheduleHoverCloseFrom(int level, Duration delay) {
    if (_disposed || _entries.length <= level) return;
    cancelHoverTimer();
    _hoverTimer = Timer(delay, () {
      if (_disposed) return;
      closeFromLevel(level);
    });
  }

  /// 关闭当前最深一级级联子面板（响应 `Escape` 键逐级返回）。
  ///
  /// Closes the deepest open cascading submenu level, returning `true` if one was closed.
  ///
  /// **返回值 / Returns:**
  /// - 若存在并成功关闭了最深一级子面板返回 `true`，否则返回 `false` / `true` if a submenu level was closed, otherwise `false`.
  bool closeDeepest() {
    if (_entries.isEmpty) return false;
    closeFromLevel(_entries.length - 1);
    return true;
  }

  /// 关闭第 [level] 级及所有更深层级的独立级联子面板。
  ///
  /// Safely removes all cascading submenu overlays starting from [level].
  ///
  /// **参数 / Parameters:**
  /// - [level]: 起始关闭层级索引 / Starting level index to remove.
  /// - [notify]: 是否立即同步通知 [activeActionIds]；在 `build` 阶段清理时应传 `false` 延后至帧末刷新 / Whether to notify [activeActionIds] immediately; pass `false` during build to defer updates post-frame.
  void closeFromLevel(int level, {bool notify = true}) {
    if (level < 0 || level >= _entries.length) return;
    for (int i = _entries.length - 1; i >= level; i--) {
      final OverlayEntry entry = _entries.removeAt(i).overlayEntry;
      _safeRemoveEntry(entry);
    }
    if (notify) {
      _syncActiveIds();
    } else if (activeActionIds.value.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          activeActionIds.value = <int, String>{
            for (int i = 0; i < _entries.length; i++)
              i: _entries[i].action.id ?? _entries[i].action.label,
          };
        }
      });
    }
  }

  /// 取消悬停定时器并一次性清理全部级联子面板浮层。
  ///
  /// Cancels pending hover timers and removes all open cascading submenu overlays.
  ///
  /// **参数 / Parameters:**
  /// - [notify]: 是否立即同步通知 [activeActionIds]；在 `build` 阶段清理时传 `false` / Whether to notify [activeActionIds] synchronously; pass `false` during build.
  void closeAll({bool notify = true}) {
    cancelHoverTimer();
    closeFromLevel(0, notify: notify);
  }

  /// 释放全部级联浮层、定时器与监听源 / Disposes all overlays, timers, and notifiers.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    cancelHoverTimer();
    for (int i = _entries.length - 1; i >= 0; i--) {
      _safeRemoveEntry(_entries.removeAt(i).overlayEntry);
    }
    activeActionIds.dispose();
  }

  /// 同步当前展开栈至 [activeActionIds]，在构建帧阶段自动延后至帧末避免 `setState during build`。
  ///
  /// Syncs active action IDs per parent level, deferring post-frame when inside persistent callbacks.
  void _syncActiveIds() {
    if (_disposed) return;
    final Map<int, String> next = <int, String>{
      for (int i = 0; i < _entries.length; i++)
        i: _entries[i].action.id ?? _entries[i].action.label,
    };
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          activeActionIds.value = <int, String>{
            for (int i = 0; i < _entries.length; i++)
              i: _entries[i].action.id ?? _entries[i].action.label,
          };
        }
      });
    } else {
      activeActionIds.value = next;
    }
  }

  /// 帧相位安全移除 [OverlayEntry]，避免在 build 阶段同步修改 Overlay 触发断言。
  ///
  /// Safely removes [entry], deferring to post-frame callback when inside persistent frame callbacks.
  ///
  /// **参数 / Parameters:**
  /// - [entry]: 待移除的浮层条目 / The [OverlayEntry] to remove.
  void _safeRemoveEntry(OverlayEntry entry) {
    if (!entry.mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (entry.mounted) entry.remove();
      });
    } else {
      entry.remove();
    }
  }
}
