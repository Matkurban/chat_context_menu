# chat_context_menu

企业级轻量 Flutter 聊天上下文菜单与高性能可选择富文本套件（`lib/` 基于 `package:flutter/widgets.dart` 与官方 `CupertinoIcons`，完全不依赖 `material`）。

专为即时通讯（IM）、万级消息长列表、桌面多栏嵌套路由与复杂交互气泡打造。

[English Documentation](README.md)

## v5.0.0 核心特性

- **零侵入包裹 Button 与嵌套手势冲突根治**：直接用 `ChatContextMenu(child: AnyButtonOrBubble)` 包裹 `ElevatedButton`、`IconButton`、`InkWell` 或内嵌语音按钮的气泡，无需修改子组件代码。底层通过自定义 `RenderProxyBox`（`RenderMenuTriggerBox`）精确控制手势竞技场入场顺序，支持 `ChatContextMenuChildHitBehavior.menuFirst` / `childFirst` 以及嵌套菜单自动让位给最内层。
- **万级聊天列表零闲置内存开销（Lazy-On-Demand）**：未激活的列表项**零 `Controller`、零 `GestureRecognizer`、零 `TextPainter`、零 `CompositedTransformTarget`（GPU `LeaderLayer`）、零 `FocusNode`/`Shortcuts`、零 `AnimationController`**；仅在用户真正按压/选中某条消息时按需创建，关闭立即释放。
- **页面级单实例 `ChatContextMenuGroupController`**：整页 `ListView.builder` 只需 1 个控制器，通过轻量业务 `tag`（如消息 ID）统一调度 `showMenu(tag)` / `hideActive()` / `activeTag`，仅维持可见挂载项的 `O(visible)` 注册表。
- **开箱即用的企业级 IM 套件**：
  - `ChatContextMenuTheme`（`InheritedTheme`）自动适配系统亮暗主题，并结合 `InheritedTheme.capture` 与干净的 `DefaultTextStyle` 隔离彻底消除纯 `WidgetsApp` 黄色双下划线。
  - 内置 `ChatContextMenuPanel`（`grid` 宫格、`verticalList` 纵向列表、`horizontalBar` 横向工具栏），统一使用官方 `CupertinoIcons`，支持角标、快捷键提示、危险操作配色及 `subActions` 二级子菜单下钻。
  - iOS / Telegram 风格**双层分离悬浮布局**：`ChatContextMenuReactionBar` 作为独立悬浮胶囊栏（自带毛玻璃模糊）与带箭头的 `ChatContextMenuShell` 操作面板分离展示。
  - 支持毛玻璃模糊（`backdropBlurSigma` / `barrierBlurSigma`）、遮罩锚点镂空（`excludeAnchorFromBarrier`）及滚动视口/裁剪祖先求交、锚点按压缩放（`activeAnchorScale`）。
  - `ChatSelectableText` 与 `ChatSelectableText.rich` 富文本选区，支持拖拽手柄、移动端 `RawMagnifier` 放大镜、边缘自动滚动、鼠标拖拽/双击/三击/右键、桌面 `Ctrl/Cmd+C` / `Ctrl/Cmd+A` / `Escape` 快捷键，全面消除空指针与生命周期崩溃。
  - 保留 `ChatContextMenu.builder(anchorBuilder: (context, showMenu, hideMenu) => ...)` 满足手动触发需求。

## 环境要求

- Dart SDK: `^3.13.0`
- Flutter: `>=3.47.0`

## 安装

```yaml
dependencies:
  chat_context_menu: ^5.0.0
```

```dart
import 'package:chat_context_menu/chat_context_menu.dart';
```

## Agent Skills

本包随附覆盖 v5.0.0 API 的 Agent Skills，在依赖了 `chat_context_menu` 的项目中执行以下命令安装：

```bash
dart run skills@ get --all
```

## 快速开始

### 1. 零侵入包裹按钮与聊天气泡

