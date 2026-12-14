import 'dart:math';

import 'package:flutter/widgets.dart';

/// 可选择富文本的惰性排版与安全几何计算引擎。
/// 在闲置态绝不创建底层 `TextPainter`；激活时按需创建并缓存布局，关闭后立即 `dispose` 释放原生排版内存，并全面防御未 layout 空指针与 UTF-16 代理对越界。
///
/// Lazy layout and safe geometry engine for `ChatSelectableText`.
/// Avoids allocating `TextPainter` while idle, creates and lays it out on demand when active, disposes it on deactivation, and guards against unlaid-out NPEs and UTF-16 surrogate-pair splits.
class SelectableTextLayoutEngine {
  /// 创建一个可选择文本排版引擎实例（初始处于未分配 `TextPainter` 的零开销状态）。
  ///
  /// Creates a [SelectableTextLayoutEngine] with no underlying [TextPainter] allocated initially.
  SelectableTextLayoutEngine();

  /// 当前配置的富文本根节点。
  ///
  /// Currently configured rich text [InlineSpan].
  InlineSpan _textSpan = const TextSpan(text: '');

  /// 文本对齐方式。
  ///
  /// Configured text alignment.
  TextAlign _textAlign = TextAlign.start;

  /// 文本排版方向。
  ///
  /// Configured text direction.
  TextDirection _textDirection = TextDirection.ltr;

  /// 可选最大行数限制。
  ///
  /// Optional maximum number of lines.
  int? _maxLines;

  /// 文本缩放器。
  ///
  /// Configured [TextScaler].
  TextScaler _textScaler = TextScaler.noScaling;

  /// 文本宽度计算基准。
  ///
  /// Configured [TextWidthBasis].
  TextWidthBasis _textWidthBasis = TextWidthBasis.parent;

  /// 可选行高行为。
  ///
  /// Optional [TextHeightBehavior].
  TextHeightBehavior? _textHeightBehavior;

  /// 可选支柱行高样式。
  ///
  /// Optional [StrutStyle].
  StrutStyle? _strutStyle;

  /// 可选区域设置。
  ///
  /// Optional [Locale].
  Locale? _locale;

  /// 惰性创建的底层 `TextPainter`。
  ///
  /// Lazily allocated [TextPainter].
  TextPainter? _textPainter;

  /// 缓存的纯文本表示。
  ///
  /// Cached plain-text representation.
  String? _cachedPlainText;

  /// 上一次成功布局使用的最大宽度。
  ///
  /// Last maximum width used for layout.
  double? _lastLayoutWidth;

  /// 当前底层 `TextPainter` 是否已完成有效布局。
  ///
  /// Whether the underlying [TextPainter] currently holds a valid layout.
  bool _hasValidLayout = false;

  /// 是否需要在下次布局时重建 `TextPainter`。
  ///
  /// Whether the [TextPainter] must be recreated before next layout.
  bool _needsRebuildPainter = true;

  /// 当前底层 `TextPainter` 是否已完成有效布局。
  ///
  /// Whether the underlying [TextPainter] is currently allocated and has a valid layout.
  bool get hasValidLayout => _textPainter != null && _hasValidLayout;

  /// 当前文本对应的纯文本字符串（惰性提取并缓存，保留 `WidgetSpan` 占位符以与 `TextPainter` 偏移一致）。
  ///
  /// Plain-text representation of the configured [InlineSpan] (lazily cached with `WidgetSpan` placeholders intact to match `TextPainter` offsets).
  String get plainText => _cachedPlainText ??= _textSpan.toPlainText(includeSemanticsLabels: false);

  /// 纯文本长度（UTF-16 码元数）。
  ///
  /// Length of [plainText] in UTF-16 code units.
  int get textLength => plainText.length;

