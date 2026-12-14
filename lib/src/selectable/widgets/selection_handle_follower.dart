import 'package:chat_context_menu/src/selectable/widgets/selection_handle_widget.dart';
import 'package:flutter/widgets.dart';

/// 跟随文本 `LayerLink` 定位并响应拖拽手势的选区手柄浮层组件。
///
/// Overlay follower widget tracking the text `LayerLink` and handling drag gestures for a selection handle.
class SelectionHandleFollower extends StatelessWidget {
  /// 创建一个选区手柄跟随组件。
  ///
  /// Creates a [SelectionHandleFollower].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [layerLink]: 绑定到激活态文本的 [LayerLink] / The [LayerLink] attached to the active text widget.
  /// - [caretOffset]: 对应选区端点的局部光标偏移 / Local caret offset for this selection endpoint.
  /// - [lineHeight]: 文本行高 / Text line height.
  /// - [handleSize]: 手柄宽度 / Handle width in logical pixels.
  /// - [handleColor]: 手柄填充色 / Handle color.
  /// - [isBase]: 是否为起点手柄 / Whether this is the base (start) handle.
  /// - [onDragStart]: 开始拖拽手柄时的回调 / Callback invoked when dragging starts.
  /// - [onDragUpdate]: 拖拽手柄移动时的全局坐标回调 / Callback invoked with the global position during dragging.
  /// - [onDragEnd]: 结束或取消拖拽手柄时的回调 / Callback invoked when dragging ends or cancels.
  const SelectionHandleFollower({
    super.key,
    required this.layerLink,
    required this.caretOffset,
    required this.lineHeight,
    required this.handleSize,
    required this.handleColor,
    required this.isBase,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  /// 文本图层链接。
  ///
  /// Layer link attached to the active text.
  final LayerLink layerLink;

  /// 光标局部偏移。
  ///
  /// Local caret offset.
  final Offset caretOffset;

  /// 文本行高。
  ///
  /// Text line height.
  final double lineHeight;

  /// 手柄宽度。
  ///
  /// Handle width.
  final double handleSize;

  /// 手柄颜色。
  ///
  /// Handle color.
  final Color handleColor;

  /// 是否为起点手柄。
  ///
  /// Whether this is the base handle.
  final bool isBase;

  /// 开始拖拽回调。
  ///
  /// Drag start callback.
  final VoidCallback onDragStart;

  /// 拖拽更新回调。
  ///
  /// Drag update callback with global pointer position.
  final ValueChanged<Offset> onDragUpdate;

  /// 拖拽结束回调。
  ///
  /// Drag end/cancel callback.
  final VoidCallback onDragEnd;

  /// 扩大移动端手指触摸命中区域的四周内边距 / Extra padding expanding the touch hit area around the handle.
  static const double _touchPadding = 8.0;

  @override
  Widget build(BuildContext context) {
    final double handleX = caretOffset.dx - handleSize / 2;
    final double handleY = caretOffset.dy;

    return CompositedTransformFollower(
      link: layerLink,
      showWhenUnlinked: false,
      offset: Offset(handleX - _touchPadding, handleY - _touchPadding),
      child: Align(
        alignment: Alignment.topLeft,
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: Semantics(
          label: isBase ? 'Selection start handle' : 'Selection end handle',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (_) => onDragStart(),
            onPanUpdate: (DragUpdateDetails details) => onDragUpdate(details.globalPosition),
            onPanEnd: (_) => onDragEnd(),
            onPanCancel: onDragEnd,
            child: Padding(
              padding: const EdgeInsets.all(_touchPadding),
              child: SelectionHandleWidget(
                color: handleColor,
                size: handleSize,
                lineHeight: lineHeight,
                isBase: isBase,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