```dart
ChatContextMenu(
  actions: <ChatContextMenuAction>[
    ChatContextMenuAction(label: '回复', icon: Icons.reply, onPressed: onReply),
    ChatContextMenuAction(label: '复制', icon: Icons.copy, onPressed: onCopy),
    ChatContextMenuAction(
      label: '删除',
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
    activeAnchorScale: 1.0, // 如需按压缩放可显式设为 0.96 等，镂空洞与原组件渲染层同步缩放
  ),
  animationConfig: const ChatContextMenuAnimationConfig(
    animationStyle: ChatContextMenuAnimationStyle.cupertinoSheet,
  ),
  child: FilledButton(
    onPressed: onTapBubble, // 默认长按/右键触发菜单，单击自动放行给子按钮！
    child: const Text('单击或长按我'),
  ),
)
```

对于单击触发的按钮（如 `AppBar` 中的 `IconButton`），使用 `ChatContextMenuTriggerConfig.tap()`：

```dart
ChatContextMenu(
  triggerConfig: const ChatContextMenuTriggerConfig.tap(),
  style: const ChatContextMenuStyle(topPadding: 0),
  actions: <ChatContextMenuAction>[
    ChatContextMenuAction(label: '设置', onPressed: openSettings),
  ],
  child: IconButton(
    onPressed: () {}, // menuFirst 单击胜出，子按钮不会误触
    icon: const Icon(Icons.more_vert),
  ),
)
```

### 2. 万级消息聊天列表（页面级 `ChatContextMenuGroupController`）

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
        ChatContextMenuAction(label: '复制', onPressed: () => copy(messageId)),
      ],
      child: MessageBubble(id: messageId),
    );
  },
);

// 随时按 tag 远程打开或关闭指定消息菜单：
_groupController.showMenu('msg_42');
_groupController.hideActive();
```

### 3. 手动触发模式（`ChatContextMenu.builder`）

```dart
ChatContextMenu.builder(
  menuBuilder: (BuildContext context, VoidCallback hideMenu) {
    return GestureDetector(onTap: hideMenu, child: const Text('关闭'));
  },
  anchorBuilder: (BuildContext context, VoidCallback showMenu, VoidCallback hideMenu) {
    return GestureDetector(onLongPress: showMenu, child: const Text('自定义触发'));
  },
)
```

### 4. 可选择纯文本与富文本（`ChatSelectableText` / `ChatSelectableText.rich`）

```dart
ChatSelectableText.rich(
  const TextSpan(
    text: '查看 ',
    children: <InlineSpan>[
      TextSpan(text: '@Alice', style: TextStyle(fontWeight: FontWeight.w700)),
      TextSpan(text: ' — 支持手柄、放大镜、鼠标拖拽、双击选词、三击选段与 Ctrl+C。'),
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
        ChatContextMenuAction(label: '复制', onPressed: () => copy(selectedText)),
        ChatContextMenuAction(label: '全选', autoDismiss: false, onPressed: selectAll),
      ],
    );
  },
)
```

### 5. 全局主题与五大分域子主题（`ChatContextMenuTheme`）

所有外壳、面板、回应栏、动效与可选择文本默认属性均已收归 `ChatContextMenuThemeData` 下的五大不可变子主题（`shellTheme`、`panelTheme`、`reactionTheme`、`motionTheme`、`selectionTheme`），组件单点传参仍可按需覆盖：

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
      backLabel: '返回',
      autofocusFirstItem: false,
    ),
    reactionTheme: const ChatContextMenuReactionThemeData(
      hoverScale: 1.25,
      moreButtonSemanticLabel: '更多回应',
    ),
    motionTheme: const ChatContextMenuMotionThemeData(
      submenuTransitionDuration: Duration(milliseconds: 220),
      submenuSizeDuration: Duration(milliseconds: 220),
      submenuSlideOffset: 0.08,
    ),
    selectionTheme: const ChatContextMenuSelectionThemeData(
      copyLabel: '复制',
      selectAllLabel: '全选',
    ),
  ),
  child: MyApp(),
)
```

