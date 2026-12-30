# 2.3.8 取证与隔离验证

[审计结论](README.md) · [离线对照](simulation.md)

## 给遇到弹窗的玩家

**最有用的材料是第一次弹窗的时间、被禁函数名和当时的操作。** 先保证角色安全。想保留本次会话时，点“忽略”，不要先点禁用或重载。注明物品实际上有没有生效，以及报错发生在悬停、右键还是使用之后。

如果客户端允许使用 `/dump`，首次触发后分别执行，保存结果。若命令不可用，跳过即可，无需调整客户端脚本安全设置。

```text
/dump DF_NS and DF_NS.BagArrow and DF_NS.BagArrow.LastForbidden
/dump DungeonsForeverGearDB and DungeonsForeverGearDB.gear and DungeonsForeverGearDB.gear.arrow and DungeonsForeverGearDB.gear.arrow.arrowForbiddenLog
```

第一条返回本次会话最后一次记录的 `fn`、`combat` 和该函数累计次数 `n`。第二条按函数保存 `first`、`last`、`n`、`combat`。`combat` 取最近一次的战斗锁定状态。若首次战斗中弹窗后又在脱战时触发，两次都要各自留图。也可正常退出游戏后，从 `SavedVariables/DungeonsForeverGear.lua` 摘取 `arrowForbiddenLog` 部分。

