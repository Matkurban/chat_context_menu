import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _BlurredBarrierTestHost extends StatelessWidget {
  const _BlurredBarrierTestHost({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: Navigator(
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
}
