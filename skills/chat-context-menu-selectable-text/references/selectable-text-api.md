# ChatSelectableText API (v5.0.0)

Source of truth: `lib/src/selectable/chat_selectable_text.dart`.
Exported from `package:chat_context_menu/chat_context_menu.dart`.

## Constructors

### Plain Text (`ChatSelectableText`)

```dart
const ChatSelectableText(
  String this.data, {
  super.key,
  this.style,
  this.textAlign = TextAlign.start,
  this.textDirection,
  this.maxLines,
  this.overflow = TextOverflow.clip,
  this.textScaler = TextScaler.noScaling,
  this.textWidthBasis = TextWidthBasis.parent,
  this.textHeightBehavior,
  this.strutStyle,
  this.locale,
  this.softWrap = true,
  this.menuBuilder,
  this.actionsBuilder,
  this.reactions,
  this.panelLayout = ChatContextMenuPanelLayout.horizontalBar,
  this.gridCrossAxisCount = 4,
  this.onMoreReactionsTap,
  this.menuStyle = const ChatContextMenuStyle(spacing: 0.0, topPadding: 0.0),
  this.selectionStyle = const ChatSelectableSelectionStyle(),
  this.animationConfig = const ChatContextMenuAnimationConfig(),
  this.tag,
  this.groupController,
  this.controller,
  this.onSelectionChanged,
  this.onMenuClosed,
});
```

### Rich Text (`ChatSelectableText.rich`)

Accepts a positional `InlineSpan textSpan` instead of `String data`, with the
same named configuration parameters.

## `ChatSelectableSelectionStyle`

* `selectAllOnActivate`: `bool` (`true`)
* `selectionColor`: `Color?`
* `handleColor`: `Color?`
* `handleSize`: `double` (`16.0`)
* `autoScrollEdgeExtent`: `double` (`0.0`)
* `autoScrollSpeed`: `double` (`10.0`)
* `enableHapticFeedback`: `bool` (`true`)
* `enableMagnifier`: `bool` (`false`)
* `magnifierSize`: `Size` (`Size(72, 44)`)
* `magnifierMagnification`: `double` (`1.25`)
* `enableKeyboardShortcuts`: `bool` (`true`)
* `useRootOverlay`: `bool` (`false`)
* `closeOthersOnOpen`: `bool` (`true`)

## `ChatSelectableTextController`

Optional `ChangeNotifier` controller:
* `selectAll()`
* `clearSelection()`
* `selectedText` (`String`)
* `isActive` (`bool`)
* `selection` (`TextSelection`)

## Lifecycle & Zero-NPE Guarantees

* Lazy `TextPainter` creation and layout strictly on demand; disposed on deactivation or `deactivate()`.
* Idle fast-path renders plain `RichText` with zero `CompositedTransformTarget`, zero `CustomPaint`, zero `FocusNode`/`Shortcuts`, and zero `AnimationController`.
* UTF-16 surrogate-pair safe offset clamping and session-token guarded async callbacks prevent crashes during `ListView.builder` recycling or close animations.
