---
name: chat-context-menu-wrapper
description: >-
  Use when implementing or editing ChatContextMenu (v5.0.0), zero-intrusion
  button/bubble context menus, ChatContextMenuGroupController for large chat
  lists, built-in panels & emoji reactions, barrier cutouts, frosted glass,
  ChatContextMenuTheme, or ChatContextMenuAnimationStyle / shapes.
---

# ChatContextMenu (v5.0.0)

Import only the barrel. Never import `package:chat_context_menu/src/...`.
`lib/` is built on `package:flutter/widgets.dart` with official `CupertinoIcons` (`package:cupertino_ui/cupertino_ui.dart` / `cupertino_icons`) and **zero `material_ui` dependency**.

```dart
import 'package:chat_context_menu/chat_context_menu.dart';
```

This skill covers `ChatContextMenu`, `ChatContextMenu.builder`,
`ChatContextMenuGroupController`, `ChatContextMenuController`,
`ChatContextMenuTheme`, `ChatContextMenuPanel`, `ChatContextMenuReactionBar`,
and shared config/enum/shape types. For selectable rich text, use
`chat-context-menu-selectable-text`.

## Rules

* **Zero-intrusion default constructor**: Wrap any interactive child (`FilledButton`, `IconButton`, `InkWell`, or bubble with inner buttons) directly via `ChatContextMenu(child: ..., actions: ..., menuBuilder: ...)`. No need to modify child callbacks.
* **Gesture conflict control**: Configure `triggerConfig: ChatContextMenuTriggerConfig(...)` (`enableLongPress`, `enableSecondaryTap`, `enableTap`, `enableDoubleTap`, `childHitBehavior`).
  * `ChatContextMenuChildHitBehavior.menuFirst` (default): enabled menu triggers win over child gestures of the same type; disabled triggers (e.g. single tap by default) pass through to child buttons cleanly. Innermost nested `ChatContextMenu` wins automatically.
  * `ChatContextMenuChildHitBehavior.childFirst`: interactive child gestures enter the arena first.
  * Use `ChatContextMenuTriggerConfig.tap()` when wrapping a tap-triggered `IconButton` in an `AppBar`.
* **10,000+ chat lists (zero idle memory)**: Never create per-item `ChatContextMenuController` instances inside `ListView.builder`. Use a single page-level `ChatContextMenuGroupController` and pass `tag: message.id` + `groupController: _groupController` on each `ChatContextMenu`.
* **Manual trigger mode**: Use `ChatContextMenu.builder(anchorBuilder: (context, showMenu, hideMenu) => ..., menuBuilder: ...)` when you want to invoke `showMenu` / `hideMenu` manually.
* **Built-in panels, cascading & inline submenus**: Pass `actions: List<ChatContextMenuAction>` (supports `subActions`, `badge`, `shortcutLabel`, `isDestructive`) and/or `reactions: List<ChatContextMenuReaction>`. Control submenu style globally via `panelTheme.submenuMode` or per widget via `submenuMode: ChatContextMenuSubmenuMode` (`adaptive` default at `600.0` breakpoint: desktop/wide uses lateral `cascading` floating cards with hover debounce, auto left/right flip & multi-level nesting; narrow/mobile uses `inline` immediate-shrink `AnimatedSize` + directional slide/fade + near-edge zero-drift pinning).
* **Global 5-domain sub-themes**: Customize defaults globally via `ChatContextMenuThemeData` sub-themes (`shellTheme`, `panelTheme`, `reactionTheme`, `motionTheme`, `selectionTheme`); nullable widget/style parameters fall back to theme defaults and override them when provided.
* **Barrier cutout, render-layer anchor scale & frosted glass**: Configure `barrierStyle: ChatContextMenuBarrierStyle(barrierColor: ..., excludeAnchorFromBarrier: true, barrierAnchorBorderRadius: ..., barrierBlurSigma: ..., activeAnchorScale: 1.0)` and `style: ChatContextMenuStyle(backdropBlurSigma: ...)`. Non-`1.0` `activeAnchorScale` scales in `RenderMenuTriggerBox` without unmounting `child` and stays 0px-aligned with the barrier cutout.
* **Nested Navigator / clipped desktop pane**: Pass `triggerConfig: const ChatContextMenuTriggerConfig(useRootNavigator: true)`.
* **Animation**: Configure `animationConfig: ChatContextMenuAnimationConfig(animationStyle: ..., duration: ..., transitionsBuilder: ..., submenuTransitionBuilder: ...)`.

## Examples

### Zero-intrusion chat list with `ChatContextMenuGroupController`

```dart
final ChatContextMenuGroupController _groupController = ChatContextMenuGroupController();

ListView.builder(
  itemCount: messages.length,
  itemBuilder: (BuildContext context, int index) {
    final msg = messages[index];
    return ChatContextMenu(
      tag: msg.id,
      groupController: _groupController,
      panelLayout: ChatContextMenuPanelLayout.grid,
      barrierStyle: const ChatContextMenuBarrierStyle(
        barrierColor: Color(0x52000000),
        excludeAnchorFromBarrier: true,
        barrierAnchorBorderRadius: BorderRadius.all(Radius.circular(14)),
        activeAnchorScale: 1.0,
      ),
      animationConfig: const ChatContextMenuAnimationConfig(
        animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
      ),
      reactions: <ChatContextMenuReaction>[
        for (final String emoji in const <String>['👍', '❤️', '😂', '🔥'])
          ChatContextMenuReaction(id: emoji, emoji: emoji, onTap: () => toggleReaction(msg.id, emoji)),
      ],
      actions: <ChatContextMenuAction>[
        ChatContextMenuAction(label: 'Reply', icon: Icons.reply, onPressed: () => reply(msg)),
        ChatContextMenuAction(label: 'Copy', icon: Icons.copy, onPressed: () => copy(msg)),
        ChatContextMenuAction(
          label: 'Delete',
          icon: Icons.delete_outline,
          isDestructive: true,
          onPressed: () => delete(msg),
        ),
      ],
      child: MessageBubble(message: msg),
    );
  },
)
```

### AppBar `IconButton` (tap-triggered)

```dart
ChatContextMenu(
  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
  style: const ChatContextMenuStyle(topPadding: 0),
  actions: <ChatContextMenuAction>[
    ChatContextMenuAction(label: 'Settings', onPressed: openSettings),
  ],
  child: IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
)
```

## References

* Constructor fields, controllers, and theme: [references/wrapper-api.md](references/wrapper-api.md)
* `ChatContextMenuAnimationStyle` and exported `ShapeBorder` types: [references/animation-and-shapes-api.md](references/animation-and-shapes-api.md)
* Typedefs and enums: [references/typedefs-and-enums.md](references/typedefs-and-enums.md)