[事件处理代码](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1435-L1457)只记录归名 `DungeonsForeverGear` 的 `ADDON_ACTION_FORBIDDEN`，其他插件及 `ADDON_ACTION_BLOCKED` 不在其中。函数名不可读时可能显示 `<secret>`。保存表最多收录 20 种名称，满额后的新名称仍可出现在会话记录中。[模块数据库](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/ModuleInit.lua#L11-L11)和[保存入口](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L81-L94)决定记录路径。历史记录可能跨会话保留，需结合时间与次数变化判断。

### 可以直接复制的反馈单

```text
手册主版本 / 客户端完整构建号 / 日期与时区
是否完整更新主插件、Gear 和 Prof / 是否重载过
分包或合并包 / 键鼠或手柄 / 其他背包、评分、提示框插件
第一次弹窗时间 / 当时是否战斗锁定 / 此前大致打过几场
操作顺序 / 物品名称或 ID / 袋号与槽位（知道时再填）
只悬停是否出现 / 右键是否生效 / 是否有正常冷却或使用条件限制
LastForbidden 输出 / 对应函数记录的 first、last、n、combat
脱战再次操作的时间、物品和结果 / 动作条用同物品的结果
重载后的变化 / 有日志时附相关片段
```

请遮盖角色、账号、聊天、路径和其他身份信息。只提供本案相关片段，保留时间、插件名、函数和调用行号。不要提交整个账号目录。

### 能稳定触发时再补日志

1. 先记录现有日志级别。脱战后输入 `/console taintLog 2`，再输入 `/reload`，让日志覆盖登录后的初始化阶段。
2. 保持同一套插件和设置。按原来流程进副本，记下第一次失败及随后脱战操作的时刻。如涉及炉石，选择允许传送且不会影响队伍的场合。战斗内使用当时确实允许使用的物品。
3. 测完恢复原级别，原来关闭时输入 `/console taintLog 0`。正常退出后，在 `_forever_/Logs/taint.log` 中按时间查找被拒函数，保留前后上下文，并向前追最早相关写入或读取。[日志级别说明](https://warcraft.wiki.gg/wiki/CVar_taintLog)
4. 若级别 2 只给出拒绝点，不能反推没有更早的写入。维护者可在目标构建确认支持后，分别短测级别 3 的闭包变量或级别 4 的表字段。避免长期开高等级日志。日志不完整时标记为未取得证据。

## 给维护者的对照方法

### 先确认版本和观察条件

可在单独的预检会话里执行下列查询，再重新载入开始正式测试。[原生 /dump 实现](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_ChatFrameBase/Shared/SlashCommands.lua#L1429-L1439)可能加载 DebugTools，而 [Gear 收到 ADDON_LOADED 会重试挂钩](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1364-L1371)。正式对照期间先复现再取证，不主动调用原生容器枚举器、不调用受保护物品 API、不借用调试库探测客户端。

```text
/dump GetBuildInfo()
/dump C_AddOns.GetAddOnMetadata("DungeonsForever", "Version")
/dump C_AddOns.IsAddOnLoaded("DungeonsForeverGear")
/dump C_AddOns.IsAddOnLoaded("DungeonsForeverProf")
```

- 此次快照[主 TOC](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/DungeonsForever.toc#L13-L13)为 2.3.8，[Gear](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/DungeonsForeverGear.toc#L14-L17)仍为 2.0.3，[Prof](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverProf/DungeonsForeverProf.toc#L14-L14)仍为 2.0.4。主版本也不能排除新旧子目录混装。最好同时核对 `BagArrow.lua` 有记录器，`ProfessionUI.lua` 已移除 `pfCount(C_Item, ...)`。
- [IsAddOnLoaded](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/AddOnsDocumentation.lua#L322-L335)依次返回正在加载或已加载、已加载。主插件按[模块配置](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L389-L399)决定是否[重新启用与加载](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L1792-L1802)子模块。要隔离整个 Gear，同时关闭 `Gear` 和 `Bis` 对应的装备库、BIS 配装页签，重载后核对 Gear 两个结果均为 `false`。
- [手柄模式](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L1093-L1135)会尝试注销原生拒绝通知。记录输入模式，不能单看有没有弹窗。内置记录器在 B、G 两组也会一起消失。所有组统一观察物品效果、弹窗和同一时段的原生日志。没有记录器时将该字段标为“不适用”。

### A–G 隔离顺序

下表为后续方案，本次未制作或部署任何变体。涉及跳过文件、关闭底层路径的组由维护者在独立测试副本中实现。玩家无需手改插件。仅关闭三个显示选项仍可能触发扫描和 `UpdateItems` 后钩，不等同于 B 或 C。

| 组别 | 只改变的条件 | 重点判读 |
|---|---|---|
| A | 完整 2.3.8 与原故障环境 | 先复现并记录触发时刻、函数和实际使用结果 |
| B | 保留 Gear 其他部分，跳过整个 BagArrow 文件 | 若故障仍在，转向 Gear 其他路径或跨插件污染。检查是否有缺失依赖报错 |
| C | 保留模块及第三方接口，跳过原生背包挂钩、主动扫描及绘制 | 若 B、C 的故障均消失，优先排查原生接入。若只有 B 组故障消失，检查其余回调 |
| D | 恢复原生接入，仅启用提升箭头 | 锁定评分、箭头绘制及共同扫描路径 |
| E | 与 D 同基线，仅开启金币，保持全局提示与卖商人推荐开启 | 对照 D，确认确实发生价格查询。排除卷轴及未就绪价格干扰 |
| F | 以能复现的 A 或 D 为基线，仅隔离 BIS 隐藏提示框扫描，保留标记框架 | 对比实际评分结果及绘制次数，避免因没有标记可画而误判 |
| G | 使用 A 的环境，停用整个 Gear，确认加载状态 | 区分归名和实际故障是否同时消失，注意其他插件名下的相同拒绝 |

每组重新启动干净会话。固定客户端、角色、物品、槽位、插件版本、开包时机、战斗轮次和插件加载组合。分包和合并包分别记录，第三方插件也分轮加入。先比较 A、B、C，再按结果选择 D、E、F 或 G。出现差异后恢复 A 复测，不能以一次未触发宣告修复。

### 如何判定和证伪

- **区分版本贡献。** 2.2.83 对 2.2.85 检查引入窗口，2.3.4 对 2.3.5 检查旧枚举路径，2.3.7 对 2.3.8 检查此次加固。同一版本中只变一个条件的复测更有说服力。各旧版没有此次新记录器，应使用共同的外部观察方法。
- **区分点击入口。** 依次记录仅悬停、无修饰右键、同物品动作条使用、换槽后再次右键。逐次确认物品可用、没有冷却或特殊面板截获。若只有特定按钮失败，追踪该按钮从建槽、复用到读取袋号的过程。动作条也失败时扩大到共享物品路径。
- **按真实函数分流。** `UseContainerItem` 优先查点击脚本、袋号和槽号。`PickupContainerItem`、`PickupInventoryItem` 或 `UseInventoryItem` 查拾取和装备切换。`SetAttribute`、`Show`、`Hide` 先确认具体对象和调用者。若是其他函数，沿真实函数栈重新定位。
- **推翻旧假说。** 确认完整安装 2.3.5 以后、重新加载后仍以相同函数失败，不能将该次故障归因于已删除的 Gear 枚举调用。若专业模块早已加载且首次失败前无相关加载动作，降低金币懒加载假说的优先级。若 B 或 G 仍有相同操作失败，勿把弹窗归名改变当作修复。
- **关闭问题的条件。** 保留可重复触发的基准组、首个可追溯的污染点与被拒调用、单变量对照结果。确认修订后原条件下动作成功、无同链拒绝，也没有屏蔽通知。再检查合并和分包、战斗与脱战、装备与消耗品换槽、金币晚加载、箭头和卷轴显隐。缺少基准复现或实机日志时维持“待验证”。
