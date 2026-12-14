import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// 拖拽选区手柄接近可滚动视口边缘时驱动平滑自动滚动的独立控制器。
///
/// Standalone controller driving smooth viewport auto-scrolling when dragging selection handles near scrollable viewport edges.
class SelectableAutoScroller {
  /// 创建一个边缘自动滚动控制器。
  ///
  /// Creates a [SelectableAutoScroller].
  ///
  /// **参数 / Parameters:**
  /// - [vsync]: 提供 `Ticker` 的同步器 / [TickerProvider] used to create the scroll ticker.
  /// - [onScrolled]: 每次实际滚动发生后的回调（用于同步更新选区） / Callback invoked after each scroll step so selection stays synchronized.
  SelectableAutoScroller({required this._vsync, required this._onScrolled});

  /// 用于创建帧驱动器的 [TickerProvider] / [TickerProvider] used to create the scroll ticker.
  final TickerProvider _vsync;

  /// 每次推进滚动后的选区同步回调 / Callback invoked after each scroll step.
  final VoidCallback _onScrolled;

  /// 驱动逐帧自动滚动的 [Ticker] / Active [Ticker] driving per-frame scrolling.
  Ticker? _ticker;

  /// 当前正在自动滚动的 [ScrollPosition] / Active [ScrollPosition] being scrolled.
  ScrollPosition? _scrollPosition;

  /// 滚动方向（`-1.0` 向上，`1.0` 向下，`0.0` 停止） / Scroll direction (`-1.0` up, `1.0` down, `0.0` idle).
  double _direction = 0.0;

  /// 每帧滚动像素速度 / Scroll speed in logical pixels per tick.
  double _speed = 10.0;

  /// 判断是否还能继续沿该方向扩展选区的守卫回调 / Guard returning whether selection can keep expanding.
  bool Function()? _canContinue;

  /// 当前是否正在执行自动滚动。
  ///
  /// Whether auto-scrolling is currently active.
  bool get isActive => _ticker?.isActive ?? false;

  /// 根据当前拖拽点与视口边缘的距离决定启动、保持或停止自动滚动。
  ///
  /// Evaluates [globalPosition] against [viewport] edges and starts, maintains, or stops auto-scrolling accordingly.
  ///
  /// **参数 / Parameters:**
  /// - [globalPosition]: 手指/指针的全局坐标 / Global pointer coordinate.
  /// - [viewport]: 所属可滚动容器的全局视口矩形 / Global viewport rectangle of the enclosing scrollable.
  /// - [scrollPosition]: 目标可滚动位置 / Target [ScrollPosition].
  /// - [edgeExtent]: 触发自动滚动的边缘阈值（像素） / Edge threshold in logical pixels.
  /// - [speed]: 每帧滚动像素速度 / Scroll step in logical pixels per frame.
  /// - [isBaseHandle]: 当前拖拽的是否为起点手柄 / Whether the base handle is being dragged.
  /// - [canContinue]: 用于判断选区是否尚未触及文本边界的守卫回调 / Guard returning `false` once selection reaches the text boundary.
  void update({
    required Offset globalPosition,
    required Rect? viewport,
    required ScrollPosition? scrollPosition,
    required double edgeExtent,
    required double speed,
    required bool isBaseHandle,
    required bool Function() canContinue,
  }) {
    if (viewport == null || scrollPosition == null || edgeExtent <= 0 || !canContinue()) {
      stop();
      return;
    }

    _scrollPosition = scrollPosition;
    _speed = speed;
    _canContinue = canContinue;

    if (isBaseHandle && globalPosition.dy < viewport.top + edgeExtent) {
      _start(-1.0);
    } else if (!isBaseHandle && globalPosition.dy > viewport.bottom - edgeExtent) {
      _start(1.0);
    } else {
      stop();
    }
  }

  /// 按指定方向启动逐帧自动滚动 / Starts per-frame auto-scrolling along [direction].
  ///
  /// **参数 / Parameters:**
  /// - [direction]: 滚动方向（`-1.0` 或 `1.0`） / Scroll direction (`-1.0` or `1.0`).
  void _start(double direction) {
    _direction = direction;
    if (_ticker != null && _ticker!.isActive) return;
    _ticker?.dispose();
    _ticker = _vsync.createTicker(_onTick)..start();
  }

  /// 逐帧推进滚动位置并回调同步选区 / Advances scroll offset each frame and notifies selection update.
  ///
  /// **参数 / Parameters:**
  /// - [elapsed]: 自启动以来的已过时长 / Elapsed duration since ticker start.
  void _onTick(Duration elapsed) {
    final ScrollPosition? position = _scrollPosition;
    final bool Function()? canContinue = _canContinue;
    if (position == null ||
        !position.hasPixels ||
        _direction == 0.0 ||
        (canContinue != null && !canContinue())) {
      stop();
      return;
    }

    final double nextOffset = (position.pixels + _direction * _speed).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (nextOffset != position.pixels) {
      position.jumpTo(nextOffset);
      _onScrolled();
    } else {
      stop();
    }
  }

  /// 立即停止自动滚动并释放内部 `Ticker`。
  ///
  /// Stops auto-scrolling immediately and disposes the internal [Ticker].
  void stop() {
    _direction = 0.0;
    _scrollPosition = null;
    _canContinue = null;
    _ticker?.stop();
    _ticker?.dispose();
    _ticker = null;
  }

  /// 销毁自动滚动控制器。
  ///
  /// Disposes this auto-scroller.
  void dispose() {
    stop();
  }
}
