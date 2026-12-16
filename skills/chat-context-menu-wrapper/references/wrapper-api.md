# ChatContextMenu API (v5.0.0)

Source of truth: `lib/src/widgets/chat_context_menu.dart`.
Exported from `package:chat_context_menu/chat_context_menu.dart`.

## Constructors

### Default declarative constructor (`ChatContextMenu`)

```dart
const ChatContextMenu({
  super.key,
  required Widget child,
  this.actions,
  this.reactions,
  this.panelLayout = ChatContextMenuPanelLayout.grid,
  this.gridCrossAxisCount = 4,
  this.onMoreReactionsTap,
  this.menuBuilder,
  this.style = const ChatContextMenuStyle(),
  this.barrierStyle = const ChatContextMenuBarrierStyle(),
  this.animationConfig = const ChatContextMenuAnimationConfig(),
  this.triggerConfig = const ChatContextMenuTriggerConfig.chatDefault(),
  this.tag,
  this.groupController,
  this.controller,
  this.onOpen,
  this.onClose,
});
```

### Manual trigger constructor (`ChatContextMenu.builder`)

```dart
const ChatContextMenu.builder({
  super.key,
  required ContextMenuAnchorBuilder anchorBuilder,
  this.actions,
  this.reactions,
  this.panelLayout = ChatContextMenuPanelLayout.grid,
  this.gridCrossAxisCount = 4,
  this.onMoreReactionsTap,
  this.menuBuilder,
  this.style = const ChatContextMenuStyle(),
  this.barrierStyle = const ChatContextMenuBarrierStyle(),
  this.animationConfig = const ChatContextMenuAnimationConfig(),
  this.triggerConfig = const ChatContextMenuTriggerConfig(
    enableLongPress: false,
    enableSecondaryTap: false,
    enableTap: false,
    enableDoubleTap: false,
  ),
  this.tag,
  this.groupController,
  this.controller,
  this.onOpen,
  this.onClose,
});
```

## Controllers

* `ChatContextMenuGroupController` (recommended for lists): single page-level instance with `showMenu(Object tag, {Offset? pointerGlobalPosition})`, `hideMenu()`, `isOpen(Object tag)`, `activeTag`, `mountedTagCount`.
* `ChatContextMenuController` (single-widget use): `show({Offset? pointerGlobalPosition})`, `hide()`, `toggle()`, `isOpen`.
* `ChatContextMenuCoordinator`: global mutual exclusion (`ChatContextMenuCoordinator.instance.dismissActive()`).

## Configuration Objects

* `ChatContextMenuTriggerConfig`: `enableLongPress`, `enableSecondaryTap`, `enableTap`, `enableDoubleTap`, `childHitBehavior` (`menuFirst` / `childFirst`), `enableHapticFeedback`, `useRootNavigator`, `requestFocus`, `closeOthersOnOpen`, `hitTestBehavior`. Presets: `.chatDefault()`, `.tap()`, `.all()`.
* `ChatContextMenuStyle`: `axis` (`Axis.vertical`), `positionMode` (`ChatContextMenuPositionMode.outside`), `backgroundColor`, `borderRadius`, `border`, `padding`, `shadows`, `arrowHeight` (`8.0`), `arrowWidth` (`12.0`), `spacing` (`6.0`), `horizontalMargin` (`10.0`), `topPadding` (`56.0`), `menuConstraints`, `layoutConstraints`, `backdropBlurSigma` (`0.0`).
* `ChatContextMenuBarrierStyle`: `barrierColor`, `barrierDismissible` (`true`), `barrierBlurSigma` (`0.0`), `excludeAnchorFromBarrier` (`false`), `barrierAnchorPadding`, `barrierAnchorBorderRadius`, `activeAnchorScale` (`1.0`).
* `ChatContextMenuAnimationConfig`: `animationStyle` (`scaleFade` / `cupertinoSheet` / `none`), `duration`, `reverseDuration`, `transitionsBuilder`.
* `ChatContextMenuTheme` / `ChatContextMenuThemeData`: `InheritedTheme` with `.light()`, `.dark()`, and `ChatContextMenuTheme.resolve(context)`.

## Built-in UI Widgets & Models

* `ChatContextMenuAction`: `id`, `label`, `icon`, `onPressed`, `isDestructive`, `enabled`, `autoDismiss`, `shortcutLabel`, `badge`, `subActions`.
* `ChatContextMenuReaction`: `id`, `emoji`, `icon`, `isSelected`, `onTap`, `semanticsLabel`.
* `ChatContextMenuPanel`: renders `actions` in `grid` / `verticalList` / `horizontalBar` with automatic `subActions` drill-down navigation and optional `autofocusFirstItem` (inherits `ChatContextMenuPanelThemeData.autofocusFirstItem`, default `false`).
* `ChatContextMenuReactionBar`: renders `reactions` + optional `onMoreTap`.
* `ChatContextMenuShell`: renders the arrowed `ShapeBorder` container with optional `backdropBlurSigma` frosted glass.
