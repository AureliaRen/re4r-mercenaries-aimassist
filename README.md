# Mercenaries Aim Assist (REFramework) / 佣兵模式辅助瞄准

Enables aim assist in The Mercenaries of Resident Evil 4 (2023) by hooking runtime getters. No game files replaced.
通过 hook 运行时 getter 在《生化危机 4 (2023)》佣兵模式里强制开启辅助瞄准。不替换任何游戏文件。

- Nexus Mods: https://www.nexusmods.com/residentevil42023/mods/8549
- 原 mod 致谢 / Original idea: https://www.nexusmods.com/residentevil42023/mods/4953 (HandaQAQ)

![screenshot](screenshot.jpg)

## English

### Why

In The Mercenaries, aim assist is hard-coded OFF: OptionID 68 stays 0 and `PlayerBaseContext.get_IsEnableAimAssist()` returns false. Un-greying the menu option alone does nothing. This mod changes the answer the game reads.

### What it does

- hooks `chainsaw.PlayerBaseContext.get_IsEnableAimAssist()` -> `true`
- hooks `chainsaw.PlayerBaseContext.get_AimAssistType()` -> `LEVEL` (1 = Low, 2 = High)
- writes `LEVEL` into OptionID 68 so the menu shows the same value

### Requirements

- REFramework: https://github.com/praydog/REFramework/releases

### Install

Fluffy Mod Manager: drop the zip into the Mods folder and enable it. Manual: copy `reframework/autorun/mercenaries_aimassist.lua` into `<game dir>\reframework\autorun\`.

### Configuration

Edit the top of `mercenaries_aimassist.lua`:

| Constant | Default | Meaning |
|---|---|---|
| `ENABLE` | `true` | master switch |
| `LEVEL` | `2` | 1 = Low, 2 = High |
| `RETRY` | `30` | retry hook every N frames |

### Log & troubleshooting

Log file: `<game dir>\reframework\data\aimassist_live.txt`. `HOOK OK: ... get_IsEnableAimAssist -> true` means it worked. In-game REFramework menu shows a "Mercenaries Aim Assist" node with hook status.

## 中文

### 原理

佣兵模式里辅助瞄准是写死的关闭：OptionID 68 一直是 0，`PlayerBaseContext.get_IsEnableAimAssist()` 返回 false。只把菜单解灰没有用，这个脚本直接改游戏读到的返回值。

### 做了什么

- hook `chainsaw.PlayerBaseContext.get_IsEnableAimAssist()` 返回 `true`
- hook `chainsaw.PlayerBaseContext.get_AimAssistType()` 返回 `LEVEL`（1 = Low，2 = High）
- 把 `LEVEL` 写进 OptionID 68，菜单显示一致

### 依赖

- REFramework：https://github.com/praydog/REFramework/releases

### 安装

Fluffy 模组管理器：把 zip 丢进 Mods 文件夹并启用。手动：把 `reframework/autorun/mercenaries_aimassist.lua` 复制到 `<游戏目录>\reframework\autorun\`。

### 配置

改 `mercenaries_aimassist.lua` 顶部：`ENABLE = true` 总开关；`LEVEL = 2`（1 低 / 2 高）；`RETRY = 30` 每 30 帧重试 hook。

### 日志与排查

日志：`<游戏目录>\reframework\data\aimassist_live.txt`。看到 `HOOK OK: ... get_IsEnableAimAssist -> true` 就是生效了。游戏内 REFramework 菜单里有 "Mercenaries Aim Assist" 面板看状态。

## Credits / 致谢

- Thanks to HandaQAQ for the original "Unlock Aim Assist in Professional" idea (https://www.nexusmods.com/residentevil42023/mods/4953). This mod is independent and contains none of that mod's files.
- 感谢 HandaQAQ 的《Unlock Aim Assist in Professional》提供的思路；本 mod 独立实现，不含原 mod 的任何文件。
- REFramework by praydog.

## License

MIT
