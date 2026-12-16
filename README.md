# chat_context_menu

An enterprise-grade, lightweight Flutter context menu and high-performance selectable rich text package built on `package:flutter/widgets.dart` with official `CupertinoIcons` (`cupertino_ui` / `cupertino_icons`) — zero `material` dependency in `lib/`.

Designed for IM apps, 10,000+ message chat lists, desktop multi-pane apps, and rich interactive bubbles.

[中文文档](README_ZH.md)

## Highlights (v5.0.0)

- **Zero-Intrusion Button & Nested Gesture Support**: Wrap any `ElevatedButton`, `IconButton`, `InkWell`, or bubble with inner buttons directly in `ChatContextMenu(child: ...)`. A custom `RenderProxyBox` (`RenderMenuTriggerBox`) controls gesture arena entry order (`ChatContextMenuChildHitBehavior.menuFirst` / `childFirst`) and automatically yields to the innermost nested `ChatContextMenu`.
- **Zero-Idle-Memory for 10,000+ Chat Lists**: Idle list items allocate **zero** `GestureRecognizer`, **zero** `TextPainter`, **zero** `CompositedTransformTarget` (GPU `LeaderLayer`), **zero** `FocusNode`/`Shortcuts`, and **zero** `AnimationController`. Everything is created lazily on demand and disposed on close.
- **Page-Level `ChatContextMenuGroupController`**: Control an entire `ListView.builder` with a single controller keyed by lightweight message `tag` (`showMenu(tag)`, `hideActive()`, `activeTag`), keeping `O(visible mounted)` memory.
- **Enterprise IM Suite Built In**:
  - `ChatContextMenuTheme` (`InheritedTheme`) with automatic light/dark resolution, host theme capture (`InheritedTheme.capture`), and clean `DefaultTextStyle` isolation.
  - Built-in `ChatContextMenuPanel` (`grid`, `verticalList`, `horizontalBar`) with official `CupertinoIcons`, badges, shortcut hints, destructive styling, and drill-down `subActions`.
  - iOS/Telegram-style **split dual-layer floating layout**: `ChatContextMenuReactionBar` floats as an independent pill bar with its own frosted-glass blur, separated from the arrowed `ChatContextMenuShell` action panel.
  - Frosted glass (`backdropBlurSigma`), modal barrier blur (`barrierBlurSigma`), anchor cutout (`excludeAnchorFromBarrier`) with scroll viewport & clip ancestor intersection, and anchor press scale (`activeAnchorScale`).
  - `ChatSelectableText` & `ChatSelectableText.rich` with drag handles, mobile `RawMagnifier`, edge auto-scroll, mouse drag / double-click / triple-click / right-click, desktop `Ctrl/Cmd+C` / `Ctrl/Cmd+A` / `Escape`, and zero-NPE lifecycle guards.
  - Legacy `.builder(anchorBuilder: (context, showMenu, hideMenu) => ...)` constructor retained for custom manual triggers.

## Requirements

- Dart SDK: `^3.13.0`
- Flutter: `>=3.47.0`

## Installation

```yaml
dependencies:
  chat_context_menu: ^5.0.0
```

```dart
import 'package:chat_context_menu/chat_context_menu.dart';
```

## Agent Skills

This package ships Agent Skills covering `ChatContextMenu` and `ChatSelectableText` (v5.0.0). Install them in any project depending on `chat_context_menu`:

```bash
dart run skills@ get --all
```

## Quick Start

### 1. Zero-Intrusion Wrapping (Buttons & Bubbles)

```dart
ChatContextMenu(
  actions: <ChatContextMenuAction>[
    ChatContextMenuAction(label: 'Reply', icon: Icons.reply, onPressed: onReply),
    ChatContextMenuAction(label: 'Copy', icon: Icons.copy, onPressed: onCopy),
    ChatContextMenuAction(
      label: 'Delete',
      icon: Icons.delete_outline,
      isDestructive: true,
      onPressed: onDelete,
    ),
  ],
  reactions: <ChatContextMenuReaction>[
    for (final String emoji in const <String>['👍', '❤️', '😂', '🔥'])
      ChatContextMenuReaction(id: emoji, emoji: emoji, onTap: () => onReact(emoji)),
  ],
  barrierStyle: const ChatContextMenuBarrierStyle(
    barrierColor: Color(0x52000000),
    excludeAnchorFromBarrier: true,
    barrierAnchorBorderRadius: BorderRadius.all(Radius.circular(14)),
    activeAnchorScale: 1.0, // Set < 1.0 (e.g. 0.96) for render-layer synced anchor & cutout scaling
  ),
  animationConfig: const ChatContextMenuAnimationConfig(
    animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
  ),
  child: FilledButton(
    onPressed: onTapBubble, // Still works normally when trigger is long-press / right-click!
    child: const Text('Tap or Long-Press Me'),
  ),
)
```