  /// 更新排版配置；仅在配置发生实际变更时标记重排，且绝不在闲置态提前分配 `TextPainter`。
  ///
  /// Updates text configuration; marks layout dirty only when properties actually change, without eagerly allocating a [TextPainter].
  ///
  /// **参数 / Parameters:**
  /// - [textSpan]: 解析好默认样式的富文本节点 / Resolved [InlineSpan] with merged default style.
  /// - [textAlign]: 文本对齐方式 / Text alignment.
  /// - [textDirection]: 文本排版方向 / Text direction.
  /// - [maxLines]: 最大行数 / Optional maximum number of lines.
  /// - [textScaler]: 文本缩放器 / Text scaler.
  /// - [textWidthBasis]: 文本宽度计算基准 / Text width basis.
  /// - [textHeightBehavior]: 行高行为 / Optional text height behavior.
  /// - [strutStyle]: 支柱行高样式 / Optional strut style.
  /// - [locale]: 区域设置 / Optional locale.
  ///
  /// **返回值 / Returns:**
  /// - 配置是否发生了变化 / `true` if any layout-affecting property changed.
  bool updateConfiguration({
    required InlineSpan textSpan,
    required TextAlign textAlign,
    required TextDirection textDirection,
    required int? maxLines,
    required TextScaler textScaler,
    required TextWidthBasis textWidthBasis,
    required TextHeightBehavior? textHeightBehavior,
    required StrutStyle? strutStyle,
    required Locale? locale,
  }) {
    final bool spanChanged = _textSpan != textSpan;
    final bool layoutPropChanged =
        spanChanged ||
        _textAlign != textAlign ||
        _textDirection != textDirection ||
        _maxLines != maxLines ||
        _textScaler != textScaler ||
        _textWidthBasis != textWidthBasis ||
        _textHeightBehavior != textHeightBehavior ||
        _strutStyle != strutStyle ||
        _locale != locale;

    if (!layoutPropChanged) {
      return false;
    }

    _textSpan = textSpan;
    _textAlign = textAlign;
    _textDirection = textDirection;
    _maxLines = maxLines;
    _textScaler = textScaler;
    _textWidthBasis = textWidthBasis;
    _textHeightBehavior = textHeightBehavior;
    _strutStyle = strutStyle;
    _locale = locale;
    if (spanChanged) {
      _cachedPlainText = null;
    }
    _hasValidLayout = false;
    _needsRebuildPainter = true;
    return true;
  }

  /// 确保底层 `TextPainter` 已针对 [maxWidth] 完成有效布局。
  ///
  /// Ensures the underlying [TextPainter] is allocated and laid out for [maxWidth].
  ///
  /// **参数 / Parameters:**
  /// - [maxWidth]: 文本容器的最大可用宽度 / Maximum available layout width.
  ///
  /// **返回值 / Returns:**
  /// - 布局成功返回 `true`，宽度非法返回 `false` / `true` if layout is valid, otherwise `false`.
  bool ensureLayout(double maxWidth) {
    if (!maxWidth.isFinite || maxWidth < 0) {
      return false;
    }
    if (_textPainter == null || _needsRebuildPainter) {
      _textPainter?.dispose();
      _textPainter = TextPainter(
        text: _textSpan,
        textAlign: _textAlign,
        textDirection: _textDirection,
        maxLines: _maxLines,
        textScaler: _textScaler,
        textWidthBasis: _textWidthBasis,
        textHeightBehavior: _textHeightBehavior,
        strutStyle: _strutStyle,
        locale: _locale,
      );
      _needsRebuildPainter = false;
      _hasValidLayout = false;
      _lastLayoutWidth = null;
    }
    if (!_hasValidLayout || _lastLayoutWidth != maxWidth) {
      _textPainter!.layout(maxWidth: maxWidth);
      _lastLayoutWidth = maxWidth;
      _hasValidLayout = true;
    }
    return true;
  }

  /// 释放底层 `TextPainter` 占用的原生排版内存（在退出激活态或销毁时调用）。
  ///
  /// Disposes the underlying [TextPainter] to reclaim native typography memory when idle or disposed.
  void releasePainter() {
    _textPainter?.dispose();
    _textPainter = null;
    _hasValidLayout = false;
    _lastLayoutWidth = null;
    _needsRebuildPainter = true;
  }

  /// 销毁引擎并释放全部资源。
  ///
  /// Disposes this engine and releases all native resources.
  void dispose() {
    releasePainter();
    _cachedPlainText = null;
  }

  /// 获取当前估算行高；未布局时安全返回 `16.0`。
  ///
  /// Returns the preferred line height, safely falling back to `16.0` when unlaid out.
  double get preferredLineHeight => hasValidLayout ? _textPainter!.preferredLineHeight : 16.0;

