import 'package:chat_context_menu/src/selectable/selectable_text_layout_engine.dart';
import 'package:flutter/widgets.dart';

/// 文本选区高亮背景绘制器（安全检查引擎布局状态，避免未 layout 空指针）。
///
/// [CustomPainter] rendering selection highlight rectangles while safely guarding against unlaid-out text engines.
class SelectionHighlightPainter extends CustomPainter {
  /// 创建一个选区高亮绘制器。
  ///
  /// Creates a [SelectionHighlightPainter].
  ///
  /// **参数 / Parameters:**
  /// - [engine]: 文本排版引擎 / The [SelectableTextLayoutEngine] providing selection geometry.
  /// - [selection]: 当前文本选区 / Active [TextSelection].
  /// - [selectionColor]: 高亮填充色 / Highlight fill [Color].
  SelectionHighlightPainter({
    required this.engine,
    required this.selection,
    required this.selectionColor,
  });

  /// 文本排版引擎。
  ///
  /// Text layout engine.
  final SelectableTextLayoutEngine engine;

  /// 当前选区。
  ///
  /// Active text selection.
  final TextSelection selection;

  /// 高亮填充颜色。
  ///
  /// Selection highlight color.
  final Color selectionColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (selection.isCollapsed || selection.start < 0) return;
    if (!engine.hasValidLayout) {
      engine.ensureLayout(size.width);
    }
    final List<TextBox> boxes = engine.getBoxesForSelection(selection);
    if (boxes.isEmpty) return;
    final Paint paint = Paint()..color = selectionColor;
    for (final TextBox box in boxes) {
      canvas.drawRect(Rect.fromLTRB(box.left, box.top, box.right, box.bottom), paint);
    }
  }

  @override
  bool shouldRepaint(covariant SelectionHighlightPainter oldDelegate) {
    return oldDelegate.selection != selection ||
        oldDelegate.selectionColor != selectionColor ||
        !identical(oldDelegate.engine, engine);
  }
}