### 6. 二级子菜单模式（`adaptive` / `cascading` / `inline`）、即时同步形变与渲染层缩放

- **子菜单呈现模式（`ChatContextMenuSubmenuMode`）**：通过 `ChatContextMenuPanelThemeData.submenuMode` 全局配置（默认 `adaptive`，断点 `600.0`）或组件级 `submenuMode` 单点覆写。宽屏/桌面（`cascading`）下父面板保持可见，侧边弹出无箭头圆角独立子菜单（支持无限级嵌套 `A → B → C`、桌面鼠标悬停防抖展开/收起、视口左右智能翻转与 `Escape` 逐级关闭）；移动端窄屏（`inline`）下原地切换并从 `t = 0ms` 与方向滑移淡变完全同步收放，且近边零漂移钉固。
- **渲染层锚点与镂空洞全链路同步缩放**：`activeAnchorScale` 默认为 `1.0`（原组件不缩水）。当显式配置 `!= 1.0` 时，直接在 `RenderMenuTriggerBox` 渲染层缩放（绝不卸载重建 `child` 子树），并与 `HoleModalBarrier`、`HoleModalDismissScrim` 及菜单锚点坐标共用同一条动画曲线，任意倍率下 0 像素缝隙。

## 核心配置对象一览

| 类型 | 职责 |
| --- | --- |
| `ChatContextMenuThemeData` | 全局主题入口，聚合 `shellTheme`、`panelTheme`、`reactionTheme`、`motionTheme` 与 `selectionTheme` 五大子主题。 |
| `ChatContextMenuTriggerConfig` | 触发手势开关（长按/右键/单击/双击）、`childHitBehavior`（`menuFirst` / `childFirst`）、触觉反馈与启用开关，内置 `.tap()` / `.all()` / `.disabled()` 预设。 |
| `ChatContextMenuStyle` | 单点覆盖背景色、圆角、内边距、阴影、箭头宽高、间距、边缘留白、毛玻璃模糊度 `backdropBlurSigma`、描边与布局约束（留空自动继承 `shellTheme`）。 |
| `ChatContextMenuBarrierStyle` | 遮罩颜色、点击关闭、遮罩模糊 `barrierBlurSigma`、锚点镂空 `excludeAnchorFromBarrier`、镂空圆角与激活态锚点缩放 `activeAnchorScale`。 |
| `ChatContextMenuAnimationConfig` | 动画风格（`scaleFade` / `cupertinoSheet` / `none`）、时长覆写、6 参数路由过渡构建器及单点 `submenuTransitionBuilder`。 |
| `ChatSelectableSelectionStyle` | 选区高亮色、手柄颜色与尺寸、移动端放大镜开关/尺寸/倍率及边缘自动滚动参数（留空自动继承 `selectionTheme`）。 |

## v4.x → v5.0.0 破坏性升级指南

- `ChatContextMenuWrapper` 升级为 `ChatContextMenu`（直接包裹 `child:`，内置零冲突手势触发）与 `ChatContextMenu.builder(anchorBuilder: ..., menuBuilder: ...)`（保留手动触发模式）。
- 原本扁平的样式、遮罩与动画参数统一收敛为 `style`（`ChatSelectableText` 中为 `menuStyle`）、`barrierStyle`、`animationConfig`、`triggerConfig` 与 `selectionStyle`。
- 移除未使用的 `MobileTriggerMode` 与 `DesktopTriggerMode`，改用 `ChatContextMenuTriggerConfig` 与 `ChatContextMenuChildHitBehavior`。
- `lib/` 移除 `material_ui` 以及已废弃的 `flutter/material.dart` / `flutter/cupertino.dart` 导入，核心组件基于 `package:flutter/widgets.dart` 构建，并按需仅引入 `package:cupertino_ui/cupertino_ui.dart` 的 `CupertinoIcons`。
