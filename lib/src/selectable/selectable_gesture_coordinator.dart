import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// `ChatSelectableText` 的多端按需手势识别协调器：闲置时保持零识别器分配，仅在首次按压时按需创建长按与桌面鼠标划选识别器，并通过轻量多击计时支持双击选词、三击选段与右键菜单，同时完全不抢占 `RichText` 内嵌 `TextSpan.recognizer` 的单击手势竞技场。
///
/// Lazy multi-platform gesture coordinator for `ChatSelectableText`: allocates zero recognizers while idle, instantiates long-press and mouse-drag recognizers only on demand, handles double/triple-tap and secondary click without stealing primary single-tap arena wins from inline `TextSpan.recognizer` links.
class SelectableGestureCoordinator {
  /// 创建一个可选择文本手势协调器。
  ///
  /// Creates a [SelectableGestureCoordinator].
  ///
  /// **参数 / Parameters:**
  /// - [debugOwner]: 识别器调试归属对象 / Debug owner for lazily created recognizers.
  /// - [isMounted]: 判断宿主状态是否仍挂载 / Returns whether the host state is mounted.
  /// - [isActive]: 判断当前是否处于选区激活态 / Returns whether selection mode is currently active.
  /// - [onActivate]: 长按或闲置右键激活选区的回调 / Callback invoked to activate selection.
  /// - [onSelectWord]: 双击选词回调 / Callback invoked on double tap to select a word.
  /// - [onSelectParagraph]: 三击选段回调 / Callback invoked on triple tap to select a paragraph.
  /// - [onTapInSelection]: 激活态下单点击或右键重选回调 / Callback invoked when tapping while active.
  /// - [onMouseDragStart]: 鼠标划选开始回调 / Callback invoked when mouse drag selection starts.
  /// - [onMouseDragUpdate]: 鼠标划选更新回调 / Callback invoked as mouse drag selection updates.
  /// - [onMouseDragEnd]: 鼠标划选结束或取消回调 / Callback invoked when mouse drag selection ends or cancels.
  SelectableGestureCoordinator({
    required this.debugOwner,
    required this.isMounted,
    required this.isActive,
    required this.onActivate,
    required this.onSelectWord,
    required this.onSelectParagraph,
    required this.onTapInSelection,
    required this.onMouseDragStart,
    required this.onMouseDragUpdate,
    required this.onMouseDragEnd,
  });

  /// 识别器调试归属对象。
  ///
  /// Debug owner attached to lazily created recognizers.
  final Object debugOwner;

  /// 检查宿主是否已挂载的回调。
  ///
  /// Callback checking whether the host state is mounted.
  final bool Function() isMounted;

  /// 检查选区是否处于激活态的回调。
  ///
  /// Callback checking whether selection mode is active.
  final bool Function() isActive;

  /// 长按或右键激活选区回调。
  ///
  /// Callback invoked on long press or secondary click activation.
  final ValueChanged<Offset> onActivate;

  /// 双击选词回调。
  ///
  /// Callback invoked on double tap.
  final ValueChanged<Offset> onSelectWord;

  /// 三击选段回调。
  ///
  /// Callback invoked on triple tap.
  final ValueChanged<Offset> onSelectParagraph;

  /// 激活态下点击或右键重选回调。
  ///
  /// Callback invoked when tapping inside an active selection.
  final ValueChanged<Offset> onTapInSelection;

  /// 鼠标拖拽划选开始回调。
  ///
  /// Callback invoked when mouse drag selection begins.
  final GestureDragStartCallback onMouseDragStart;

  /// 鼠标拖拽划选移动回调。
  ///
  /// Callback invoked when mouse drag selection updates.
  final GestureDragUpdateCallback onMouseDragUpdate;

  /// 鼠标拖拽划选结束或取消回调。
  ///
  /// Callback invoked when mouse drag selection completes or cancels.
  final VoidCallback onMouseDragEnd;

  /// 懒加载的长按识别器。
  ///
  /// Lazily instantiated long-press recognizer.
  LongPressGestureRecognizer? _longPressRecognizer;

  /// 懒加载的桌面鼠标拖拽划选识别器。
  ///
  /// Lazily instantiated mouse drag-select recognizer.
  PanGestureRecognizer? _mouseDragRecognizer;

