import 'package:chat_context_menu/chat_context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child, this.textScale = 1.0});

  final Widget child;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQueryData(size: const Size(800, 600), textScaler: TextScaler.linear(textScale)),
      child: WidgetsApp(
        color: const Color(0xFF2196F3),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
          return PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext ctx, Animation<double> a, Animation<double> b) =>
                builder(ctx),
          );
        },
        home: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
            child: child,
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('didChangeDependencies during active selection does not throw NPE', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<double> scaleNotifier = ValueNotifier<double>(1.0);
    final ChatSelectableTextController controller = ChatSelectableTextController();

    await tester.pumpWidget(
      ValueListenableBuilder<double>(
        valueListenable: scaleNotifier,
        builder: (BuildContext context, double scale, Widget? _) {
          return _TestApp(
            textScale: scale,
            child: Align(
              alignment: Alignment.center,
              child: ChatSelectableText(
                'Hello enterprise selectable text with dynamic dependencies.',
                controller: controller,
              ),
            ),
          );
        },
      ),
    );

    expect(controller.selectAll(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.isActive, isTrue);

    // Mutate MediaQuery to trigger didChangeDependencies while active.
    scaleNotifier.value = 1.4;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(controller.isActive, isTrue);

    controller.clearSelection();
    await tester.pumpAndSettle();
    scaleNotifier.dispose();
    controller.dispose();
  });

  testWidgets('ListView.builder item scrolled offscreen while active cleans up safely', (
    WidgetTester tester,
  ) async {
    final ScrollController scrollController = ScrollController();
    final ChatContextMenuGroupController groupController = ChatContextMenuGroupController();

    await tester.pumpWidget(
      _TestApp(
        child: ListView.builder(
          controller: scrollController,
          itemCount: 100,
          itemBuilder: (BuildContext context, int index) {
            return SizedBox(
              height: 80,
              child: ChatSelectableText(
                'Message #$index selectable content for deactivation test',
                tag: 'msg_$index',
                groupController: groupController,
              ),
            );
          },
        ),
      ),
    );

    expect(groupController.selectAll('msg_0'), isTrue);
    await tester.pumpAndSettle();
    expect(groupController.activeTag, 'msg_0');

    // Scroll far away so msg_0 is deactivated and disposed.
    scrollController.jumpTo(3000);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(groupController.isMounted('msg_0'), isFalse);

    scrollController.dispose();
    groupController.dispose();
  });

  testWidgets('unmounting during reverse dismiss animation does not crash', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<bool> showText = ValueNotifier<bool>(true);
    final ChatSelectableTextController controller = ChatSelectableTextController();

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: showText,
        builder: (BuildContext context, bool visible, Widget? _) {
          return _TestApp(
            child: visible
                ? Center(
                    child: ChatSelectableText(
                      'Dismiss animation unmount safety test',
                      controller: controller,
                      animationConfig: const ChatContextMenuAnimationConfig(
                        duration: Duration(milliseconds: 250),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          );
        },
      ),
    );

    expect(controller.selectAll(), isTrue);
    await tester.pumpAndSettle();

    // Tap barrier to trigger reverse animation, then immediately unmount mid-animation.
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 50));
    showText.value = false;
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    showText.dispose();
    controller.dispose();
  });

  testWidgets('streaming text shortening and UTF-16 emoji surrogate pairs never throw RangeError', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<String> textNotifier = ValueNotifier<String>(
      'Hi 😀🚀🎉 streaming message with emoji 👨‍👩‍👧‍👦 end',
    );
    final ChatSelectableTextController controller = ChatSelectableTextController();

    await tester.pumpWidget(
      ValueListenableBuilder<String>(
        valueListenable: textNotifier,
        builder: (BuildContext context, String value, Widget? _) {
          return _TestApp(
            child: Center(child: ChatSelectableText(value, controller: controller)),
          );
        },
      ),
    );

    expect(controller.selectAll(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.selectedText, textNotifier.value);

    // Shorten text dramatically while selection is active.
    textNotifier.value = '😀🚀';
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(controller.selectedText, '😀🚀');

    // Shorten to empty string -> selection cleanly deactivates.
    textNotifier.value = '';
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(controller.isActive, isFalse);

    textNotifier.dispose();
    controller.dispose();
  });

  testWidgets('empty text and long text gestures are safe', (WidgetTester tester) async {
    await tester.pumpWidget(
      _TestApp(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[const ChatSelectableText(''), ChatSelectableText('Long line ' * 80)],
        ),
      ),
    );

    final Finder emptyFinder = find.byType(ChatSelectableText).first;
    await tester.longPress(emptyFinder);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Finder longFinder = find.byType(ChatSelectableText).last;
    await tester.tap(longFinder, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets(
    'parent listener calling setState during ListView offscreen deactivation does not throw',
    (WidgetTester tester) async {
      final ScrollController scrollController = ScrollController();
      final ChatSelectableTextController textController = ChatSelectableTextController();

      await tester.pumpWidget(
        _TestApp(
          child: _ParentListenerListHarness(
            scrollController: scrollController,
            textController: textController,
          ),
        ),
      );

      expect(textController.selectAll(), isTrue);
      await tester.pumpAndSettle();
      expect(textController.isActive, isTrue);

      // Scroll far offscreen to trigger deactivate()/dispose() while parent listener invokes setState.
      scrollController.jumpTo(3000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(textController.isActive, isFalse);

      scrollController.dispose();
      textController.dispose();
    },
  );
}

class _ParentListenerListHarness extends StatefulWidget {
  const _ParentListenerListHarness({
    required this.scrollController,
    required this.textController,
  });

  final ScrollController scrollController;
  final ChatSelectableTextController textController;

  @override
  State<_ParentListenerListHarness> createState() => _ParentListenerListHarnessState();
}

class _ParentListenerListHarnessState extends State<_ParentListenerListHarness> {
  int _rebuildCount = 0;

  @override
  void initState() {
    super.initState();
    widget.textController.addListener(_onSelectionChanged);
  }

  void _onSelectionChanged() {
    if (mounted) {
      setState(() => _rebuildCount++);
    }
  }

  @override
  void dispose() {
    widget.textController.removeListener(_onSelectionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text('rebuilds: $_rebuildCount'),
        Expanded(
          child: ListView.builder(
            controller: widget.scrollController,
            itemCount: 100,
            itemBuilder: (BuildContext context, int index) {
              return SizedBox(
                height: 80,
                child: ChatSelectableText(
                  'Selectable row #$index with keyboard shortcuts and listener',
                  controller: index == 0 ? widget.textController : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