For tap-triggered buttons (e.g. an `AppBar` `IconButton`), use `ChatContextMenuTriggerConfig.tap()`:

```dart
ChatContextMenu(
  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
  style: const ChatContextMenuStyle(topPadding: 0),
  actions: <ChatContextMenuAction>[
    ChatContextMenuAction(label: 'Settings', onPressed: openSettings),
  ],
  child: IconButton(
    onPressed: () {}, // Safely suppressed because menuFirst tap wins the arena
    icon: const Icon(Icons.more_vert),
  ),
)
```

### 2. High-Performance 10,000-Item Chat List (`ChatContextMenuGroupController`)

```dart
final ChatContextMenuGroupController _groupController = ChatContextMenuGroupController();

ListView.builder(
  itemCount: 10000,
  itemBuilder: (BuildContext context, int index) {
    final String messageId = 'msg_$index';
    return ChatContextMenu(
      tag: messageId,
      groupController: _groupController,
      actions: <ChatContextMenuAction>[
        ChatContextMenuAction(label: 'Copy', onPressed: () => copy(messageId)),
      ],
      child: MessageBubble(id: messageId),
    );
  },
);

// Programmatically open or close any visible message:
_groupController.showMenu('msg_42');
_groupController.hideActive();
```

### 3. Manual Trigger Mode (`ChatContextMenu.builder`)

```dart
ChatContextMenu.builder(
  menuBuilder: (BuildContext context, VoidCallback hideMenu) {
    return GestureDetector(onTap: hideMenu, child: const Text('Close'));
  },
  anchorBuilder: (BuildContext context, VoidCallback showMenu, VoidCallback hideMenu) {
    return GestureDetector(onLongPress: showMenu, child: const Text('Custom Trigger'));
  },
)
```

### 4. Selectable Plain & Rich Text (`ChatSelectableText` / `ChatSelectableText.rich`)

```dart
ChatSelectableText.rich(
  const TextSpan(
    text: 'Check ',
    children: <InlineSpan>[
      TextSpan(text: '@Alice', style: TextStyle(fontWeight: FontWeight.w700)),
      TextSpan(text: ' — supports drag handles, magnifier, mouse drag, double/triple click & Ctrl+C.'),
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
        ChatContextMenuAction(label: 'Copy', onPressed: () => copy(selectedText)),
        ChatContextMenuAction(label: 'Select All', autoDismiss: false, onPressed: selectAll),
      ],
    );
  },
)
```

### 5. Global Theming & 5 Domain Sub-Themes (`ChatContextMenuTheme`)

All visual, layout, reaction bar, motion, and selectable-text defaults can be customized globally via `ChatContextMenuThemeData` and its 5 immutable sub-themes (`shellTheme`, `panelTheme`, `reactionTheme`, `motionTheme`, `selectionTheme`), while still allowing per-widget overrides:

```dart
ChatContextMenuTheme(
  data: ChatContextMenuThemeData.dark().copyWith(
    borderRadius: const BorderRadius.all(Radius.circular(14)),
    shellTheme: const ChatContextMenuShellThemeData(
      padding: EdgeInsets.all(10),
      backdropBlurSigma: 12,
    ),
    panelTheme: const ChatContextMenuPanelThemeData(
      gridCrossAxisCount: 4,
      backLabel: 'Back',
      autofocusFirstItem: false,
    ),
    reactionTheme: const ChatContextMenuReactionThemeData(
      hoverScale: 1.25,
      moreButtonSemanticLabel: 'More reactions',
    ),
    motionTheme: const ChatContextMenuMotionThemeData(
      submenuTransitionDuration: Duration(milliseconds: 220),
      submenuSizeDuration: Duration(milliseconds: 220),
      submenuSlideOffset: 0.08,
    ),
    selectionTheme: const ChatContextMenuSelectionThemeData(
      copyLabel: 'Copy',
      selectAllLabel: 'Select All',
    ),
  ),
  child: MyApp(),
)
```

