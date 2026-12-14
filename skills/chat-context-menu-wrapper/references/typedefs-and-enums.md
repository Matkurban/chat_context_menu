# Typedefs and Enums (v5.0.0)

Source: `lib/src/typedefs/chat_context_menu_typedefs.dart` and `lib/src/enums/*.dart`.
Exported from `package:chat_context_menu/chat_context_menu.dart`.

## Typedefs

```dart
typedef ContextMenuAnchorBuilder = Widget Function(
  BuildContext context,
  VoidCallback showMenu,
  VoidCallback hideMenu,
);

typedef ContextMenuBuilder = Widget Function(
  BuildContext context,
  VoidCallback hideMenu,
);

typedef SelectableTextMenuBuilder = Widget Function(
  BuildContext context,
  String selectedText,
  VoidCallback hideMenu,
  VoidCallback selectAll,
);

typedef SelectableTextActionsBuilder = List<ChatContextMenuAction> Function(
  BuildContext context,
  String selectedText,
  VoidCallback hideMenu,
  VoidCallback selectAll,
);

typedef ChatContextMenuTransitionBuilder = Widget? Function(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Offset centerOffset,
  Alignment alignment,
  Widget child,
);
```

## Enums

* `ChatContextMenuChildHitBehavior`: `menuFirst` (default), `childFirst`.
* `ChatContextMenuPositionMode`: `outside` (default), `pointer`.
* `ChatContextMenuAnimationStyle`: `scaleFade` (`150ms`), `cupertinoSheet` (`335ms`), `none` (`0ms`).
* `ChatContextMenuPanelLayout`: `grid`, `verticalList`, `horizontalBar`.
* `ArrowVerticalDirection`: `up`, `down`.
* `ArrowHorizontalDirection`: `left`, `right`.
