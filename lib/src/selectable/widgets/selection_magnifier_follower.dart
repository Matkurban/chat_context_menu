import 'package:chat_context_menu/src/theme/chat_context_menu_selection_theme_data.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme.dart';
import 'package:chat_context_menu/src/theme/chat_context_menu_theme_data.dart';
import 'package:flutter/widgets.dart';

/// 拖拽选区手柄期间显示的移动端实时放大镜组件（基于 Flutter 原生 [RawMagnifier]）。
///
/// Live magnifier overlay displayed above the dragged selection handle using Flutter's [RawMagnifier].
class SelectionMagnifierFollower extends StatelessWidget {
  /// 创建一个实时选区放大镜组件。
  ///
  /// Creates a [SelectionMagnifierFollower].
  ///
  /// **参数 / Parameters:**
  /// - [key]: 可选组件键 / Optional widget key.
  /// - [overlayPosition]: 当前拖拽点在宿主 Overlay 坐标系中的位置 / Current drag focal point in the hosting overlay coordinate space.
  /// - [overlaySize]: 宿主 Overlay 的尺寸（用于防止放大镜超出屏幕边界） / Hosting overlay size for viewport clamping.
  /// - [magnifierSize]: 放大镜镜片尺寸 / Size of the magnifier lens.
  /// - [magnificationScale]: 放大倍率 / Magnification scale factor.
  const SelectionMagnifierFollower({
    super.key,
    required this.overlayPosition,
    required this.overlaySize,
    required this.magnifierSize,
    required this.magnificationScale,
  });

  /// 当前焦点在 Overlay 坐标系中的位置 / Current focal point in overlay coordinates.
  final Offset overlayPosition;

  /// 宿主 Overlay 尺寸 / Hosting overlay dimensions.
  final Size overlaySize;

  /// 放大镜尺寸 / Magnifier lens size.
  final Size magnifierSize;

  /// 放大镜缩放倍率 / Magnification scale factor.
  final double magnificationScale;

  @override
  Widget build(BuildContext context) {
    final ChatContextMenuThemeData theme = ChatContextMenuTheme.resolve(context);
    final ChatContextMenuSelectionThemeData selectionTheme = theme.selectionTheme;
    final double edgePadding = selectionTheme.magnifierEdgePadding;
    final double maxLeft = (overlaySize.width - magnifierSize.width - edgePadding).clamp(
      edgePadding,
      double.infinity,
    );
    final double left = (overlayPosition.dx - magnifierSize.width / 2).clamp(edgePadding, maxLeft);
    final double top =
        (overlayPosition.dy - magnifierSize.height - selectionTheme.magnifierVerticalLift).clamp(
          edgePadding,
          (overlaySize.height - magnifierSize.height - edgePadding).clamp(
            edgePadding,
            double.infinity,
          ),
        );
    final Offset focalOffset = Offset(
      overlayPosition.dx - (left + magnifierSize.width / 2),
      overlayPosition.dy - (top + magnifierSize.height / 2),
    );
    final BorderRadius borderRadius =
        selectionTheme.magnifierBorderRadius ??
        BorderRadius.all(Radius.circular(magnifierSize.height / 2));

    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: RawMagnifier(
          decoration: MagnifierDecoration(
            shape: RoundedRectangleBorder(
              borderRadius: borderRadius,
              side: BorderSide(
                color: theme.borderColor,
                width: selectionTheme.magnifierBorderWidth,
              ),
            ),
            shadows: theme.shadows,
          ),
          size: magnifierSize,
          magnificationScale: magnificationScale,
          focalPointOffset: focalOffset,
        ),
      ),
    );
  }
}
