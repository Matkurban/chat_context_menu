import 'dart:ui' as ui;

import 'package:chat_context_menu/src/layout/hole_cutout_calculator.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// 仅负责绘制遮罩颜色、可选恒定半径背景毛玻璃与缩放同步锚点镂空洞的底层渲染对象（不参与命中测试）。
///
/// Paint-only [RenderBox] directly listening to color and anchor-scale animations to render a
/// steady-state cutout modal barrier with optional constant-sigma backdrop blur.
class RenderHoleBarrierPainter extends RenderBox {
  /// 创建一个遮罩绘制渲染对象。
  ///
  /// Creates a [RenderHoleBarrierPainter].
  ///
  /// **参数 / Parameters:**
  /// - [colorAnimation]: 驱动遮罩透明度的颜色动画 / Animated barrier scrim color.
  /// - [progressAnimation]: 可选的路由进度动画，用于零帧及退场尾帧抑制模糊图层 / Optional route progress animation suppressing blur at progress `0.0`.
  /// - [blurSigma]: 恒定目标背景模糊半径（`<= 0` 关闭模糊） / Constant backdrop blur sigma (`<= 0` disables blur).
  /// - [baseAnchorRectLogical]: 宿主 Overlay 坐标系中的原始未缩放锚点矩形（非镂空模式传 [Rect.zero]） / Unscaled base anchor rectangle (`Rect.zero` when cutout is disabled).
  /// - [barrierAnchorPadding]: 镂空洞相对缩放后锚点的四边外扩留白 / Outward padding around the scaled anchor rect.
  /// - [anchorBorderRadius]: 可选锚点镂空圆角 / Optional corner radii for the anchor cutout.
  /// - [anchorScaleAnimation]: 可选锚点缩放同步动画 / Optional synchronized anchor scale animation.
  /// - [suppressHoleListenable]: 可选动态抑制镂空洞的监听源 / Optional listenable suppressing the cutout hole.
  /// - [textDirection]: 文本方向，用于解析圆角 / Text direction used to resolve border radii.
  RenderHoleBarrierPainter({
    required this._colorAnimation,
    this._progressAnimation,
    this._blurSigma = 0.0,
    required this._baseAnchorRectLogical,
    this._barrierAnchorPadding = EdgeInsets.zero,
    this._anchorBorderRadius,
    this._anchorScaleAnimation,
    this._suppressHoleListenable,
    this._textDirection = TextDirection.ltr,
  });

  /// 遮罩颜色动画备份字段 / Backing field for [colorAnimation].
  Animation<Color?> _colorAnimation;

  /// 路由进度动画备份字段 / Backing field for [progressAnimation].
  Animation<double>? _progressAnimation;

  /// 恒定背景模糊半径备份字段 / Backing field for [blurSigma].
  double _blurSigma;

  /// 原始未缩放锚点矩形备份字段 / Backing field for [baseAnchorRectLogical].
  Rect _baseAnchorRectLogical;

  /// 镂空洞外扩留白备份字段 / Backing field for [barrierAnchorPadding].
  EdgeInsets _barrierAnchorPadding;

  /// 锚点圆角备份字段 / Backing field for [anchorBorderRadius].
  BorderRadius? _anchorBorderRadius;

  /// 锚点缩放动画备份字段 / Backing field for [anchorScaleAnimation].
  Animation<double>? _anchorScaleAnimation;

  /// 动态抑制镂空洞监听源备份字段 / Backing field for [suppressHoleListenable].
  ValueListenable<bool>? _suppressHoleListenable;

  /// 文本方向备份字段 / Backing field for [textDirection].
  TextDirection _textDirection;

  /// 缓存的恒定半径模糊滤镜（整个路由生命周期仅分配一次） / Cached blur filter allocated once per sigma.
  ui.ImageFilter? _cachedBlurFilter;

  /// 缓存的 `evenOdd` 镂空裁剪路径 / Cached `evenOdd` cutout clip path.
  Path? _cachedClipPath;

  /// 与 [_cachedClipPath] 对应的容器尺寸 / Layout size associated with [_cachedClipPath].
  Size? _cachedPathSize;

