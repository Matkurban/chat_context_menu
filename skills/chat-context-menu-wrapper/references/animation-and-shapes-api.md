# Animation Style and Exported Shapes (v5.0.0)

Source: `lib/src/enums/chat_context_menu_animation_style.dart`,
`lib/src/shapes/chat_context_menu_horizontal_shape.dart`,
`lib/src/shapes/chat_context_menu_vertical_shape.dart`.

All types (including `ArrowVerticalDirection` and `ArrowHorizontalDirection`)
are exported from `package:chat_context_menu/chat_context_menu.dart`.

## `ChatContextMenuAnimationStyle`

```dart
enum ChatContextMenuAnimationStyle {
  scaleFade,
  cupertinoSheet,
  none;
}
```

| Value | `defaultDuration` | Behavior |
| --- | --- | --- |
| `scaleFade` | `150ms` | Overlay fade + scale with `Curves.fastOutSlowIn`. |
| `cupertinoSheet` | `335ms` | `easeOutBack` / `easeInBack` sheet bounce scaling from the arrow edge. |
| `none` | `Duration.zero` | Instant appearance/dismissal. |

`resolveDuration(Duration? override)` returns `override ?? defaultDuration`.

## `ChatContextMenuVerticalShape`

`ShapeBorder` for vertical menus (`Axis.vertical`) with an arrow on top or bottom:
`arrowWidth`, `arrowHeight`, `arrowOffset`, `isArrowUp` (`ArrowVerticalDirection`), `borderRadius`, `side` (`BorderSide`).

## `ChatContextMenuHorizontalShape`

`ShapeBorder` for horizontal menus (`Axis.horizontal`) with an arrow on left or right:
`arrowWidth`, `arrowHeight`, `arrowOffset`, `arrowDirection` (`ArrowHorizontalDirection`), `borderRadius`, `side` (`BorderSide`).