### 6. Submenu Modes (`adaptive` / `cascading` / `inline`), Synced Morphing & Anchor Scaling

- **Submenu presentation (`ChatContextMenuSubmenuMode`)**: Configure globally via `ChatContextMenuPanelThemeData.submenuMode` (default `adaptive`, breakpoint `600.0`) or per widget via `submenuMode`. On wide/desktop viewports (`cascading`), parent menus stay visible while arrowless rounded submenus cascade laterally (`A → B → C`) with desktop hover debounce, viewport left/right auto-flipping, and sequential `Escape` closing. On compact/mobile viewports (`inline`), `subActions` drill down in place with immediate `t = 0ms` `AnimatedSize` morphing, directional RTL-safe slide/fade, and near-edge zero-drift pinning.
- **Render-layer anchor & cutout scaling**: `activeAnchorScale` defaults to `1.0` (no unintended shrinking). When set to `!= 1.0`, scaling is painted directly in `RenderMenuTriggerBox` (never unmounting `child`) and synchronized per frame with `HoleModalBarrier`, `HoleModalDismissScrim`, and menu anchor coordinates for zero-gap alignment.

## Key Configuration Objects

| Type | Purpose |
| --- | --- |
| `ChatContextMenuThemeData` | Global theme hosting `shellTheme`, `panelTheme`, `reactionTheme`, `motionTheme`, and `selectionTheme`. |
| `ChatContextMenuTriggerConfig` | Trigger gestures (`enableLongPress`, `enableSecondaryTap`, `enableTap`, `enableDoubleTap`), `childHitBehavior` (`menuFirst` / `childFirst`), `enableHapticFeedback`, `enabled`. Presets: `.tap()`, `.all()`, `.disabled()`. |
| `ChatContextMenuStyle` | Per-widget overrides for `backgroundColor`, `borderRadius`, `padding`, `shadows`, `arrowWidth`, `arrowHeight`, `spacing`, `horizontalMargin`, `topPadding`, `backdropBlurSigma`, `border`, `menuConstraints`, `layoutConstraints` (`null` inherits `shellTheme`). |
| `ChatContextMenuBarrierStyle` | `barrierColor`, `barrierDismissible`, `barrierBlurSigma`, `excludeAnchorFromBarrier`, `barrierAnchorBorderRadius`, `activeAnchorScale`. |
| `ChatContextMenuAnimationConfig` | `animationStyle` (`scaleFade`, `cupertinoSheet`, `none`), `duration`, `transitionsBuilder`, and per-widget `submenuTransitionBuilder`. |
| `ChatSelectableSelectionStyle` | `selectionColor`, `handleColor`, `handleSize`, `enableMagnifier`, `magnifierSize`, `magnifierMagnification`, `autoScrollEdgeExtent`, `autoScrollSpeed` (`null` inherits `selectionTheme`). |

## Migrating from v4.x to v5.0.0

- `ChatContextMenuWrapper` is replaced by `ChatContextMenu` (declarative `child:` with built-in zero-conflict triggers) and `ChatContextMenu.builder(anchorBuilder: ..., menuBuilder: ...)` (manual trigger callback).
- Flat visual/barrier/animation parameters on `ChatContextMenu` and `ChatSelectableText` are grouped into `style` (`menuStyle` on `ChatSelectableText`), `barrierStyle`, `animationConfig`, `triggerConfig`, and `selectionStyle`.
- Unused `MobileTriggerMode` and `DesktopTriggerMode` enums are replaced by `ChatContextMenuTriggerConfig` and `ChatContextMenuChildHitBehavior`.
- `lib/` removes `material_ui` and deprecated `flutter/material.dart` / `flutter/cupertino.dart` imports; core widgets run on `package:flutter/widgets.dart` and import only `CupertinoIcons` from `package:cupertino_ui/cupertino_ui.dart`.
