---
name: chat-context-menu-selectable-text
description: >-
  Use when implementing or editing ChatSelectableText or ChatSelectableText.rich
  (v5.0.0), selectable rich text, drag handles, mobile RawMagnifier, desktop
  keyboard shortcuts, or ChatSelectableTextController.
---

# ChatSelectableText (v5.0.0)

Import only the barrel. Never import `package:chat_context_menu/src/...`.

```dart
import 'package:chat_context_menu/chat_context_menu.dart';
```

`ChatSelectableText` (and `ChatSelectableText.rich`) is a zero-idle-memory
selectable plain/rich text widget built on `RichText` + lazy `TextPainter` +
`OverlayEntry`. While idle it allocates zero `TextPainter`, zero
`CompositedTransformTarget`, zero `FocusNode`/`Shortcuts`, and zero
`AnimationController`.

For wrapping arbitrary buttons or chat bubbles, use `chat-context-menu-wrapper`.

## Rules

* Supports both `ChatSelectableText('plain text', ...)` and `ChatSelectableText.rich(TextSpan(...), ...)`.
* Pass `menuBuilder: (context, selectedText, hideMenu, selectAll) => ...` (4 arguments) or `actionsBuilder: (context, selectedText, hideMenu, selectAll) => List<ChatContextMenuAction>`.
* Styling is grouped into `menuStyle: ChatContextMenuStyle(...)`, `selectionStyle: ChatSelectableSelectionStyle(...)`, and `animationConfig: ChatContextMenuAnimationConfig(...)`. Nullable properties inherit from `ChatContextMenuThemeData` (`shellTheme`, `panelTheme`, `motionTheme`, `selectionTheme`), including default `copyLabel` / `selectAllLabel`, handle geometry, and magnifier metrics.
* Nested `subActions` inside `ChatSelectableText` menus support `submenuMode` (`adaptive` / `cascading` / `inline`), immediate-shrink container morphing, and near-edge zero-drift pinning symmetrically with `ChatContextMenu`.
* Nested Navigator / clipped pane: `selectionStyle: const ChatSelectableSelectionStyle(useRootOverlay: true)`.
* Optional `controller: ChatSelectableTextController` provides `selectAll()`, `clearSelection()`, `selectedText`, and `isActive` (omit in large `ListView.builder` lists to preserve zero idle overhead).
* Desktop shortcuts active while selected: `Ctrl/Cmd+C` (copy & close), `Ctrl/Cmd+A` (select all), `Escape` (clear selection).

## Gestures (built in)

| Input | Effect |
| --- | --- |
| Long-press | Activates selection (`selectAllOnActivate: true` selects all; `false` selects tapped word). |
| Mouse left-drag | Mouse-only (`PointerDeviceKind.mouse`). Live selection highlight; shows handles + menu on release. Touch drags still scroll parent lists. |
| Right-click | Activates selection or re-selects word under pointer. |
| Double-click / Triple-click | Selects word / newline-delimited paragraph. |
| Handle drag | Adjusts base/extent with optional `RawMagnifier` and viewport edge auto-scroll. |
| Tap overlay barrier / `Escape` | Clears selection and closes menu. |

## Examples

### Rich text with built-in horizontal panel & magnifier

```dart
ChatSelectableText.rich(
  const TextSpan(
    text: 'Check ',
    children: <InlineSpan>[
      TextSpan(text: '@Alice', style: TextStyle(fontWeight: FontWeight.w700)),
      TextSpan(text: ' — supports drag handles, magnifier, and Ctrl+C.'),
    ],
  ),
  selectionStyle: const ChatSelectableSelectionStyle(enableMagnifier: true),
  animationConfig: const ChatContextMenuAnimationConfig(
    animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
  ),
  menuBuilder: (
    BuildContext context,
    String selectedText,
    VoidCallback hideMenu,
    VoidCallback selectAll,
  ) {
    return ChatContextMenuPanel(
      layout: ChatContextMenuPanelLayout.horizontalBar,
      onDismiss: hideMenu,
      actions: <ChatContextMenuAction>[
        ChatContextMenuAction(
          label: 'Copy',
          onPressed: () => Clipboard.setData(ClipboardData(text: selectedText)),
        ),
        ChatContextMenuAction(
          label: 'Select All',
          autoDismiss: false,
          onPressed: selectAll,
        ),
      ],
    );
  },
)
```

## References

* Full constructor fields, `ChatSelectableSelectionStyle`, and `ChatSelectableTextController`:
  [references/selectable-text-api.md](references/selectable-text-api.md)
* Shared `ChatContextMenuAnimationStyle` and shapes:
  `chat-context-menu-wrapper` → `references/animation-and-shapes-api.md`