  /// 与 [_cachedClipPath] 对应的镂空圆角矩形 / Cutout shape associated with [_cachedClipPath].
  RRect? _cachedPathHoleShape;

  /// 无镂空洞全屏模糊时使用的矩形裁剪图层句柄 / Layer handle for full-screen blur clip rect.
  final LayerHandle<ClipRectLayer> _clipRectLayer = LayerHandle<ClipRectLayer>();

  /// 带锚点镂空洞模糊时使用的路径裁剪图层句柄 / Layer handle for even-odd cutout clip path.
  final LayerHandle<ClipPathLayer> _clipPathLayer = LayerHandle<ClipPathLayer>();

  /// 背景毛玻璃合成图层句柄 / Layer handle for the backdrop blur filter.
  final LayerHandle<BackdropFilterLayer> _backdropFilterLayer = LayerHandle<BackdropFilterLayer>();

  /// 遮罩颜色动画 / Barrier scrim color animation.
  Animation<Color?> get colorAnimation => _colorAnimation;

  /// 更新遮罩颜色动画并在附加态同步监听 / Updates [colorAnimation] and syncs listeners while attached.
  set colorAnimation(Animation<Color?> value) {
    if (identical(value, _colorAnimation)) return;
    if (attached) _colorAnimation.removeListener(_handleAnimationTick);
    _colorAnimation = value;
    if (attached) _colorAnimation.addListener(_handleAnimationTick);
    markNeedsPaint();
  }

  /// 可选的路由进度动画 / Optional route progress animation.
  Animation<double>? get progressAnimation => _progressAnimation;

  /// 更新路由进度动画并在附加态同步监听 / Updates [progressAnimation] and syncs listeners while attached.
  set progressAnimation(Animation<double>? value) {
    if (identical(value, _progressAnimation)) return;
    if (attached) _progressAnimation?.removeListener(_handleAnimationTick);
    _progressAnimation = value;
    if (attached) _progressAnimation?.addListener(_handleAnimationTick);
    markNeedsPaint();
  }

  /// 恒定背景模糊半径 / Constant backdrop blur sigma.
  double get blurSigma => _blurSigma;