  /// 将偏移量安全钳制到 `[0, textLength]` 并自动避开 UTF-16 代理对中间位置。
  ///
  /// Clamps [offset] into `[0, textLength]` and aligns away from the middle of a UTF-16 surrogate pair.
  ///
  /// **参数 / Parameters:**
  /// - [offset]: 原始字符偏移 / Raw UTF-16 code unit offset.
  /// - [expandForward]: 若落在代理对中间，是否向后对齐到完整字符结尾 / Whether to align forward to the end of a split surrogate pair.
  ///
  /// **返回值 / Returns:**
  /// - 安全且对齐代理对边界的偏移量 / Clamped and surrogate-aligned offset.
  int clampOffset(int offset, {bool expandForward = false}) {
    final String text = plainText;
    final int length = text.length;
    if (length == 0) return 0;
    int clamped = offset.clamp(0, length);
    if (clamped > 0 && clamped < length) {
      final int prev = text.codeUnitAt(clamped - 1);
      final int curr = text.codeUnitAt(clamped);
      if (_isHighSurrogate(prev) && _isLowSurrogate(curr)) {
        clamped = expandForward ? clamped + 1 : clamped - 1;
      }
    }
    return clamped;
  }

  /// 将 [selection] 安全钳制并规范化（保证 `0 <= start <= end <= textLength` 且不截断 Emoji 代理对）。
  ///
  /// Clamps and normalizes [selection] to valid UTF-16 surrogate boundaries within `[0, textLength]`.
  ///
  /// **参数 / Parameters:**
  /// - [selection]: 原始选区 / Raw text selection.
  ///
  /// **返回值 / Returns:**
  /// - 安全规范化后的选区 / Clamped and surrogate-safe [TextSelection].
  TextSelection clampSelection(TextSelection selection) {
    if (selection.baseOffset < 0 || selection.extentOffset < 0 || textLength == 0) {
      return const TextSelection.collapsed(offset: -1);
    }
    final int rawStart = min(selection.baseOffset, selection.extentOffset);
    final int rawEnd = max(selection.baseOffset, selection.extentOffset);
    final int start = clampOffset(rawStart, expandForward: false);
    final int end = clampOffset(rawEnd, expandForward: true);
    if (start >= end) {
      return TextSelection.collapsed(offset: start);
    }
    return TextSelection(baseOffset: start, extentOffset: end);
  }

  /// 安全提取 [selection] 对应的纯文本子串（绝不抛出 `RangeError` 或截断 Emoji）。
  ///
  /// Safely extracts the selected plain-text substring without throwing `RangeError` or splitting UTF-16 surrogate pairs.
  ///
  /// **参数 / Parameters:**
  /// - [selection]: 当前选区 / Active text selection.
  ///
  /// **返回值 / Returns:**
  /// - 选中的纯文本，选区无效或折叠时返回空字符串 / Selected plain text, or an empty string if invalid/collapsed.
  String extractText(TextSelection selection) {
    final TextSelection safe = clampSelection(selection);
    if (safe.isCollapsed || safe.start < 0 || safe.end > plainText.length) {
      return '';
    }
    return plainText.substring(safe.start, safe.end);
  }

  /// 根据局部坐标查询对应的文本位置；未布局时安全返回偏移 0。
  ///
  /// Resolves the [TextPosition] for [localOffset], safely returning offset 0 when unlaid out.
  ///
  /// **参数 / Parameters:**
  /// - [localOffset]: 相对文本左上角的局部坐标 / Local offset relative to the text box origin.
  ///
  /// **返回值 / Returns:**
  /// - 对应的 [TextPosition] / Resolved [TextPosition].
  TextPosition getPositionForOffset(Offset localOffset) {
    if (!hasValidLayout) return const TextPosition(offset: 0);
    final TextPosition pos = _textPainter!.getPositionForOffset(localOffset);
    return TextPosition(offset: clampOffset(pos.offset), affinity: pos.affinity);
  }

  /// 获取指定文本位置的光标左上角偏移；未布局时安全返回 [Offset.zero]。
  ///
  /// Computes the caret offset for [position], safely returning [Offset.zero] when unlaid out.
  ///
  /// **参数 / Parameters:**
  /// - [position]: 目标文本位置 / Target [TextPosition].
  ///
  /// **返回值 / Returns:**
  /// - 光标局部偏移 / Caret local [Offset].
  Offset getOffsetForCaret(TextPosition position) {
    if (!hasValidLayout) return Offset.zero;
    final int safeOffset = clampOffset(position.offset);
    return _textPainter!.getOffsetForCaret(
      TextPosition(offset: safeOffset, affinity: position.affinity),
      Rect.zero,
    );
  }

  /// 获取选区对应的所有文本高亮矩形列表；未布局或选区折叠时安全返回空列表。
  ///
  /// Returns all [TextBox] rectangles covering [selection], safely returning an empty list when unlaid out or collapsed.
  ///
  /// **参数 / Parameters:**
  /// - [selection]: 当前文本选区 / Active text selection.
  ///
  /// **返回值 / Returns:**
  /// - 选区高亮矩形列表 / List of [TextBox] rectangles.
  List<TextBox> getBoxesForSelection(TextSelection selection) {
    if (!hasValidLayout) return const <TextBox>[];
    final TextSelection safe = clampSelection(selection);
    if (safe.isCollapsed || safe.start < 0) return const <TextBox>[];
    return _textPainter!.getBoxesForSelection(safe);
  }

