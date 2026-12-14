import 'package:chat_context_menu/src/models/chat_context_menu_trigger_config.dart';
import 'package:flutter/gestures.dart';

/// `ChatContextMenu` 的按需手势识别器懒加载分发器：闲置时保持全 `null` 零分配，仅在指针真正按下时按配置创建对应识别器。
///
/// Lazy on-demand gesture recognizer dispatcher for `ChatContextMenu`: allocates zero recognizers while idle and instantiates only enabled recognizers upon pointer down.
class MenuLazyGestureDispatcher {
  /// 创建一个按需手势识别器分发器。
  ///
  /// Creates a [MenuLazyGestureDispatcher].
  ///
  /// **参数 / Parameters:**
  /// - [debugOwner]: 识别器调试归属对象 / Debug owner for instantiated recognizers.
  /// - [onTrigger]: 任一触发手势识别成功后的回调，参数为全局触发坐标 / Callback invoked with the global trigger position when a gesture fires.
  MenuLazyGestureDispatcher({required this.debugOwner, required this.onTrigger});

  /// 识别器调试归属对象。
  ///
  /// Debug owner attached to lazily created gesture recognizers.
  final Object debugOwner;

  /// 手势触发成功后的打开菜单回调。
  ///
  /// Callback invoked when a configured trigger gesture succeeds.
  final void Function(Offset? pointerGlobalPosition) onTrigger;

  /// 最近一次指针按下的全局坐标。
  ///
  /// Most recent global pointer-down position.
  Offset? lastPointerDown;

  /// 懒加载的长按手势识别器。
  ///
  /// Lazily instantiated long-press gesture recognizer.
  LongPressGestureRecognizer? _longPressRecognizer;

  /// 懒加载的右键点击手势识别器。
  ///
  /// Lazily instantiated secondary-tap gesture recognizer.
  TapGestureRecognizer? _secondaryTapRecognizer;

  /// 懒加载的单击手势识别器。
  ///
  /// Lazily instantiated primary-tap gesture recognizer.
  TapGestureRecognizer? _primaryTapRecognizer;

  /// 懒加载的双击手势识别器。
  ///
  /// Lazily instantiated double-tap gesture recognizer.
  DoubleTapGestureRecognizer? _doubleTapRecognizer;

  /// 分发来自底层渲染对象的 `PointerDownEvent`，按需创建并注册启用的识别器。
  ///
  /// Dispatches a [PointerDownEvent] from the trigger render box, lazily allocating and feeding enabled recognizers.
  ///
  /// **参数 / Parameters:**
  /// - [event]: 原始指针按下事件 / Raw pointer-down event.
  /// - [config]: 当前触发配置 / Active trigger configuration.
  void handlePointerDown(PointerDownEvent event, ChatContextMenuTriggerConfig config) {
    lastPointerDown = event.position;
    if (!config.hasAnyGestureTrigger) return;

    final bool isSecondaryButton = (event.buttons & kSecondaryButton) != 0;
    if (isSecondaryButton) {
      if (config.enableSecondaryTap) {
        final TapGestureRecognizer recognizer = _secondaryTapRecognizer ??=
            TapGestureRecognizer(debugOwner: debugOwner)
              ..onSecondaryTapUp = (TapUpDetails details) {
                onTrigger(details.globalPosition);
              };
        recognizer.addPointer(event);
      }
      return;
    }

    final bool isPrimaryOrTouch = (event.buttons & kPrimaryButton) != 0 || event.buttons == 0;
    if (!isPrimaryOrTouch) return;

    if (config.enableLongPress) {
      final LongPressGestureRecognizer recognizer = _longPressRecognizer ??=
          LongPressGestureRecognizer(debugOwner: debugOwner)
            ..onLongPressStart = (LongPressStartDetails details) {
              onTrigger(details.globalPosition);
            };
      recognizer.addPointer(event);
    }

    if (config.enableTap) {
      final TapGestureRecognizer recognizer = _primaryTapRecognizer ??=
          TapGestureRecognizer(debugOwner: debugOwner)
            ..onTapUp = (TapUpDetails details) {
              onTrigger(details.globalPosition);
            };
      recognizer.addPointer(event);
    }

    if (config.enableDoubleTap) {
      final DoubleTapGestureRecognizer recognizer = _doubleTapRecognizer ??=
          DoubleTapGestureRecognizer(debugOwner: debugOwner)
            ..onDoubleTapDown = (TapDownDetails details) {
              lastPointerDown = details.globalPosition;
            }
            ..onDoubleTap = () {
              onTrigger(lastPointerDown);
            };
      recognizer.addPointer(event);
    }
  }

  /// 释放已在新配置中被禁用的手势识别器。
  ///
  /// Disposes recognizers that are disabled under [config].
  ///
  /// **参数 / Parameters:**
  /// - [config]: 最新的触发配置 / Updated trigger configuration.
  void syncConfig(ChatContextMenuTriggerConfig config) {
    if (!config.enableLongPress) {
      _longPressRecognizer?.dispose();
      _longPressRecognizer = null;
    }
    if (!config.enableSecondaryTap) {
      _secondaryTapRecognizer?.dispose();
      _secondaryTapRecognizer = null;
    }
    if (!config.enableTap) {
      _primaryTapRecognizer?.dispose();
      _primaryTapRecognizer = null;
    }
    if (!config.enableDoubleTap) {
      _doubleTapRecognizer?.dispose();
      _doubleTapRecognizer = null;
    }
  }

  /// 释放所有已创建的手势识别器并清空指针记录。
  ///
  /// Disposes all allocated gesture recognizers and clears cached pointer coordinates.
  void dispose() {
    _longPressRecognizer?.dispose();
    _longPressRecognizer = null;
    _secondaryTapRecognizer?.dispose();
    _secondaryTapRecognizer = null;
    _primaryTapRecognizer?.dispose();
    _primaryTapRecognizer = null;
    _doubleTapRecognizer?.dispose();
    _doubleTapRecognizer = null;
    lastPointerDown = null;
  }
}