  /// 更新背景模糊半径并按唯一阈值 `> 0.0` 同步合成位 / Updates [blurSigma] and compositing bits consistently.
  set blurSigma(double value) {
    if (value == _blurSigma) return;
    final bool compositingChanged = (_blurSigma > 0.0) != (value > 0.0);
    _blurSigma = value;
    _cachedBlurFilter = null;
    if (compositingChanged) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  /// 原始未缩放锚点矩形 / Unscaled base anchor rectangle.
  Rect get baseAnchorRectLogical => _baseAnchorRectLogical;

  /// 更新原始未缩放锚点矩形并触发重绘 / Updates [baseAnchorRectLogical] and schedules repaint.
  set baseAnchorRectLogical(Rect value) {
    if (value == _baseAnchorRectLogical) return;
    _baseAnchorRectLogical = value;
    markNeedsPaint();
  }

  /// 镂空洞外扩留白 / Outward cutout inflation padding.
  EdgeInsets get barrierAnchorPadding => _barrierAnchorPadding;

  /// 更新镂空洞外扩留白并触发重绘 / Updates [barrierAnchorPadding] and schedules repaint.
  set barrierAnchorPadding(EdgeInsets value) {
    if (value == _barrierAnchorPadding) return;
    _barrierAnchorPadding = value;
    markNeedsPaint();
  }

  /// 锚点镂空圆角 / Optional anchor cutout border radius.
  BorderRadius? get anchorBorderRadius => _anchorBorderRadius;

  /// 更新锚点镂空圆角并触发重绘 / Updates [anchorBorderRadius] and schedules repaint.
  set anchorBorderRadius(BorderRadius? value) {
    if (value == _anchorBorderRadius) return;
    _anchorBorderRadius = value;
    markNeedsPaint();
  }

  /// 可选锚点缩放同步动画 / Optional synchronized anchor scale animation.
  Animation<double>? get anchorScaleAnimation => _anchorScaleAnimation;

  /// 更新锚点缩放同步动画并在附加态同步监听 / Updates [anchorScaleAnimation] and syncs listeners.
  set anchorScaleAnimation(Animation<double>? value) {
    if (identical(value, _anchorScaleAnimation)) return;
    if (attached) _anchorScaleAnimation?.removeListener(_handleAnimationTick);
    _anchorScaleAnimation = value;
    if (attached) _anchorScaleAnimation?.addListener(_handleAnimationTick);
    markNeedsPaint();
  }

  /// 可选动态抑制镂空洞的监听源 / Optional listenable suppressing the cutout hole.
  ValueListenable<bool>? get suppressHoleListenable => _suppressHoleListenable;

  /// 更新镂空抑制监听源并在附加态同步监听 / Updates [suppressHoleListenable] and syncs listeners.
  set suppressHoleListenable(ValueListenable<bool>? value) {
    if (identical(value, _suppressHoleListenable)) return;
    if (attached) _suppressHoleListenable?.removeListener(_handleAnimationTick);
    _suppressHoleListenable = value;
    if (attached) _suppressHoleListenable?.addListener(_handleAnimationTick);
    markNeedsPaint();
  }

  /// 文本方向 / Text direction used to resolve border radii.
  TextDirection get textDirection => _textDirection;

  /// 更新文本方向并触发重绘 / Updates [textDirection] and schedules repaint.
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// 响应颜色、进度或缩放动画帧更新，仅触发重绘不触发布局 / Repaints on animation tick without relayout.
  void _handleAnimationTick() {
    markNeedsPaint();
  }

  /// 计算当前帧的锚点镂空圆角矩形；无镂空洞或动态抑制时返回 [RRect.zero]。
  ///
  /// Computes the active cutout [RRect] for [background], returning [RRect.zero] when disabled or suppressed.
  ///
  /// **参数 / Parameters:**
  /// - [background]: 当前渲染区域矩形 / Local bounds rectangle (`Offset.zero & size`).
  ///
  /// **返回值 / Returns:**
  /// - 当前帧的镂空形状 / Active cutout [RRect].
  RRect _resolveHoleShape(Rect background) {
    if (_baseAnchorRectLogical == Rect.zero || (_suppressHoleListenable?.value ?? false)) {
      return RRect.zero;
    }
    final double scale = _anchorScaleAnimation?.value ?? 1.0;
    final Rect scaledBase = HoleCutoutCalculator.scaleRectFromCenter(
      rect: _baseAnchorRectLogical,
      scale: scale,
    );
    final Rect holeRect = HoleCutoutCalculator.inflateRect(
      scaledBase,
      _barrierAnchorPadding,
    ).intersect(background);
    final BorderRadius? scaledRadius = _anchorBorderRadius == null
        ? null
        : _anchorBorderRadius! * scale;
    return HoleCutoutCalculator.anchoredHoleShape(
      holeLocalIntersectedViewport: holeRect,
      borderRadius: scaledRadius,
      textDirection: _textDirection,
    );
  }

  /// 获取或复用与当前 [background] 与 [holeShape] 匹配的 `evenOdd` 裁剪路径。
  ///
  /// Returns a cached `evenOdd` cutout [Path] matching [background] and [holeShape].
  ///
  /// **参数 / Parameters:**
  /// - [background]: 当前渲染区域矩形 / Local bounds rectangle.
  /// - [holeShape]: 当前锚点镂空形状 / Active cutout rounded rectangle.
  ///
  /// **返回值 / Returns:**
  /// - 缓存的 `evenOdd` 裁剪路径 / Cached `evenOdd` clip [Path].
  Path _obtainClipPath(Rect background, RRect holeShape) {
    if (_cachedClipPath != null && _cachedPathSize == size && _cachedPathHoleShape == holeShape) {
      return _cachedClipPath!;
    }
    final Path path = Path()
      ..addRect(background)
      ..addRRect(holeShape)
      ..fillType = PathFillType.evenOdd;
    _cachedClipPath = path;
    _cachedPathSize = size;
    _cachedPathHoleShape = holeShape;
    return path;
  }

  @override
  bool get sizedByParent => true;

  @override
  bool get alwaysNeedsCompositing => _blurSigma > 0.0;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _colorAnimation.addListener(_handleAnimationTick);
    _progressAnimation?.addListener(_handleAnimationTick);
    _anchorScaleAnimation?.addListener(_handleAnimationTick);
    _suppressHoleListenable?.addListener(_handleAnimationTick);
  }

