import 'package:chat_context_menu/src/route/clamped_scale_animatable.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_motion_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:flutter/widgets.dart';

/// Cupertino 风格的淡入淡出 + 弹性缩放菜单过渡组件，曲线参数统一由 `ChatContextMenuMotionThemeData` 托管。
///
/// Cupertino-style fade + spring scale menu transition driven by curves configured in [ChatContextMenuMotionThemeData].
class ChatContextMenuSheetTransition extends StatefulWidget {
  /// 创建一个 Cupertino 操作菜单过渡组件。
  ///
  /// Creates a [ChatContextMenuSheetTransition].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [animation]: 驱动过渡的主动画 / Primary driving [Animation].
  /// - [alignment]: 缩放原点对齐方式 / Alignment origin for the scale animation.
  /// - [motionTheme]: 可选动效子主题覆写；为空时从上下文主题解析 / Optional motion sub-theme override; resolved from context when null.
  /// - [child]: 需要应用过渡效果的菜单组件 / The menu widget to animate.
  const ChatContextMenuSheetTransition({
    super.key,
    required this.animation,
    required this.alignment,
    this.motionTheme,
    required this.child,
  });

  /// 驱动动画 / Driving animation.
  final Animation<double> animation;

  /// 缩放对齐原点 / Scale alignment origin.
  final Alignment alignment;

  /// 可选动效子主题覆写 / Optional motion sub-theme override.
  final ChatContextMenuMotionThemeData? motionTheme;

  /// 目标菜单子组件 / Child menu widget.
  final Widget child;

  @override
  State<ChatContextMenuSheetTransition> createState() => _ChatContextMenuSheetTransitionState();
}

/// [ChatContextMenuSheetTransition] 的状态实现，负责按最新动效主题绑定与回收缩放和透明度曲线动画。
///
/// State for [ChatContextMenuSheetTransition], binding and disposing curved scale and opacity animations from the active motion theme.
class _ChatContextMenuSheetTransitionState extends State<ChatContextMenuSheetTransition> {
  /// 弹性缩放曲线动画 / Curved scale animation.
  CurvedAnimation? _scale;

  /// 透明度淡入淡出曲线动画 / Curved opacity animation.
  CurvedAnimation? _opacity;

  /// 防止回弹过冲负值的安全缩放动画 / Non-negative clamped scale animation.
  Animation<double>? _clampedScale;

  /// 已绑定的父动画引用 / Last bound driving animation.
  Animation<double>? _boundAnimation;

  /// 已绑定的动效主题配置 / Last bound motion theme.
  ChatContextMenuMotionThemeData? _boundMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations();
  }

  @override
  void didUpdateWidget(ChatContextMenuSheetTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimations();
  }

  /// 按当前驱动动画与动效子主题按需重建曲线动画并安全释放旧实例。
  ///
  /// Rebinds curved animations when [widget.animation] or cupertino curves change, disposing previous instances safely.
  void _syncAnimations() {
    final ChatContextMenuMotionThemeData motion =
        widget.motionTheme ?? ChatContextMenuTheme.resolve(context).motionTheme;
    final bool curvesUnchanged =
        _boundMotion != null &&
        _boundMotion!.cupertinoSheetScaleCurve == motion.cupertinoSheetScaleCurve &&
        _boundMotion!.cupertinoSheetReverseScaleCurve == motion.cupertinoSheetReverseScaleCurve &&
        _boundMotion!.cupertinoSheetOpacityCurve == motion.cupertinoSheetOpacityCurve &&
        _boundMotion!.cupertinoSheetReverseOpacityCurve == motion.cupertinoSheetReverseOpacityCurve;

    if (_scale != null && _boundAnimation == widget.animation && curvesUnchanged) {
      return;
    }

    _scale?.dispose();
    _opacity?.dispose();
    _boundAnimation = widget.animation;
    _boundMotion = motion;

    final CurvedAnimation scale = CurvedAnimation(
      parent: widget.animation,
      curve: motion.cupertinoSheetScaleCurve,
      reverseCurve: motion.cupertinoSheetReverseScaleCurve,
    );
    _scale = scale;
    _clampedScale = scale.drive(const ClampedScaleAnimatable());
    _opacity = CurvedAnimation(
      parent: widget.animation,
      curve: motion.cupertinoSheetOpacityCurve,
      reverseCurve: motion.cupertinoSheetReverseOpacityCurve,
    );
  }

  @override
  void dispose() {
    _scale?.dispose();
    _opacity?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity!,
      child: ScaleTransition(
        scale: _clampedScale!,
        alignment: widget.alignment,
        child: widget.child,
      ),
    );
  }
}
