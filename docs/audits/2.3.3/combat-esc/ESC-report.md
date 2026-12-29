# 无限副本手册 · 战斗中 ESC 关不掉地图、角色面板

**优先检查装备模块的 `BagArrow.lua → NativeFrames()`。** 在无限服 1.60.1.71619 的离线回放中，手册先初始化原生背包缓存后，即使手册和背包都隐藏，战斗中连续两次 ESC 都会触发原生拒绝，脱战后同一面板立即能关。只加载装备模块这一份文件及必要的命名空间与配置桩也能复现。

现有玩家反馈缺少同次战斗的污染日志。本次结果证明这条路径足以在模拟环境中造成现象，尚不能确认每位玩家的首个污染来源。离线诊断期间未改动客户端、存档或插件源码。

[资料目录](README.md) · [修复建议与验收清单](repair-notes.md) · [面板回放](matrix.csv) · [按键回放](keyboard.csv) · [调用栈](trace.txt)

## 玩家可以先做的对照

1. 保持背包模式、其他插件和皮肤不变。先在脱战状态重载界面，保持手册、背包和菜单关闭。进入安全可控的战斗，停止施法和选取法术目标，分别打开地图、角色面板，各按两次 ESC，记录第一次和第二次结果。脱战后再试。
2. 脱战后，在手册的 **设置 → 功能 → 模块加载** 同时关闭 **装备库** 和 **BIS 配装**，执行 `/reload`。这会临时停用两项功能和关联的背包标记。两项共用 `DungeonsForeverGear`，保留其中任意一项仍会加载。可用 `/run print(C_AddOns.IsAddOnLoaded("DungeonsForeverGear"))` 确认两项返回值都为 false。按第一步复测。
3. 恢复原开关并再次重载，确认能否再次触发。若停用后仍会卡住，再让玩家只保留手册的必需组件做对照，并检查 ESC 是否绑定到 `TOGGLEGAMEMENU`。不要在游戏里从插件或宏调用原生背包枚举器来测试，它本身可能改变结果。
4. 若需要日志，记录当前日志级别，脱战时执行 `/console taintLog 2` 后 `/reload`，从登录开始复现一次。记下时间、手册版本、是否合并背包、是否有钥匙链，测试后恢复原级别（通常为 `/console taintLog 0`），正常退出以便日志落盘。仅提供 `_forever_/Logs/taint.log` 中对应时段及更早首次涉及 `BagArrow.lua`、`containerFrames`、`InitializeEnumerateContainerFrames`、`CloseAllBags`、`HideUIPanel` 的片段，先去掉个人信息。原生保护检查可能直接返回，日志也可能没有完整调用栈。[日志说明](https://warcraft.wiki.gg/wiki/CVar_taintLog)

## 回放证据

以下均为独立进程，每行的失败数表示有原生保护拒绝的场景数。相同条件下，成功关闭后会重新打开再按第二次，失败后保持原窗再按。所有用例都会在非战斗状态再试一次。

| 条件 | 出现战斗拒绝 / 场景数 |
|---|---:|
| 空缓存、分离背包、原代码，包含加皮肤前的备份 | 15 / 15 |
| 同条件，只加载 BagArrow 和最小运行环境 | 6 / 6 |
| 原生先建缓存，装备模块随后运行，分离背包 | 0 / 15 |
| 切换背包模式清空缓存，装备模块先重建，最终为分离背包 | 15 / 15 |
| 关闭箭头和金币标记，空缓存、分离背包 | 12 / 12 |
| 只保留装备库或只保留 BIS，空缓存、分离背包 | 各 12 / 12 |
| 同样的 258 组配对场景，原代码 | 204 / 258 |
| 同样的 258 组配对场景，仅改为按名称读取框体 | 0 / 258 |
| 两个入口都关，跳过装备模块 | 0 / 162 |

**统计范围** 为 810 组面板回放和 10 组主窗口按键时序回放。表格有交叉，包含非战斗对照、施法先消耗一次 ESC 等情形，不能据此估算玩家发生率。所有面板回放最后的非战斗关闭均成功。CSV 中 `blocked` 表示面板仍显示且原生拒绝函数被调用，`consumed` 表示本次由停止施法优先处理，`closed` 表示目标已隐藏。

**合并背包存在条件差异。** 在先完成背包设置、随后由手册建缓存的模型里，只处理四个常规合并包时 0/12 触发。额外执行单独的钥匙链关包时 15/15 触发。模拟额外非合并包也会触发。若把背包设置事件推迟到污染之后，设置字段本身也可能受影响。客户端实际事件顺序和钥匙链状态需要实机确认。切换背包模式不能保证规避。

## 给维护者的代码定位

1. 登录时，[BagArrow.lua 的 PLAYER_LOGIN 分支](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L1225-L1244) 绑定成功后调用 `A.Refresh()`。模块初次加载或收到背包更新等事件时还会通过 `A.Revalidate()` 另行安排刷新。详见 [两条刷新路径](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L741-L789)。这两条路径都可经 `IsBagOpen → NativeOpen → NativeFrames` 调用 [原生枚举器](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L329-L355)。关闭标记仍会检查背包。另一个调用方是第 628 行的 `NativeScan`。2.2.87 对应 [第 92–108 行](https://github.com/ayuanbro/DungeonsForever/blob/b4d64008c55567f2903c4109f881c2c406f39364/DungeonsForeverGear/Core/BagArrow.lua#L92-L108)，原版备份和皮肤版这份文件的 SHA-256 完全相同。
2. 71619 的 `Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua` 第 2332–2381 行会在首次枚举时写入闭包缓存 `containerFrames` 和 `bagFrames`。第 2444–2449、2474–2500 行的设置事件会清空缓存。插件在空缓存上首次调用，就可能把其执行来源留在原生缓存里。[污染传播机制](https://warcraft.wiki.gg/wiki/Secure_Execution_and_Tainting)
3. `Bindings_Camelot.xml` 第 1169–1170 行进入 `ToggleGameMenu`。原生 `Blizzard_UIParentPanelManager/Shared/UIParentPanelManager.lua` 第 1175–1190 行先执行 `CloseAllBags()`。即使背包全关，`ContainerFrame.lua` 第 2282–2306、349–366、2416–2422 行仍可能通过 `CloseBag_Individual → ContainerFrameUtil_GetShownFrameForID` 读取该缓存。回放记录到调用前为安全状态，返回后带有装备模块来源。
4. 随后的 `CloseWindows → CloseSingleWindow → HideUIPanel` 在第 854–861、920–922 行检查战斗状态和 `issecure()`，失败直接返回。第 1141 行已经记录有窗口，ESC 可能被视为已处理。第 1168 行才处理 `UISpecialFrames`。独立跳过关包、只调用 `CloseWindows` 时，同一目标能关闭。原生 `ChatFrameUtil.lua` 第 317–320 行首次提示后替换为空函数，重复按键可能没有新消息。回放以记录器统计每次拒绝，计数不等同于屏幕弹出的消息数。

**建议最小改动。** 在测试分支只改 `NativeFrames()`，去掉调用 `ContainerFrameUtil_EnumerateContainerFrames()` 的分支。沿用已有按名称读取的方式，读取 `ContainerFrameCombinedBags` 及 `ContainerFrame1` 至 `NUM_CONTAINER_FRAMES`，跳过缺失项，并保留数量缺失时的回退。两个调用方一起覆盖。原来的 `pcall` 无法隔离污染，单加战斗判断也挡不住登录时写入。不要改写原生关窗函数。正式合入前还需实测背包标记、合并与分离切换、钥匙链、战斗中拾取和切换皮肤。

**次要按键时序。** [MainFrame.lua 第 34–75 行](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForever/Core/MainFrame.lua#L34-L75) 在脱战按 ESC 关闭手册设置时会暂时关闭按键传递。若下一帧恢复前进战，恢复函数提前返回。5 组进战抢先的回放均保留 false，5 组先恢复的对照均为 true。此时主窗还显示，战斗中再按 ESC 可以隐藏它。这条路径不能解释手册始终隐藏时的连续失败。这里只验证脚本状态，物理按键分发需在客户端复核。

## 复现资料说明

- 运行环境为 [Elune 4.0](https://github.com/Meorawr/elune/releases/tag/v4.0)，读写污染跟踪开启。仅在进入插件时设置其执行来源，原生缓存、关窗函数和判断均由实际 Lua 逻辑运行。加载背包模块原文件、主窗键盘片段和原生 ESC、背包、面板管理代码。C 接口、框体、计时与事件由模拟器提供。主窗和皮肤测试覆盖选择状态与按键逻辑，未渲染完整界面，也未加载玩家全部插件。
- `matrix.csv` 中 `base` 是无皮肤原版 2.2.87，`live` 是本机 2.2.87 皮肤分支，`master` 是主分支 [2.3.3 版本 89b8f61](https://github.com/ayuanbro/DungeonsForever/commit/89b8f6165c513973525797190e3da387c46f47cf)。`fruit` 指魔兽世界无限皮肤。地图与角色面板按原生 left 区注册，`fullmap` 额外模拟全屏槽位。
- `original` 使用原逻辑，`named` 在隔离测试副本中只按名字读取，`fallback` 仅移除枚举器分支，`alone / aloneSafe` 仅装载装备标记或对应的按名称版本。主插件命名空间和独立模块场景的来源标签会有差异。以具体调用栈为准。
- `trace.txt` 包含 12 组模拟轨迹，第二组是单独加载装备模块，第三组为其对照。`keyboard.csv` 是按键时序结果。`source-hashes.json` 记录所取脚本片段和测试变体的哈希。

## 供维护者复跑

[ESC-evidence.zip](ESC-evidence.zip) 附有诊断时的原始报告、结果与三个测试脚本，不含插件源码、游戏源码或运行程序。复跑时解压到独立的空目录。使用 Python 3.11 或更新版本及 Windows x64 版 Elune 4.0。所有测试变体都只写入测试目录内的 `parts`。

- 将无限服 1.60.1.71619 对应的 UI 源码放入 `native/<一个目录>/Interface/AddOns`，与 Interface 同级放原始 `version.txt`。本次 UI 源码快照为 `2b3f09328bec9bc7ccc08aa3a15090d0307d86ac`。
- 将原仓库 `89b8f61` 的各模块目录放入 `upstream`。另准备 `97235e8` 的皮肤版目录和 `b4d6400` 的原版目录。各目录下面应直接包含 `DungeonsForever` 和 `DungeonsForeverGear`。
- 将 Elune 置于 `elune/elune-4.0-windows-amd64/bin/lua.exe`。本次使用的发行包 SHA-256 为 `7a293ff5124c398c8516b05f7deae552223b48415fcb27ee756661554e2d6646`。
- 在测试目录运行 `python prepare.py "皮肤版目录" "原版目录"`，再执行 `python matrix.py`。脚本会重写该目录下的结果文件，请在副本中复跑。复核单个场景可运行以下命令。

```powershell
.\elune\elune-4.0-windows-amd64\bin\lua.exe -E replay.lua master alone - cold split map trace
.\elune\elune-4.0-windows-amd64\bin\lua.exe -E replay.lua master aloneSafe - cold split map trace
```