  @override
  void detach() {
    _colorAnimation.removeListener(_handleAnimationTick);
    _progressAnimation?.removeListener(_handleAnimationTick);
    _anchorScaleAnimation?.removeListener(_handleAnimationTick);
    _suppressHoleListenable?.removeListener(_handleAnimationTick);
    super.detach();
  }

  @override
  void performResize() {
    size = constraints.biggest;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final double progress = _progressAnimation?.value ?? 1.0;
    final Color currentColor = _colorAnimation.value ?? const Color(0x00000000);
    if (progress <= 0.0 && currentColor.a == 0) {
      _clipRectLayer.layer = null;
      _clipPathLayer.layer = null;
      _backdropFilterLayer.layer = null;
      return;
    }

    final Rect background = Offset.zero & size;
    final RRect holeShape = _resolveHoleShape(background);

    if (_blurSigma > 0.0) {
      final ui.ImageFilter blurFilter = _cachedBlurFilter ??= ui.ImageFilter.blur(
        sigmaX: _blurSigma,
        sigmaY: _blurSigma,
        tileMode: ui.TileMode.clamp,
      );

      void paintBlurLayer(PaintingContext innerContext, Offset innerOffset) {
        final BackdropFilterLayer blurLayer = _backdropFilterLayer.layer ?? BackdropFilterLayer();
        if (blurLayer.parent != null) blurLayer.remove();
        blurLayer.filter = blurFilter;
        _backdropFilterLayer.layer = blurLayer;
        innerContext.pushLayer(blurLayer, (PaintingContext blurContext, Offset blurOffset) {
          if (currentColor.a > 0) {
            blurContext.canvas.drawRect(
              background.shift(blurOffset),
              Paint()..color = currentColor,
            );
          }
        }, innerOffset);
      }

      if (holeShape.isEmpty) {
        _clipPathLayer.layer = null;
        _clipRectLayer.layer = context.pushClipRect(
          needsCompositing,
          offset,
          background,
          paintBlurLayer,
          clipBehavior: Clip.hardEdge,
          oldLayer: _clipRectLayer.layer,
        );
      } else {
        _clipRectLayer.layer = null;
        final Path clipPath = _obtainClipPath(background, holeShape);
        _clipPathLayer.layer = context.pushClipPath(
          needsCompositing,
          offset,
          background,
          clipPath,
          paintBlurLayer,
          clipBehavior: Clip.antiAlias,
          oldLayer: _clipPathLayer.layer,
        );
      }
      return;
    }

    _clipRectLayer.layer = null;
    _clipPathLayer.layer = null;
    _backdropFilterLayer.layer = null;

    if (currentColor.a == 0) return;
    if (holeShape.isEmpty) {
      context.canvas.drawRect(background.shift(offset), Paint()..color = currentColor);
      return;
    }
    final Path clipPath = _obtainClipPath(background, holeShape);
    final Paint scrimPaint = Paint()..color = currentColor;
    if (offset == Offset.zero) {
      context.canvas.drawPath(clipPath, scrimPaint);
    } else {
      context.canvas.save();
      context.canvas.translate(offset.dx, offset.dy);
      context.canvas.drawPath(clipPath, scrimPaint);
      context.canvas.restore();
    }
  }

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    _clipPathLayer.layer = null;
    _backdropFilterLayer.layer = null;
    _cachedBlurFilter = null;
    _cachedClipPath = null;
    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('blurSigma', _blurSigma, defaultValue: 0.0));
    properties.add(DiagnosticsProperty<Rect>('baseAnchorRectLogical', _baseAnchorRectLogical));
    properties.add(EnumProperty<TextDirection>('textDirection', _textDirection));
  }
}