  /// 计算 [position] 所在词语的安全选区范围。
  ///
  /// Computes the word selection containing [position].
  ///
  /// **参数 / Parameters:**
  /// - [position]: 目标文本位置 / Target [TextPosition].
  ///
  /// **返回值 / Returns:**
  /// - 对应词语的 [TextSelection] / Word [TextSelection].
  TextSelection selectWordAt(TextPosition position) {
    if (!hasValidLayout || textLength == 0) {
      return const TextSelection.collapsed(offset: -1);
    }
    final TextPosition safePos = TextPosition(
      offset: clampOffset(position.offset),
      affinity: position.affinity,
    );
    final TextRange word = _textPainter!.getWordBoundary(safePos);
    if (word.start == word.end) {
      return TextSelection.collapsed(offset: safePos.offset);
    }
    return clampSelection(TextSelection(baseOffset: word.start, extentOffset: word.end));
  }

  /// 以换行符为界计算 [position] 所在完整段落的安全选区范围。
  ///
  /// Computes the newline-delimited paragraph selection containing [position].
  ///
  /// **参数 / Parameters:**
  /// - [position]: 目标文本位置 / Target [TextPosition].
  ///
  /// **返回值 / Returns:**
  /// - 对应段落的 [TextSelection] / Paragraph [TextSelection].
  TextSelection selectParagraphAt(TextPosition position) {
    final String text = plainText;
    if (text.isEmpty) return const TextSelection.collapsed(offset: -1);
    final int offset = clampOffset(position.offset);
    final int start = offset > 0 ? text.lastIndexOf('\n', offset - 1) + 1 : 0;
    int end = text.indexOf('\n', offset);
    if (end == -1) end = text.length;
    if (start >= end) return TextSelection.collapsed(offset: offset);
    return clampSelection(TextSelection(baseOffset: start, extentOffset: end));
  }

  /// 计算覆盖全部纯文本的安全选区。
  ///
  /// Computes a selection covering the entire text content.
  ///
  /// **返回值 / Returns:**
  /// - 全选 [TextSelection]（空文本时返回折叠选区） / Full-text [TextSelection], or collapsed when empty.
  TextSelection selectAllRange() {
    if (textLength == 0) return const TextSelection.collapsed(offset: -1);
    return TextSelection(baseOffset: 0, extentOffset: textLength);
  }

  /// 查找局部坐标命中的底层 [InlineSpan]（用于富文本链接检测）。
  ///
  /// Finds the [InlineSpan] at [localOffset] for rich-text link hit detection.
  ///
  /// **参数 / Parameters:**
  /// - [localOffset]: 局部坐标 / Local offset within the text box.
  ///
  /// **返回值 / Returns:**
  /// - 命中的 [InlineSpan] 或 `null` / Matched [InlineSpan] or `null`.
  InlineSpan? getSpanForOffset(Offset localOffset) {
    if (!hasValidLayout) return null;
    final TextPosition position = getPositionForOffset(localOffset);
    return _textSpan.getSpanForPosition(position);
  }

  /// 判断 [codeUnit] 是否属于 UTF-16 高代理项范围。
  ///
  /// Returns `true` if [codeUnit] is a UTF-16 high surrogate.
  ///
  /// **参数 / Parameters:**
  /// - [codeUnit]: UTF-16 码元值 / UTF-16 code unit.
  ///
  /// **返回值 / Returns:**
  /// - 是否为高代理项 / Whether it is a high surrogate.
  static bool _isHighSurrogate(int codeUnit) => codeUnit >= 0xD800 && codeUnit <= 0xDBFF;

  /// 判断 [codeUnit] 是否属于 UTF-16 低代理项范围。
  ///
  /// Returns `true` if [codeUnit] is a UTF-16 low surrogate.
  ///
  /// **参数 / Parameters:**
  /// - [codeUnit]: UTF-16 码元值 / UTF-16 code unit.
  ///
  /// **返回值 / Returns:**
  /// - 是否为低代理项 / Whether it is a low surrogate.
  static bool _isLowSurrogate(int codeUnit) => codeUnit >= 0xDC00 && codeUnit <= 0xDFFF;
}
