import 'package:flutter/animation.dart';

/// 将弹性曲线（如 `Curves.easeOutBack` / `Curves.easeInBack`）的缩放值钳制到 `[0.0, 2.0]`，防止出现负缩放翻转或异常放大。
///
/// [Animatable] that clamps overshoot/undershoot scale values into `[0.0, 2.0]` to prevent negative flipped transforms.
class ClampedScaleAnimatable extends Animatable<double> {
  /// 创建一个安全缩放值钳制器。
  ///
  /// Creates a [ClampedScaleAnimatable].
  const ClampedScaleAnimatable();

  @override
  double transform(double t) => t.clamp(0.0, 2.0);
}
