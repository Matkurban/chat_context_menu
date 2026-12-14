import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _RouteCaptureObserver extends NavigatorObserver {
  Route<dynamic>? lastPushedRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    lastPushedRoute = route;
  }
}

class _BlurredBarrierTestHost extends StatelessWidget {
  const _BlurredBarrierTestHost({required this.child, this.observers});

  final Widget child;
  final List<NavigatorObserver>? observers;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: Navigator(
          observers: observers ?? <NavigatorObserver>[HeroController()],
          onGenerateRoute: (RouteSettings settings) {
            return PageRouteBuilder<void>(
              pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) => child,
            );
          },
        ),
      ),
    );
  }
}

int _countBackdropFilterLayersIn(Layer? root) {
  if (root == null) return 0;
  int count = root is BackdropFilterLayer ? 1 : 0;
  if (root is ContainerLayer) {
    Layer? child = root.firstChild;
    while (child != null) {
      count += _countBackdropFilterLayersIn(child);
      child = child.nextSibling;
    }
  }
  return count;
}

int _countBackdropFilterLayers(WidgetTester tester) {
  int total = 0;
  for (final RenderView renderView in tester.binding.renderViews) {
    total += _countBackdropFilterLayersIn(renderView.debugLayer);
  }
  return total;
}

void main() {
  testWidgets(
    'cutout blurred barrier with frosted shell and reactions stays steady across animation frames with BackdropGroup and zero ClipRect',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _BlurredBarrierTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              style: const ChatContextMenuStyle(backdropBlurSigma: 16.0),
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x52000000),
                barrierBlurSigma: 3.0,
                excludeAnchorFromBarrier: true,
                barrierAnchorBorderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              reactions: <ChatContextMenuReaction>[
                ChatContextMenuReaction(id: 'like', emoji: '👍', onTap: () {}),
                ChatContextMenuReaction(id: 'fire', emoji: '🔥', onTap: () {}),
              ],
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
              ],
              child: const SizedBox(
                width: 140,
                height: 44,
                child: Center(child: Text('CutoutBlurAnchor')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('CutoutBlurAnchor'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 8));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.byType(BackdropGroup), findsOneWidget);
      final Finder backdropFilters = find.byType(BackdropFilter);
      expect(backdropFilters, findsNWidgets(2));
      for (final Element element in backdropFilters.evaluate()) {
        final BackdropFilter filterWidget = element.widget as BackdropFilter;
        expect(filterWidget.filter, isNotNull);
      }
      expect(find.byType(ClipRect), findsNothing);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Reply'), findsNothing);
    },
  );

  testWidgets(
    'full-screen non-cutout blurred barrier opens and dismisses cleanly with zero exceptions',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _BlurredBarrierTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x40000000),
                barrierBlurSigma: 4.0,
                excludeAnchorFromBarrier: false,
              ),
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
              ],
              child: const SizedBox(
                width: 140,
                height: 44,
                child: Center(child: Text('FullBlurAnchor')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('FullBlurAnchor'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Copy'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Copy'), findsNothing);
    },
  );

  group('HeroController frame-0 zero full-black flash regression', () {
    for (final bool frostedEnabled in <bool>[true, false]) {
      testWidgets(
        'PopupRoute stays onscreen at progress 0.0 on frame 0 and advances monotonically (frosted=$frostedEnabled)',
        (WidgetTester tester) async {
          final _RouteCaptureObserver observer = _RouteCaptureObserver();
          final PageRoute<void> dummyPageRoute = PageRouteBuilder<void>(
            pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) {
              return const SizedBox.shrink();
            },
          );

          await tester.pumpWidget(
            _BlurredBarrierTestHost(
              observers: <NavigatorObserver>[HeroController(), observer],
              child: Center(
                child: ChatContextMenu(
                  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
                  panelLayout: ChatContextMenuPanelLayout.verticalList,
                  style: ChatContextMenuStyle(backdropBlurSigma: frostedEnabled ? 16.0 : 0.0),
                  barrierStyle: ChatContextMenuBarrierStyle(
                    barrierColor: const Color(0x52000000),
                    barrierBlurSigma: frostedEnabled ? 3.0 : 0.0,
                    excludeAnchorFromBarrier: true,
                  ),
                  actions: <ChatContextMenuAction>[
                    ChatContextMenuAction(label: 'Reply', onPressed: () {}),
                  ],
                  child: const SizedBox(
                    width: 140,
                    height: 44,
                    child: Center(child: Text('HeroFrameZeroAnchor')),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('HeroFrameZeroAnchor'));
          await tester.pump();

          final Route<dynamic>? pushedRoute = observer.lastPushedRoute;
          expect(pushedRoute, isA<PopupRoute<dynamic>>());
          expect(pushedRoute, isNot(isA<PageRoute<dynamic>>()));

          final ModalRoute<dynamic> modalRoute = pushedRoute! as ModalRoute<dynamic>;
          expect(modalRoute.canTransitionTo(dummyPageRoute), isFalse);
          expect(modalRoute.canTransitionFrom(dummyPageRoute), isFalse);
          expect(modalRoute.offstage, isFalse);
          expect(modalRoute.animation, isNotNull);
          expect(modalRoute.animation!.value, 0.0);
          expect(_countBackdropFilterLayers(tester), 0);

          await tester.pump(const Duration(milliseconds: 16));
          final double v1 = modalRoute.animation!.value;
          expect(v1, greaterThanOrEqualTo(0.0));
          if (frostedEnabled) {
            expect(_countBackdropFilterLayers(tester), greaterThanOrEqualTo(1));
          }

          await tester.pump(const Duration(milliseconds: 48));
          final double v2 = modalRoute.animation!.value;
          expect(v2, greaterThanOrEqualTo(v1));

          await tester.pump(const Duration(milliseconds: 120));
          final double v3 = modalRoute.animation!.value;
          expect(v3, greaterThanOrEqualTo(v2));

          await tester.pumpAndSettle();
          expect(modalRoute.animation!.value, 1.0);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  testWidgets(
    'offstage == true suppresses modal barrier BackdropFilterLayer and restores on false',
    (WidgetTester tester) async {
      final _RouteCaptureObserver observer = _RouteCaptureObserver();

      await tester.pumpWidget(
        _BlurredBarrierTestHost(
          observers: <NavigatorObserver>[HeroController(), observer],
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              style: const ChatContextMenuStyle(backdropBlurSigma: 0.0),
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x52000000),
                barrierBlurSigma: 3.0,
                excludeAnchorFromBarrier: true,
              ),
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Reply', onPressed: () {}),
              ],
              child: const SizedBox(
                width: 140,
                height: 44,
                child: Center(child: Text('OffstageGuardAnchor')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OffstageGuardAnchor'));
      await tester.pumpAndSettle();

      final ModalRoute<dynamic> modalRoute = observer.lastPushedRoute! as ModalRoute<dynamic>;
      expect(_countBackdropFilterLayers(tester), greaterThanOrEqualTo(1));

      modalRoute.offstage = true;
      await tester.pump();
      expect(_countBackdropFilterLayers(tester), 0);

      modalRoute.offstage = false;
      await tester.pump();
      expect(_countBackdropFilterLayers(tester), greaterThanOrEqualTo(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'animationStyle none activates BackdropFilterLayer immediately at frame 0 with animation value 1.0',
    (WidgetTester tester) async {
      final _RouteCaptureObserver observer = _RouteCaptureObserver();

      await tester.pumpWidget(
        _BlurredBarrierTestHost(
          observers: <NavigatorObserver>[HeroController(), observer],
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              style: const ChatContextMenuStyle(backdropBlurSigma: 0.0),
              animationConfig: const ChatContextMenuAnimationConfig(
                animationStyle: ChatContextMenuAnimationStyle.none,
              ),
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x52000000),
                barrierBlurSigma: 3.0,
                excludeAnchorFromBarrier: true,
              ),
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Reply', onPressed: () {}),
              ],
              child: const SizedBox(
                width: 140,
                height: 44,
                child: Center(child: Text('NoAnimAnchor')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('NoAnimAnchor'));
      await tester.pump();

      final ModalRoute<dynamic> modalRoute = observer.lastPushedRoute! as ModalRoute<dynamic>;
      expect(modalRoute.animation!.value, 1.0);
      expect(_countBackdropFilterLayers(tester), greaterThanOrEqualTo(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pure-blur transparent scrim activates BackdropFilterLayer after frame 0 and dismisses cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _BlurredBarrierTestHost(
          child: Center(
            child: ChatContextMenu(
              triggerConfig: const ChatContextMenuTriggerConfig.tap(),
              panelLayout: ChatContextMenuPanelLayout.verticalList,
              style: const ChatContextMenuStyle(backdropBlurSigma: 0.0),
              barrierStyle: const ChatContextMenuBarrierStyle(
                barrierColor: Color(0x00000000),
                barrierBlurSigma: 3.0,
                excludeAnchorFromBarrier: true,
              ),
              actions: <ChatContextMenuAction>[
                ChatContextMenuAction(label: 'Copy', onPressed: () {}),
              ],
              child: const SizedBox(
                width: 140,
                height: 44,
                child: Center(child: Text('PureBlurAnchor')),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('PureBlurAnchor'));
      await tester.pump();
      expect(_countBackdropFilterLayers(tester), 0);

      await tester.pump(const Duration(milliseconds: 16));
      expect(_countBackdropFilterLayers(tester), greaterThanOrEqualTo(1));

      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Copy'), findsNothing);
    },
  );
}