  /// 上一次主键按下的局部坐标。
  ///
  /// Local position of the last primary pointer-down event.
  Offset? _lastPrimaryTapPosition;

  /// 连续点击超时重置定时器（兼容真实时钟与测试假时钟）。
  ///
  /// Reset timer expiring after [kDoubleTapTimeout] to clear consecutive tap state.
  Timer? _tapResetTimer;

  /// 连续主键点击计数。
  ///
  /// Consecutive primary tap count within [kDoubleTapTimeout] and [kDoubleTapTouchSlop].
  int _primaryTapCount = 0;

  /// 分发来自底层渲染代理的 `PointerDownEvent`，按需创建并注册对应手势识别器。
  ///
  /// Dispatches a [PointerDownEvent] to handle secondary clicks, double/triple taps, and lazily created long-press / mouse-drag recognizers.
  ///
  /// **参数 / Parameters:**
  /// - [event]: 原始指针按下事件 / Raw pointer-down event.
  void handlePointerDown(PointerDownEvent event) {
    if (!isMounted()) return;
    final bool isSecondary = (event.buttons & kSecondaryButton) != 0;

    if (isSecondary) {
      _resetTapCount();
      if (isActive()) {
        onTapInSelection(event.localPosition);
      } else {
        onActivate(event.localPosition);
      }
      return;
    }

    _handlePrimaryTapCount(event);

    final LongPressGestureRecognizer longPress = _longPressRecognizer ??=
        LongPressGestureRecognizer(debugOwner: debugOwner)
          ..onLongPressStart = (LongPressStartDetails details) {
            if (isMounted() && !isActive()) {
              onActivate(details.localPosition);
            }
          };
    longPress.addPointer(event);

    if (event.kind == PointerDeviceKind.mouse) {
      final PanGestureRecognizer mouseDrag = _mouseDragRecognizer ??=
          PanGestureRecognizer(
              debugOwner: debugOwner,
              supportedDevices: const <PointerDeviceKind>{PointerDeviceKind.mouse},
            )
            ..dragStartBehavior = DragStartBehavior.down
            ..onStart = onMouseDragStart
            ..onUpdate = onMouseDragUpdate
            ..onEnd = (DragEndDetails _) {
              onMouseDragEnd();
            }
            ..onCancel = onMouseDragEnd;
      mouseDrag.addPointer(event);
    }
  }

  /// 基于超时定时器与触摸距离阈值统计连续点击次数（单击不抢占竞技场，双击选词、三击选段）。
  ///
  /// Tracks consecutive primary taps using [kDoubleTapTimeout] and [kDoubleTapTouchSlop] without competing in the single-tap gesture arena.
  ///
  /// **参数 / Parameters:**
  /// - [event]: 主键按下事件 / Primary pointer-down event.
  void _handlePrimaryTapCount(PointerDownEvent event) {
    final Offset? prevPos = _lastPrimaryTapPosition;
    final bool isConsecutive =
        _tapResetTimer != null &&
        prevPos != null &&
        (event.localPosition - prevPos).distance <= kDoubleTapTouchSlop;

    _tapResetTimer?.cancel();
    _primaryTapCount = isConsecutive ? _primaryTapCount + 1 : 1;
    _lastPrimaryTapPosition = event.localPosition;
    _tapResetTimer = Timer(kDoubleTapTimeout, _resetTapCount);

    if (_primaryTapCount == 2) {
      onSelectWord(event.localPosition);
    } else if (_primaryTapCount >= 3) {
      _resetTapCount();
      onSelectParagraph(event.localPosition);
    } else if (_primaryTapCount == 1 && isActive()) {
      onTapInSelection(event.localPosition);
    }
  }

  /// 重置连续点击计数状态并取消超时定时器。
  ///
  /// Resets the multi-tap tracking state and cancels any pending timeout timer.
  void _resetTapCount() {
    _tapResetTimer?.cancel();
    _tapResetTimer = null;
    _primaryTapCount = 0;
    _lastPrimaryTapPosition = null;
  }

  /// 释放全部已创建的手势识别器。
  ///
  /// Disposes all allocated gesture recognizers.
  void dispose() {
    _resetTapCount();
    _longPressRecognizer?.dispose();
    _longPressRecognizer = null;
    _mouseDragRecognizer?.dispose();
    _mouseDragRecognizer = null;
  }
}
