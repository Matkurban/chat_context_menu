import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// 仅负责绘制带锚点镂空遮罩（及可选背景毛玻璃模糊）的底层渲染对象，不参与命中测试。
///
/// Paint-only [RenderBox] rendering the even-odd cutout modal barrier scrim and optional backdrop blur without participating in hit-testing.
class RenderHoleBarrierPainter extends RenderBox {
  /// 创建一个镂空遮罩绘制渲染对象。
  ///
  /// Creates a [RenderHoleBarrierPainter].
  ///
  /// **参数 / Parameters:**
  /// - [viewport]: 视口局部矩形 / Viewport-local bounds rectangle.
  /// - [holeShape]: 锚点镂空圆角矩形 / Cutout [RRect] excluded from the barrier.
  /// - [color]: 当前动画帧的遮罩颜色 / Current animated scrim color.
  /// - [blurSigma]: 当前动画帧的背景模糊半径（`<= 0` 时不模糊） / Current animated backdrop blur sigma (`<= 0` disables blur).
  RenderHoleBarrierPainter({
    required this._viewport,
    required this._holeShape,
    required this._color,
    this._blurSigma = 0.0,
  });

  Rect _viewport;
  RRect _holeShape;
  Color _color;
  double _blurSigma;

  final LayerHandle<ClipPathLayer> _clipPathLayer = LayerHandle<ClipPathLayer>();
  final LayerHandle<BackdropFilterLayer> _backdropFilterLayer = LayerHandle<BackdropFilterLayer>();

  /// 视口局部矩形。
  ///
  /// Viewport-local rectangle.
  Rect get viewport => _viewport;

  set viewport(Rect value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsPaint();
  }

  /// 锚点镂空形状。
  ///
  /// Anchor cutout rounded rectangle.
  RRect get holeShape => _holeShape;

  set holeShape(RRect value) {
    if (value == _holeShape) return;
    _holeShape = value;
    markNeedsPaint();
  }

  /// 遮罩叠加颜色。
  ///
  /// Barrier overlay color.
  Color get color => _color;

  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  /// 遮罩背景模糊半径。
  ///
  /// Barrier backdrop blur sigma.
  double get blurSigma => _blurSigma;

  set blurSigma(double value) {
    if (value == _blurSigma) return;
    final bool compositingChanged = (_blurSigma > 0) != (value > 0);
    _blurSigma = value;
    if (compositingChanged) {
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  bool get alwaysNeedsCompositing => _blurSigma > 0;

  @override
  double computeMinIntrinsicWidth(double height) => _viewport.width;

  @override
  double computeMaxIntrinsicWidth(double height) => _viewport.width;

  @override
  double computeMinIntrinsicHeight(double width) => _viewport.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _viewport.height;

  @override
  void performResize() {
    size = constraints.biggest;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final Rect background = Offset.zero & size;
    if (_blurSigma > 0.01) {
      final Path clipPath = Path()
        ..addRect(background)
        ..addRRect(_holeShape)
        ..fillType = PathFillType.evenOdd;
      _clipPathLayer.layer = context.pushClipPath(needsCompositing, offset, background, clipPath, (
        PaintingContext innerContext,
        Offset innerOffset,
      ) {
        final BackdropFilterLayer blurLayer = (_backdropFilterLayer.layer ?? BackdropFilterLayer())
          ..filter = ui.ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma);
        _backdropFilterLayer.layer = blurLayer;
        innerContext.pushLayer(blurLayer, (PaintingContext blurContext, Offset blurOffset) {
          if (_color.a > 0) {
            blurContext.canvas.drawRect(background.shift(blurOffset), Paint()..color = _color);
          }
        }, innerOffset);
      }, oldLayer: _clipPathLayer.layer);
      return;
    }

    _clipPathLayer.layer = null;
    _backdropFilterLayer.layer = null;

    if (_color.a == 0) return;
    final Path path = Path()
      ..addRect(background.shift(offset))
      ..addRRect(_holeShape.shift(offset))
      ..fillType = PathFillType.evenOdd;
    context.canvas.drawPath(path, Paint()..color = _color);
  }

  @override
  void dispose() {
    _clipPathLayer.layer = null;
    _backdropFilterLayer.layer = null;
    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Rect>('viewport', _viewport));
    properties.add(DiagnosticsProperty<RRect>('holeShape', _holeShape));
    properties.add(ColorProperty('color', _color));
    properties.add(DoubleProperty('blurSigma', _blurSigma));
  }
}
