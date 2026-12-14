import 'package:chat_context_menu/src/route/clamped_scale_animatable.dart';
import 'package:flutter/widgets.dart';

/// Cupertino 风格的线性淡入 + `easeOutBack`/`easeInBack` 弹性缩放菜单过渡组件。
/// 关闭时透明度在缩放收尾前提前归零，避免极小尺寸下阴影残留。
///
/// Cupertino-style linear fade + `easeOutBack`/`easeInBack` spring scale menu transition.
/// Opacity reaches zero before scale finishes on dismiss to avoid residual shadow artifacts.
class ChatContextMenuSheetTransition extends StatefulWidget {
  /// 创建一个 Cupertino 操作菜单过渡组件。
  ///
  /// Creates a [ChatContextMenuSheetTransition].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [animation]: 驱动过渡的主动画 / Primary driving [Animation].
  /// - [alignment]: 缩放原点对齐方式 / Alignment origin for the scale animation.
  /// - [child]: 需要应用过渡效果的菜单组件 / The menu widget to animate.
  const ChatContextMenuSheetTransition({
    super.key,
    required this.animation,
    required this.alignment,
    required this.child,
  });

  /// 驱动动画。
  ///
  /// Driving animation.
  final Animation<double> animation;

  /// 缩放对齐原点。
  ///
  /// Scale alignment origin.
  final Alignment alignment;

  /// 目标菜单子组件。
  ///
  /// Child menu widget.
  final Widget child;

  @override
  State<ChatContextMenuSheetTransition> createState() => _ChatContextMenuSheetTransitionState();
}

/// [ChatContextMenuSheetTransition] 的状态实现，负责绑定与回收缩放和透明度曲线动画。
///
/// State for [ChatContextMenuSheetTransition], binding and disposing curved scale and opacity animations.
class _ChatContextMenuSheetTransitionState extends State<ChatContextMenuSheetTransition> {
  /// 弹性缩放曲线动画 / Curved scale animation (`easeOutBack` / `easeInBack`).
  late CurvedAnimation _scale;

  /// 透明度淡入淡出曲线动画 / Curved opacity animation.
  late CurvedAnimation _opacity;

  /// 防止回弹过冲负值的安全缩放动画 / Non-negative clamped scale animation.
  late Animation<double> _clampedScale;

  @override
  void initState() {
    super.initState();
    _bindAnimations();
  }

  /// 将父级驱动动画绑定到缩放与透明度曲线动画 / Binds [widget.animation] to scale and opacity curved animations.
  void _bindAnimations() {
    _scale = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInBack,
    );
    _clampedScale = _scale.drive(const ClampedScaleAnimatable());
    _opacity = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.linear,
      reverseCurve: const Interval(0.5, 1.0),
    );
  }

  @override
  void didUpdateWidget(ChatContextMenuSheetTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _scale.dispose();
      _opacity.dispose();
      _bindAnimations();
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _clampedScale,
        alignment: widget.alignment,
        child: widget.child,
      ),
    );
  }
}
