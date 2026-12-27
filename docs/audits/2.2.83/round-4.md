# 圆圆的无限副本手册 · 第四轮静态审计

**2.2.83　·　无限服 16001　·　简体中文　·　2026 年 12 月 26 日**

[GitHub 固定提交 676b5cb](https://github.com/ayuanbro/DungeonsForever/tree/676b5cbe4905d839678806c79d87349a14389d90)　[可检索的 65 项清单](index.html)　[四审数据明细](data/cross-check-r4.json)

## 结论与处理顺序

最先应保护玩家保存的天赋方案。指南保存第 21 条时会移除原首条，当前版本没有替换确认。另有两条可能改变玩家已有内容的路径，分别是携带上一个职业的点数保存，以及列表左移后沿用旧菜单的删除或改名操作。后者还要确认游戏里旧菜单是否能继续点击。

| 复核范围 | 成立 | 限定触发条件 | 修正原表述 | 继续观察 | 共计 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 第三轮 T01–T15 | 8 | 4 | 3 | 0 | 15 |
| 第二轮 N01–N12 | 8 | 4 | 0 | 0 | 12 |
| 第一轮 P1-1–P3-5 | 6 | 7 | 3 | 1 | 17 |
| 合计 | 22 | 15 | 6 | 1 | 44 |

未发现需要整项撤销的旧结论。**修正**表示原有依据的一部分或验证方法需要更正。**限定**表示能构造有效反例，必须保留入口、数据或时序条件。P3-2 属于加载策略观察。旧项保留原编号和优先级。

本轮补充 **21 项**，其中天赋 5 项、设置与地图 6 项、搜索与跳转 10 项。P1 两项可能改动已有内容，应先保护数据。P2 十七项影响操作和结果正确性。P3 两项影响设置一致性。编号按可以单独验收的行为划分，相关项目可能共用同一个修复。65 是清单条目数，不代表 65 个已在游戏里复现的故障。

### 六处需要改写的结论

| 编号 | 第四轮更正 |
| --- | --- |
| T04 | 增强的背包标签空操作仍报成功。另五个无对应分支的标签，单页提示去专用面板。全部重置仍会统一提示成功。 |
| T12 | 原生页无效导入还会影响可持久化的临时模拟 sim。命名方案 builds 与真实天赋不由该导入函数清空。 |
| T13 | 6076 的独立奖励来源能正常出现，即使“相关任务”尚未补绘。用仅有收集关系的 182 做对照。 |
| P1-2 | 原法术 ID 集合只在扫描时临时存在，最终行只有槽号、目标 ID 和文本等。没有逐槽原值。 |
| P1-3 | 还会查找旧宏名。没有新后缀不能排除命中。暗月的零索引只在特定同名分支出现。 |
| P2-9 | 复数未定价材料分支未见仓内写入者。常规路线使用单数键。实际可达的名称补查问题仍成立。 |

### 建议先后顺序

1. 同时处理 T01、T02、F01、F02。保存与迁移共用一个职业方案库，确认界面绑定稳定目标。原数据保留可恢复副本。背包、动作条、宏和饰品仍按 P1-1 至 P1-3、N01、N02 独立保护。
2. 统一草稿、导入与加点确认的规则。先确定 F04 的一键目标，随后处理 T11 的提交和回滚反馈。不要用真实加点来验证模拟逻辑。
3. 重置从标签编号改为明确字段对应，覆盖配置表、运行时值和缓存页。修复图钉迁移和地图旧值回写后，再验重载。
4. 搜索先统一数据来源及按 ID 的查找，再处理异步就绪、去重与跳转。先保证候选没有丢失，最后调整截断、分帧和回收。

## 一、专项交叉检查

### 天赋方案从编辑到持久化

| 内容 | 保存在哪里 | 容易混淆的行为 |
| --- | --- | --- |
| 命名方案 | 职业包账号库 talentSim.builds，按小写职业键 | 两个界面共享。指南移除首条和迁移合并会直接影响命名列表。 |
| 当前预设 | talentSim.cur 是共用数值，pick 带职业信息 | 有可用序号时先按当前职业解释它。自定义条目没有该预设序号。 |
| 指南模拟 | UI.mock.pts，保存时复制 | 切职业可能复用旧表。清空、手改和导出均基于此表。 |
| 指南应用目标 | UI.planAlloc、UI.planSeq 和实时数据 | 与刚编辑的模拟可不同。无 planAlloc 会提前返回。 |
| 原生页模拟 | NP.pts、NP.selPts 与单份带职业字段的 sim | 自定义方案可失去选中标记。保存草稿、重新进页、重新加载是三条路径。 |

[Core.lua L5-15](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L5-L15) · [Core.lua L320-324](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L320-L324) · [DungeonsForeverClass.toc L14-20](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/DungeonsForeverClass.toc#L14-L20) · [ModuleInit.lua L65-91](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L65-L91) · [TalentTabUI.lua L58-81](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L58-L81) · [TalentTabUI.lua L613-640](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L613-L640) · [TalentTabUI.lua L838-843](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L838-L843) · [NativeTalentPage.lua L286-350](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L286-L350) · [NativeTalentPage.lua L2992-3005](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2992-L3005)

对内置数据逐行提取职业、节点、等级、层级、依赖和点法。9 个职业、27 棵树、467 个节点、72 个前置关系，最长单树 20 个节点。149 套预设的每系合计、总计 51 点、节点范围、上限、层级及前置均通过。35 条显式顺序逐步复算，最终落点与各自分配一致。同职业预设未检出重名。此校验仅说明随包数据内部一致，无法代替客户端天赋树校验。

[Data_TalentPlans.lua L3-4](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentPlans.lua#L3-L4) · [Data_TalentTrees.lua L3-11](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentTrees.lua#L3-L11) · [ModuleInit.lua L13-35](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L13-L35)

### 重置操作逐页对照

对 11 个页面下的 30 个注册标签逐一核对。8 个页面有按页分支，3 个页面没有。分支存在也可能清错字段。下表覆盖全部注册页，字段示例用于复查。

| 页面 | 标签或行为 | 重置时真正发生的事 |
| --- | --- | --- |
| 常规、外观 | 界面、主题、图标描边、卡片对齐 | 各有相应分支。主题和图标等还调用运行态接口，接口实际是否可用另验。 |
| 快捷栏 | 快捷栏 | 删除整个 ui.quick，含供模块加载使用的 tabs。重建会重新补默认意愿。 |
| 原生界面增强 | 职业 → 传承 → 地图 → 拍卖·专业 → 背包 | 依次清职业与传承、地图并开启区域提醒、拍卖和专业、背包箭头、无写入。箭头实际更新依赖装备模块。 |
| 提示框 | 专业、装备、板条箱、其他、任务、拍卖行 | 前四组会开启总开关。装备组含 quest 却缺 bisAllClass。专业和装备共用 src。后两组无专门分支。 |
| 模块加载、全局搜索、快捷键 | 三个独立标签 | 本页返回 false。全部重置未汇总失败。模块意愿还可能被快捷栏间接改动。 |
| 地图与标记 | 副本地图、图钉 | 删除的值和运行态、迁移标志并不总同步。详见 F06–F09。 |
| 地图待办提醒 | 探索、职业、副本、副本任务、增益、其它 | 前六项按顶层 key 清理并开启提醒。遗漏 legacyWarnMin、bossCols、tentText、foodVoice、restedVoice。 |
| 地图待办提醒 | 背包清理、外观和提醒 | 清理页保留 keep 名单，但双击确认回到默认关闭。外观未清 badgeSizeOn 和 badgeScale。 |
| 其它 | 音效、小地图、任务显示等 | 表引用和持久化各有差异。T05、F10、F11 要分别验证。 |

[SettingsUI.lua L6458-6479](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6458-L6479) · [SettingsUI.lua L6496-6534](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6496-L6534) · [SettingsUI.lua L2154-2272](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2154-L2272) · [SettingsUI.lua L4937](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L4937) · [SettingsUI.lua L4959-4967](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L4959-L4967) · [SettingsUI.lua L5550-5554](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5550-L5554) · [Core.lua L196-206](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L196-L206) · [Core.lua L229-232](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L229-L232) · [ZoneHint.lua L88-117](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L88-L117) · [ZoneOrb.lua L329](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L329) · [ZoneOrb.lua L949](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L949) · [BagCleanup.lua L155-165](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L155-L165)

全部重置后只主动丢弃当前正文缓存。先关搜索模块，访问快捷栏并重置，返回已缓存的模块页，再重新打开设置、重载各比一次。应分开记录数据库值、控件读数、实际模块开关。部分增强页有专门重画逻辑，不能从一处旧控件推断所有标签都过时。

[SettingsUI.lua L190-197](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L190-L197) · [SettingsUI.lua L2275-2300](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2275-L2300) · [SettingsUI.lua L2318-2326](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2318-L2326) · [SettingsUI.lua L6541-6567](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6541-L6567) · [SettingsUI.lua L6596-6610](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6596-L6610) · [SettingsUI.lua L6898-6900](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6898-L6900)

### 搜索的三套数据对照

| 库内关系 | 只读复算 | 影响 |
| --- | --- | --- |
| QREQ 与五份反向表 | NPC 发放 5414、NPC 交付 5791、物体发放 392、物体交付 264、物品发放 4，逐对均相等 | 数据对得上仍可能因队列丢项、字段断开而不显示。 |
| 详情回退表 questStartEnd 与 QREQ | 发放仅前者 6 对、仅后者 97 对。交付仅前者 5 对、仅后者 66 对。两端去重涉及 91 个任务 | 同一任务正反向入口资料可不同。差异列表完整收在数据明细。 |
| 静态奖励、压缩奖励与 ITEMQ | 3982 对与 3954 对。缺口为同一批 18 个任务、23 个物品、28 对关系 | 不能只通过重绘或预热修复。 |
| 主名称与补充任务 | 19 个名称涉及 95 个同名但独立的主表 ID。96265 是另一个同 ID 异名样本 | 合并以 ID 为基准，客户端暂缺名称不应成为删除依据。 |

[DungeonsForeverSearch.toc L383](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L383) · [DungeonsForeverSearch.toc L426](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L426) · [DungeonsForeverSearch.toc L2885](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L2885) · [DungeonsForeverSearch.toc L4317](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4317) · [DungeonsForeverSearch.toc L4490](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4490) · [DungeonsForeverSearch.toc L4541](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4541) · [DungeonsForeverSearch.toc L4595](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4595) · [DungeonsForeverSearch.toc L4601](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4601) · [DungeonsForeverSearch.toc L4606](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4606) · [DungeonsForeverSearch.toc L4608](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4608)

## 二、第三轮新增 15 项逐条复核

### T01　成立　同一份职业天赋方案有两个容量上限

两个入口最终都使用 talentSim.builds 下的小写职业键。指南先追加再移除首项，原生页满 40 拒绝保存。原有 19、20、21、40 条时分别从同一初态保存一次，指南得到 20、20、21、40 条。后三例都会少原首条。另一个后果是固定长度 20 后，每次都用“我的方案21”命名，名称不能作为唯一标识。

**建议与验收**　统一容量和满额行为。满额时先让玩家选替换目标。即使名称重复也要核对被替换的 ID。连同 F01、F02 用两个入口交替保存。

[DungeonsForeverClass.toc L14-20](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/DungeonsForeverClass.toc#L14-L20) · [DungeonsForeverClass.toc L42-52](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/DungeonsForeverClass.toc#L42-L52) · [ModuleInit.lua L11-18](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L11-L18) · [ModuleInit.lua L65-76](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L65-L76) · [TierUI.lua L3427-3431](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3427-L3431) · [TalentTabUI.lua L76-86](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L76-L86) · [TalentTabUI.lua L1550-1555](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1550-L1555) · [TalentTabUI.lua L1752-1768](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1752-L1768) · [NativeTalentPage.lua L22](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L22) · [NativeTalentPage.lua L230-245](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L230-L245) · [NativeTalentPage.lua L2505-2520](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2505-L2520) · [NativeTalentPage.lua L2992-2996](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2992-L2996) · [TalentTabUI.lua L643-659](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L643-L659) · [NativeTalentPage.lua L1010-1028](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1010-L1028)

### T02　限定　新旧存档同时存在时，迁移可能丢失不同的方案

要分清两次迁移。通用补缺递归进同路径同序号的表，能把旧甲的点数并进新乙而不另存甲。另有 moved 清理只核对一层子键。职业模块将 talent.builds 并入 talentSim.builds 时本身用追加。后续分别归一化后再合并大小写键时，39 条小写加大写的“已有甲、新乙”，甲可再次占满第 40 格，乙被丢弃。此时不同方案总共只有 40 条。

**建议与验收**　按职业规范键汇总后再查重，保留超额备份和逐项迁移结果。用两套同序号方案、大小写混合、41 条唯一方案、二次重载做对照。32 格比较区间覆盖现有最多 20 节点，未发现因其截短。

[Core.lua L40-44](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L40-L44) · [Core.lua L147-174](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L147-L174) · [ModuleDB.lua L3-10](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModuleDB.lua#L3-L10) · [ModuleDB.lua L30-61](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModuleDB.lua#L30-L61) · [ModuleInit.lua L20-62](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L20-L62) · [ModuleInit.lua L78-109](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L78-L109) · [ModuleInit.lua L111-137](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ModuleInit.lua#L111-L137) · [ModuleDB.lua L65-72](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModuleDB.lua#L65-L72) · [Data_TalentTrees.lua L3-11](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentTrees.lua#L3-L11)

### T03　限定　银色黎明饰品的“自动”按钮可能切换坐骑饰品

交互行依 autoKey 显示按钮，却用 argentAct 是否有值选控制器。区域内已手动佩戴且无记录，或已崇拜时，动作可为空，点击会切到 MountSwap。动作明确为 equip 或 restore 时能选对。区域外手动佩戴而无换回记录的另一分支会先关闭自动再尝试恢复。

**建议与验收**　给条目独立的饰品类型，操作前验证有无换回记录。分别断言两个自动开关的变化。是否真的换装另须结合角色背包、战斗与坐骑。

[ZoneHint.lua L2684-2692](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2684-L2692) · [ZoneHint.lua L2806-2811](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2806-L2811) · [ZoneHint.lua L2938-2942](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2938-L2942) · [ZoneHint.lua L2953-3007](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2953-L3007) · [ZoneHint.lua L3087-3088](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3087-L3088) · [ZoneOrb.lua L3381-3391](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3381-L3391) · [ZoneOrb.lua L3415-3444](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3415-L3444) · [ZoneOrb.lua L3822](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3822) · [ZoneOrb.lua L3977-3983](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3977-L3983) · [ZoneHint.lua L2875-2907](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2875-L2907) · [ZoneOrb.lua L3819-3824](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3819-L3824)

### T04　修正　设置页重置会改动其他标签，部分标签空操作也提示成功

逐一核对 11 页 30 个标签。增强第 5 页没有设置写入却返回 true，确会报已恢复。提示框第 5、6 页、模块、全局搜索、快捷键缺分支会返回 false，单页会提示去专用面板。全部重置仍忽略所有返回值。前四个增强标签有错位或越界写入。重置快捷栏还会清模块开关。下文按页面列对照。

**建议与验收**　用字段清单与稳定标签键重置。分别验单页、全部、重新打开缓存页及重载。保护名单、命名方案、快捷键等敏感内容应明确标注作用范围。

[SettingsUI.lua L6469-6472](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6469-L6472) · [SettingsUI.lua L6596-6600](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6596-L6600) · [SettingsUI.lua L6898-6900](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6898-L6900) · [SettingsUI.lua L2238-2272](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2238-L2272) · [SettingsUI.lua L4838-4843](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L4838-L4843) · [SettingsUI.lua L2196-2208](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2196-L2208) · [SettingsUI.lua L5004-5040](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5004-L5040) · [SettingsUI.lua L2294-2300](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2294-L2300) · [SettingsUI.lua L2318-2326](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2318-L2326) · [SettingsUI.lua L2154-2161](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2154-L2161) · [SettingsUI.lua L5043-5061](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5043-L5061) · [Core.lua L196-206](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L196-L206) · [Core.lua L229-232](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L229-L232) · [SettingsUI.lua L2216-2236](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2216-L2236) · [SettingsUI.lua L2275-2286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2275-L2286) · [SettingsUI.lua L5065-5089](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5065-L5089) · [SettingsUI.lua L6473-6479](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6473-L6479) · [SettingsUI.lua L6496-6534](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6496-L6534) · [SettingsUI.lua L6600-6610](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6600-L6610)

### T05　成立　“显示已完成任务”在设置和详情页使用两种值

设置关闭写 false，初始化时被 or 还原为 all。详情关闭写 todo，设置却判断不等于 false，仍显示开。已建详情持有自己的筛选状态。另有选择已完成任务时临时显示全部的路径，没有写回配置。这个临时行为不能用来证明重载保存错误。

**建议与验收**　以 all、todo 为唯一模式，兼容旧布尔值。对照“设置关→重载”“详情关→设置”“详情关→定位已完成任务→重载”。

[SettingsUI.lua L5168-5173](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5168-L5173) · [SettingsUI.lua L5353-5366](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5353-L5366) · [SettingsUI.lua L6534](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6534) · [DungeonUI.lua L34-41](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L34-L41) · [DungeonUI.lua L6314-6318](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L6314-L6318) · [DungeonUI.lua L9957](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9957) · [DungeonUI.lua L9976-9980](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9976-L9980) · [DungeonUI.lua L14596](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14596) · [DungeonUI.lua L4866-4875](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L4866-L4875) · [DungeonUI.lua L4981-4994](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L4981-L4994) · [DungeonUI.lua L6327-6346](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L6327-L6346) · [DungeonUI.lua L14455-14460](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14455-L14460)

### T06　成立　任务详情未接通物体和物品来源

QREQ 解析出物体及物品，详情读取 Starts 和 Finisher，GetQuest 没有构造这组字段，回退仅取 NPC。493 个任务涉及物体或物品，其中 126 个两端都只有非 NPC。248 是物体 31→76，94 是 NPC 313→物体 31。反向 GetItemQuestStarts 只有定义。12563→4903 在 ITEMSTART，另两份奖励和关联表不能补它。

**建议与验收**　统一任务、物品、NPC 和物体的查询接口。单独验 4903 同时含 NPC 9077 与物品 12563。其余三组起始物品在 ITEMQ 的 d 或 o 也不能代表“发放”。NPC 表差异另见 F15。

[LocalQuestDB.lua L412-417](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L412-L417) · [LocalQuestDB.lua L454-455](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L454-L455) · [LocalQuestDB.lua L634-667](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L634-L667) · [LocalQuestDB.lua L909-927](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L909-L927) · [QuestSearchUI.lua L212-217](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L212-L217) · [QuestSearchUI.lua L4457](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4457) · [QuestSearchUI.lua L4578-4595](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4578-L4595) · [QuestSearchUI.lua L4615-4638](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4615-L4638) · [DungeonsForeverSearch.toc L4317](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4317) · [LocalQuestDB.lua L442-455](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L442-L455) · [LocalQuestDB.lua L772-775](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L772-L775) · [QuestSearchUI.lua L1162-1172](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1162-L1172) · [QuestSearchUI.lua L4950-4958](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4950-L4958) · [DungeonsForeverSearch.toc L4606-4608](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4606-L4608) · [QuestSearchUI.lua L2191-2199](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L2191-L2199)

### T07　限定　未取得真实任务名时，数字检索可能把占位符当成命中

独立页数字输入且本地任务数为零、整数 1000 至 9999999 时才走 ClientProbe。DG.QuestName 的占位文本伴随 false，调用者只接 pcall 状态和文本，可能缓存占位并提前结束补查。普通 NameOf 在主表与补表都未给名时也能把它记入 __cli。已找到本地主名的行有优先路径，顶部条另有处理。

**建议与验收**　就绪状态与显示文本分离。模拟未就绪、后来有名、始终无名。另测 1200 此类完全不进探测的情形。

[DungeonUI.lua L8294-8309](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L8294-L8309) · [DungeonUI.lua L14653-14657](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14653-L14657) · [QuestSearchUI.lua L1-7](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1-L7) · [QuestSearchUI.lua L85-96](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L85-L96) · [QuestSearchUI.lua L678-684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L678-L684) · [QuestSearchUI.lua L701-732](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L701-L732) · [QuestSearchUI.lua L842-844](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L842-L844) · [QuestSearchUI.lua L957-961](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L957-L961) · [QuestSearchUI.lua L5904-5916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5916) · [QuestSearchUI.lua L159-186](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L159-L186) · [TopSearch.lua L287-310](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L287-L310)

### T08　成立　完整复制带空格的中文名称仍可能漏搜

查询含非 ASCII 时先去掉空白，分页名称只转小写。两端统一重算后，原带空格的“敏捷卷轴 II”“治疗结界 V”“荆棘谷的青山 - 第一章”“铁炉堡 - 矮人的觉醒”在对应主表各为零命中。562 条是具备该特征的行数。另有来源或同名结果时，玩家可能仍看到条目。

**建议与验收**　主名、别名和输入共用规范化规则，保留原文。分别验引号精确、无引号、英文纯 ASCII 和数字。

[TopSearch.lua L225-241](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L225-L241) · [QuestSearchUI.lua L736-752](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L736-L752) · [QuestSearchUI.lua L757-770](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L757-L770) · [LocalQuestDB.lua L215-233](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L215-L233) · [LocalQuestDB.lua L996-1014](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L996-L1014) · [QuestSearchUI.lua L821-831](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L821-L831)

### T09　成立　任务等级字段在读写两端名称不一致

GetQuestReq 和 fieldOf 支持 questLevel，列表和链接请求 level。主名表有 6090 个 ID 在要求表具正任务等级，33 号最低 1、任务 2。区域行优先展示最低等级有其独立用途。列表可能由补表或客户端给出正确数字，聊天构造可能退为 0。

**建议与验收**　按用途分开最低接取等级和任务等级。关闭其他数据来源核对 33 的列表、详情、聊天链接，再打开兜底对照。

[LocalQuestDB.lua L454-461](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L454-L461) · [LocalQuestDB.lua L634-645](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L634-L645) · [QuestSearchUI.lua L204-229](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L204-L229) · [QuestSearchUI.lua L642-654](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L642-L654) · [QuestSearchUI.lua L1226-1237](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1226-L1237) · [QuestSearchUI.lua L1482](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1482) · [QuestSearchUI.lua L1699-1703](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1699-L1703) · [QuestSearchUI.lua L4471-4476](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4471-L4476) · [DungeonUI.lua L8311-8315](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L8311-L8315) · [QuestSearchUI.lua L5174-5179](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5174-L5179) · [LocalQuestDB.lua L909-916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L909-L916)

### T10　限定　区域索引首次构建可在一次回调中遍历 6,111 个任务

名称七页齐备后，首次构建可在同一回调循环 6111 个 ID，要求表未到时也循环，空索引不置 ready。两份表相交 6096 个 ID，正区域 4723 个，分属 119 区。若只有 QREQ 晚到，RefreshLight 只重画已有结果，可能直到重搜才补本地地图键。已有客户端区域或同时有名称到货会掩盖。另有按 ID 缓存的任务记录，完整 Apply 会清空，轻量重绘不清。区域来源和职业说明也可能读到早先的缺项。

**建议与验收**　等依赖就绪再按预算续建，完成仅重查仍有效的查询。区分冷搜、单独到货、同时到货与热搜。不据静态循环数推断耗时。

[TopSearch.lua L244-246](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L244-L246) · [TopSearch.lua L276-286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L286) · [TopSearch.lua L380-403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L380-L403) · [ModuleSearch.lua L869-887](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L869-L887) · [QuestSearchUI.lua L877-884](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L877-L884) · [QuestSearchUI.lua L3411-3454](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3411-L3454) · [QuestSearchUI.lua L3457-3489](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3457-L3489) · [QuestSearchUI.lua L3499-3520](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3499-L3520) · [LocalQuestDB.lua L552-564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L552-L564) · [LocalQuestDB.lua L634-667](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L634-L667) · [SearchStore.lua L177-192](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L177-L192) · [SearchStore.lua L225-230](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L225-L230) · [QuestSearchUI.lua L3513-3527](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3513-L3527) · [QuestSearchUI.lua L6164-6197](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6164-L6197) · [QuestSearchUI.lua L2191-2199](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L2191-L2199) · [QuestSearchUI.lua L3690-3698](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3690-L3698) · [QuestSearchUI.lua L4950-4958](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4950-L4958) · [QuestSearchUI.lua L5931-5940](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5931-L5940)

### T11　成立　职业指南一键加点可能把异常提示成成功

指南 SafeCall 在异常时给 nil，购买及提交只认显式 false 为失败。缺实时节点时还可能跳过，随后统一提示其余需升级。失败打印“已回滚”前没确认回滚结果。确认框捕获打开时的 read 和 remain，接受时没有重读。仅本职业、接口和实时数据可用、有余点且确认后才可能写入。

**建议与验收**　提交前复核职业、配置 ID、节点和可用点。分别注入抛错、业务失败、找不到节点和回滚不可用，只报告已核实的结果。不能从代码推断真实加点已发生。

[TalentTabUI.lua L897-909](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L897-L909) · [TalentTabUI.lua L953-981](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L953-L981) · [TalentTabUI.lua L1005-1052](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1005-L1052) · [TalentTabUI.lua L1543-1546](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1543-L1546) · [TalentTabUI.lua L1771-1786](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1771-L1786) · [NativeTalentPage.lua L2054-2089](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2054-L2089) · [TalentTabUI.lua L982-1017](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L982-L1017)

### T12　修正　两套天赋导入都能接受无效文本并清空当前模拟

两处导入 abc 都能替换为空分配。指南清空选择，原生页还会 Refresh→SaveSim，已有非空草稿可能被空 sim 覆盖，RestoreSim 拒绝恢复空点数。影响可跨重载。两处均没有直接清空命名 builds 或重置真实天赋。战士导入 5-- 时指南忽略越界位，原生页截至 3--。

**建议与验收**　先验证完整代码、职业、节点上限、层级和依赖，失败保留选中项、草稿和命名列表。区分有意清空的 -- 与乱码。

[TalentTabUI.lua L873-895](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L873-L895) · [TalentTabUI.lua L1080-1116](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1080-L1116) · [TalentTabUI.lua L1564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1564) · [NativeTalentPage.lua L1031-1044](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1031-L1044) · [NativeTalentPage.lua L1110-1121](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1110-L1121) · [NativeTalentPage.lua L2439-2463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2439-L2463) · [NativeTalentPage.lua L286-299](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L286-L299) · [NativeTalentPage.lua L310-326](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L310-L326) · [NativeTalentPage.lua L1983-1985](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1983-L1985) · [NativeTalentPage.lua L2992-3005](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2992-L3005)

### T13　修正　物品关联任务分帧完成后只通知了顶部搜索

分帧解析 ITEMQ 结束仅触发顶部重查，独立页列表与“相关任务”可能未补绘。6076 另可从静态奖励表在“来源：任务奖励”显示任务 6，用它观察整页会误判。182 加瑞克的头颅仅有 6:o，无该条奖励，可隔离验证。同步完成或后续另一次重绘时可能看不到缺失。

**建议与验收**　在解析实际让帧后，比较仍选中 182 和已切到另一物品两种情况。完成时按当前物品和查询代次更新。与 F16 的静态差异分别验收。

[DungeonsForeverSearch.toc L4608](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4608) · [LocalQuestDB.lua L785-847](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L785-L847) · [SearchStore.lua L274-291](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L274-L291) · [QuestSearchUI.lua L1218-1224](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1218-L1224) · [QuestSearchUI.lua L5617-5638](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5617-L5638) · [QuestSearchUI.lua L6164-6197](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6164-L6197) · [QuestSearchUI.lua L1244-1254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1244-L1254) · [QuestSearchUI.lua L1293-1301](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1293-L1301) · [QuestSearchUI.lua L2276-2300](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L2276-L2300) · [QuestSearchUI.lua L5523-5536](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5523-L5536) · [Data_QuestRewards.lua L4](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestRewards.lua#L4)

### T14　成立　技能书入口在同一轮更新重复刷新

已启用、非战斗且已有入口时，EnsureEntry 和 UpdateEntry 在一次更新中各执行一次 RefreshEntry。宿主可见时约 0.1 秒一次，稳定隐藏时约 0.5 秒。禁用时会在 EnsureEntry 前返回，战斗有单独分支。Pending 可以命中缓存。

**建议与验收**　入口存在时只保留一次刷新，文字变化再量宽。分别统计计时唤醒、宿主选择、重画和动作条扫描。

[SpellRankUI.lua L964-997](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L964-L997) · [SpellRankUI.lua L1073-1084](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1073-L1084) · [SpellRankUI.lua L1106-1126](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1106-L1126) · [SpellRankUI.lua L1166-1185](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1166-L1185) · [SpellRankUI.lua L1206-1212](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1206-L1212) · [SpellRankUI.lua L1302-1332](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1302-L1332) · [SpellRank.lua L343-346](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L343-L346) · [SpellRank.lua L493-499](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L493-L499) · [SpellRankUI.lua L1182-1212](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1182-L1212)

### T15　成立　两处带起始符的字面查找不会按前缀匹配

两个 find 都使用字面查找，开头的 ^ 也参与匹配。简中“由物品[”有 13 行、11 个任务 ID，92415 若未进入优先分组可被分到副本内。传承技能名缺失时，Spell # 占位缓存还可能进入施法文本。实际施法结果未知。

**建议与验收**　使用固定长度前缀比较，技能名未就绪时不缓存成正式名。对照 92415 与 1225469 的首次读取和后来补名。

[DungeonUI.lua L9354-9357](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9354-L9357) · [DungeonUI.lua L9967-9979](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9967-L9979) · [DungeonUI.lua L10088-10099](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L10088-L10099) · [Data_DungeonQuests.lua L19-26](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonQuests.lua#L19-L26) · [Data_DungeonQuests.lua L1078-1080](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonQuests.lua#L1078-L1080) · [Data_DungeonQuests.lua L1537](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonQuests.lua#L1537) · [ZoneHint.lua L1816-1841](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L1816-L1841) · [ZoneHint.lua L1954-1967](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L1954-L1967) · [ZoneHint.lua L1988-2001](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L1988-L2001) · [ZoneOrb.lua L3729-3730](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L3729-L3730)

## 三、第二轮新增 12 项交叉复核

### N01　限定　饰品换回可能跨角色

饰品状态写在账号库，记录中未见角色键。换回只需存在旧槽和满足恢复条件，自动开关关闭并不清掉另一角色已有记录。乙身上未戴、包内有临时饰品且原槽为别物时，还可能把甲的记录清掉。新档两项自动都默认关闭。

**建议与验收**　至少按角色隔离记录，换装后确认成功才存。分开测试换回、手换后清理、角色切换和初始空记录。

[DungeonsForever.toc L14](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/DungeonsForever.toc#L14) · [ZoneHint.lua L65-76](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L65-L76) · [ZoneHint.lua L2555-2576](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2555-L2576) · [ZoneHint.lua L2649-2681](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2649-L2681) · [ZoneHint.lua L2708-2715](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2708-L2715) · [ZoneHint.lua L2875-2906](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2875-L2906) · [ZoneHint.lua L3496-3499](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3496-L3499) · [ZoneHint.lua L3520-3533](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3520-L3533) · [ZoneHint.lua L3603-3626](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3603-L3626) · [ZoneHint.lua L2684-2694](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2684-L2694) · [ZoneHint.lua L2938-2942](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2938-L2942)

### N02　成立　两次点击的目标可能不同

双击门只保留键和时间，第二击执行当时传入的回调。卡片键固定，管理行用袋格。0.5 秒内重新绘制、更换目标仍能通过，旧回调带不同 ID 时已有拦截。设置直接写 dblDestroy 和重置为 nil 均未清除计时记录。

**建议与验收**　绑定两击的目标、数量与资格。刷新目标、切保护开关、加入保留名单时取消待确认状态。

[BagCleanup.lua L155-174](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L155-L174) · [BagCleanup.lua L244-254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L244-L254) · [BagCleanup.lua L263-289](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L289) · [BagCleanupUI.lua L359-378](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L359-L378) · [ZoneOrb.lua L660-667](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L660-L667) · [ZoneOrb.lua L4110-4112](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L4110-L4112) · [BagCleanup.lua L137-140](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L137-L140) · [BagCleanup.lua L183-185](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L183-L185) · [BagCleanup.lua L331-352](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L331-L352) · [SettingsUI.lua L2227-2230](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2227-L2230) · [SettingsUI.lua L5488-5493](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5488-L5493)

### N03　限定　登录卡缺 bestId

登录卡重建选中行时漏传 bestId，Place 取不到目标会提前结束。晚注册可能错过登录，延迟时进入战斗也会阻止卡片，不能认定每次登录都会弹出。学新技能后引导管理窗是另一条链。

**建议与验收**　先处理 P1-2，再让卡片携带完整候选及逐格快照。对比已注册、晚注册、进战斗等情况。

[Core.lua L735-757](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L735-L757) · [Core.lua L813-829](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L813-L829) · [SpellRankUI.lua L1265-1294](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1265-L1294) · [SpellRankUI.lua L1335](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1335) · [SpellRank.lua L672-689](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L672-L689) · [SpellRank.lua L773-787](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L773-L787) · [SpellRankUI.lua L751-759](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L751-L759) · [SpellRankUI.lua L821-831](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L821-L831) · [SpellRankUI.lua L873-894](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L873-L894) · [SpellRank.lua L550-561](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L561) · [SpellRank.lua L398-410](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L398-L410) · [SpellRankUI.lua L761-778](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L761-L778)

### N04　成立　清空白名单按钮缺点击脚本

管理窗的 clearBtn 没有清空点击处理。设置页和区域菜单却能直接调用 ClearKeep，名单被替换并刷新。重置背包清理页清五个偏好字段，未清 keep。空按钮不代表保护名单没有其他清空入口。

**建议与验收**　三处复用同一确认动作，清空后使旧操作失效。将重置偏好与删除名单分开验。

[BagCleanupUI.lua L272-294](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L272-L294) · [BagCleanupUI.lua L418-425](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L418-L425) · [SettingsUI.lua L5493](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5493) · [ZoneOrb.lua L5610-5617](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L5610-L5617) · [BagCleanup.lua L347-353](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L347-L353) · [SettingsUI.lua L2227-2230](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2227-L2230) · [BagCleanup.lua L331-353](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L331-L353)

### N05　成立　八类顶部索引可能永久等候

冷读代理可得 nil，构建器正常 return false，pcall 的首返回仍是 true。building 不复位且未安装完成回调。若首次读到完整表便能走通。8 类共 15646 行含交叠，另有藏品自己的缓存。即使修好此处，装备与 BIS 的跳转仍需另验。

**建议与验收**　未就绪允许重试。分别先预热与直接冷搜，同一会话核对八类构建结束、可再次搜索及实际落点。

[DungeonsForeverSearch.toc L4889-4905](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4889-L4905) · [Data_SearchIndex.lua L1-5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_SearchIndex.lua#L1-L5) · [ModuleSearch.lua L1-4](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L1-L4) · [ModuleSearch.lua L57-62](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L57-L62) · [ModuleSearch.lua L272-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L272-L321) · [SearchStore.lua L295-309](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L295-L309) · [SearchStore.lua L366-379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L366-L379) · [SearchStore.lua L177-192](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L177-L192) · [TopSearch.lua L276-285](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L285)

### N06　成立　普通 NPC 数字查询漏项

分页 ScanKind 对数字进行两轮名称匹配。编号 196 的普通 NPC 按名可得，主表没有含 196 的 NPC 名。独立页会额外按编号子串补首领，旧式指针分支也确实比较 ID，两者不能证明普通 NPC 已处理。

**建议与验收**　先按类别精确取 ID，再查名称并按类别和 ID 去重。测 196、0196、首领同号，以及 F12 的物品和任务。

[QuestSearchUI.lua L751-789](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L751-L789) · [QuestSearchUI.lua L916-961](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L916-L961) · [LocalQuestDB.lua L282-305](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L282-L305) · [LocalQuestDB.lua L996-1021](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L996-L1021) · [TopSearch.lua L287-311](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L287-L311) · [QuestSearchUI.lua L925-955](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L925-L955)

### N07　成立　先截断再排序

按实际分页顺序，衬衣 223323、召唤 1713、月亮井 177232 的完整匹配排在第 62、32、9。对应顶部上限为 16、16、8。最终排序、近期加分只作用于入围项。独立页上限 4000，但物体缺单独标签，见 F14。

**建议与验收**　保留精确候选再做截断。分别记录首次入围和排序后显示，防止其他类别同名项掩盖遗漏。

[TopSearch.lua L33-38](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L33-L38) · [TopSearch.lua L325-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L325-L375) · [TopSearch.lua L383-391](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L383-L391) · [LocalQuestDB.lua L261-269](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L261-L269) · [QuestSearchUI.lua L757-764](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L757-L764) · [TopSearch.lua L349-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L349-L375) · [QuestSearchUI.lua L1563-1568](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1563-L1568)

### N08　限定　补充任务依赖访问顺序

补表共 87 个 ID，68 个在主表缺失，其中 52 个不同名称也不在主表。代理只枚举已按键读过的项。输入编号未必读到代理，客户端能补名时差异可能不显。96265 主名“深穴的秘密”与补名“腐化的宝石”冲突，按补名搜出后还可显示主名。

**建议与验收**　验冷搜、明确访问补表、同词重搜。按 ID 维护可枚举别名及来源。96265 的服内权威名称留给作者核验。

[Data_QuestExtra.lua L1-5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestExtra.lua#L1-L5) · [SearchStore.lua L366-379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L366-L379) · [QuestSearchUI.lua L67-75](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L67-L75) · [QuestSearchUI.lua L809-855](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L809-L855) · [QuestSearchUI.lua L957-961](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L957-L961) · [QuestSearchUI.lua L159-186](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L159-L186) · [QuestSearchUI.lua L1376-1379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1376-L1379) · [DungeonsForeverSearch.toc L426](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L426) · [DungeonsForeverSearch.toc L4853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4853)

### N09　成立　设置检索启动与地图预览耦合

顶部提供者不能自行启动设置索引。隐藏建页除地图外也能改 SW.quickPanel。先访问快捷栏，再首次在设置框取得焦点，建完后切换推荐五人本，刷新可能落到隐藏预览。先建索引再首次访问真实快捷栏，会重新接管引用。

**建议与验收**　索引只读取设置元数据。完成时重查两个输入，验证预览父级、命中范围与搜索跳转位置均稳定。

[ModuleSearch.lua L324-344](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L324-L344) · [SettingsUI.lua L877-929](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L877-L929) · [SettingsUI.lua L997-1007](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L997-L1007) · [SettingsUI.lua L5215-5234](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5215-L5234) · [SettingsUI.lua L6808-6830](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6808-L6830) · [SettingsUI.lua L6943-6957](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6943-L6957) · [SearchStore.lua L274-291](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L274-L291) · [SettingsUI.lua L2077-2092](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2077-L2092) · [SettingsUI.lua L2865-2893](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2865-L2893) · [SettingsUI.lua L6461-6463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6461-L6463) · [SettingsUI.lua L6541-6543](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6541-L6543)

### N10　成立　重复建框及样品引用滞留

正文缓存不覆盖标签按钮。普通重建提示框专业页向 activeTips 追加两份样品，切换和隐藏均会遍历旧样品。只有真正重建才计入。另有快捷栏开关一次点击可经自身函数、显式调用、通用 onChange 三处刷新并重建行。

**建议与验收**　用固定行和提示框池，销毁正文时清理对应引用。比较连续切页、重开、开关前后实际创建数和 activeTips 长度。

[SettingsUI.lua L6570-6617](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6570-L6617) · [Core.lua L841-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L841-L853) · [SettingsUI.lua L6726-6733](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6726-L6733) · [SettingsUI.lua L2275-2286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2275-L2286) · [SettingsUI.lua L4928-4934](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L4928-L4934) · [SettingsUI.lua L1742-1778](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L1742-L1778) · [SettingsUI.lua L190-197](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L190-L197) · [SettingsUI.lua L1997-2041](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L1997-L2041) · [SettingsUI.lua L2077-2092](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2077-L2092) · [SettingsUI.lua L2416-2422](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2416-L2422) · [SettingsUI.lua L2873-2893](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2873-L2893) · [SettingsUI.lua L6600-6610](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6600-L6610)

### N11　成立　隐藏后的任务详情检查

独立驱动约每 0.5 秒检查选择。保留任务选择时才读取签名，签名变化才重画。新查询通常会清选择。物品详情不靠此脚本补齐 ITEMQ，不能用它否定 T13。未发现每次切页增加一个驱动。

**建议与验收**　只在真正可见且选中任务时运行。记录隐藏后的唤醒、读取、重画三类次数，切回时刷新一次。

[QuestSearchUI.lua L5639-5658](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5639-L5658) · [QuestSearchUI.lua L5717-5724](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5717-L5724) · [QuestSearchUI.lua L5996-6008](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5996-L6008) · [DungeonUI.lua L8683-8694](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L8683-L8694) · [DungeonUI.lua L14355](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14355) · [QuestSearchUI.lua L6164-6197](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6164-L6197)

### N12　限定　手柄检测与公共提示

连接事件才开启最多一个 5 秒 ticker。手柄 UI 未启用时 Try 早退，未见断连取消。启用后才尝试注销公共 FORBIDDEN 事件，再检查是否展示提醒。gpWarnOff 只管提示。无法确认客户端是否接受注销。

**建议与验收**　在断连或超时停止检测，只控制插件自己的提醒。区分 FORBIDDEN 和 BLOCKED。

[Core.lua L553-565](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L553-L565) · [Core.lua L761-810](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L761-L810) · [SettingsUI.lua L5360](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5360)

## 四、第一轮 17 项交叉复核

### P1-1　限定　批量摧毁

扫描已过滤灰色以外、保留、锁定、已识别任务物品和超过阈值的候选。确认时重新扫描会接纳新增候选，排队后逐格只验 ID 和战斗。原 ID 未变但数量、保护或锁定变化时仍会继续。拾取异常后未核对光标来源。无法据此认定实机已经误删。

**建议与验收**　确认对象绑定原快照。逐件只允许减项，光标被占用、拾取失败、保护变化时停止。用替身记录调用，勿用有价值的物品验证。

[BagCleanupUI.lua L473-498](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L473-L498) · [BagCleanup.lua L96-118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L96-L118) · [BagCleanup.lua L263-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L321) · [BagCleanup.lua L74-90](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L74-L90) · [BagCleanup.lua L137-140](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L137-L140) · [BagCleanup.lua L331-352](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L331-L352)

### P1-2　修正　管理窗替换动作条

源 ID 集合只在临时分组中参与拼接文本，交给 UI 的 row 连集合也没有。写后 GetActionInfo 不能代替写前检查。单行闭包保留旧数据，槽位事件延后刷新期间也可能触及旧槽。已启动时 Stop 会清队列。/df rank 虽能重开且先标脏，禁用状态又会被定时隐藏，不能断言能在该状态长期操作。

**建议与验收**　重读每格原动作、法术 ID、保护状态，并报告部分成功。分别验单行、批量及排队后目标改为宏，均不得覆盖新动作。

[SpellRank.lua L362-409](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L362-L409) · [SpellRankUI.lua L232-237](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L232-L237) · [SpellRankUI.lua L680-699](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L680-L699) · [SpellRank.lua L550-561](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L561) · [SpellRank.lua L600-631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L600-L631) · [SpellRank.lua L644-660](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L644-L660) · [SpellRank.lua L564-577](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L564-L577) · [SpellRank.lua L757-768](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L757-L768) · [MainFrame.lua L2616-2621](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L2616-L2621) · [SpellRankUI.lua L761-778](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L761-L778) · [SpellRankUI.lua L1166-1173](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L1166-L1173)

### P1-3　修正　同名宏和暗月宏

除完整名带 DF 后缀的宏，新名未命中时还会尝试旧名。猎人模板的 DF Opener 和 DF Pet 也可能走 EditMacro。四组同名异文模板只能证明存在碰撞条件。暗月账号同名优先，仅找不到账号同名而存在角色同名时，才进入丢索引分支。

**建议与验收**　旧名也校验归属、作用域和上次正文。用未改模板、同名自写宏、仅旧名、账号与角色同名分别比对。DeleteMacro(0) 实际结果待验证。

[TierUI.lua L609-627](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L609-L627) · [TierUI.lua L3216-3224](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3216-L3224) · [TierUI.lua L3423-3426](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3423-L3426) · [ClassCombatUI.lua L198-223](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L198-L223) · [ClassCombatUI.lua L461-463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L461-L463) · [ClassCombatUI.lua L711-745](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L711-L745) · [ExploreDarkmoon.lua L95-106](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L95-L106) · [Data_ClassCombat.lua L1700](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L1700) · [Data_ClassCombat.lua L1756](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L1756) · [ExploreDarkmoon.lua L78-106](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L78-L106) · [ExploreDarkmoon.lua L1733](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L1733) · [ExploreDarkmoon.lua L1751-1754](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L1751-L1754)

### P2-1　成立　路线样式回调

路线样式菜单先写新样式并保存，再调用按全局解析的 resyncRouteAll。相邻粗细按钮直接走 M.SyncRoute，不应一并判错。设置页使用导出成员。仅有效路线和楼层分段能到达菜单。

**建议与验收**　统一使用已声明的刷新入口，比较样式、粗细、设置页、世界地图右键。另验 F07、F08。

[MapUI.lua L3604-3609](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3604-L3609) · [MapUI.lua L3683-3725](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3683-L3725) · [MapOnWorld.lua L2340-2346](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapOnWorld.lua#L2340-L2346) · [MapOnWorld.lua L3429-3434](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapOnWorld.lua#L3429-L3434) · [Hui.lua L1627-1631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1627-L1631) · [SettingsUI.lua L2391-2408](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2391-L2408) · [MapUI.lua L3690-3707](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3690-L3707)

### P2-2　成立　接交任务反查

五种反向关系都与 QREQ 逐对相等。idxStep 取出任务后才请求文本，冷读 nil 即丢该项，空队列仍是真值，OnDataDecoded 为空。连 ReleaseCaches 调用的重置函数也没将该队列置空。预热后首次读取成功是反例。另有 NPC 来源副本差异，见 F15。

**建议与验收**　就绪后出队，重置时撤销旧任务并重建队列。分别验 NPC 196、物体 31 和任务 248 两端。

[LocalQuestDB.lua L672-684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L672-L684) · [LocalQuestDB.lua L699-755](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L699-L755) · [LocalQuestDB.lua L1042-1043](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L1042-L1043) · [SearchStore.lua L177-192](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L177-L192) · [SearchStore.lua L347-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L347-L354) · [LocalQuestDB.lua L337-353](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L337-L353) · [LocalQuestDB.lua L685-697](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L685-L697) · [LocalQuestDB.lua L757-775](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L757-L775)

### P2-3　成立　回车可能跳错行

下拉可见时方向键改变 T.sel。回车先启动新搜索再取 T.results。同步完成会回首行，若分帧尚未完成则可能拿到过期行或空结果。只有一条且输入未变时不易观察。

**建议与验收**　相同查询按稳定身份提交，新查询完成后再决定。分别验第二行、改词立即回车、首次尚无结果。

[TopSearch.lua L376-403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L376-L403) · [TopSearch.lua L541-564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L541-L564) · [SearchBar.lua L172-175](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchBar.lua#L172-L175) · [TopSearch.lua L225-243](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L225-L243)

### P2-4　限定　关闭和延时跳转

清空文本早退前没有推进搜索序号，但 Render 对空文本会隐藏。非空失焦、选择其他结果、旧模型回调与延时选首领仍可能覆盖较新目标。普通副本与意图搜索的定时调用分开计算。团本缺少定位是另一条链，见 F19。

**建议与验收**　关闭、换词、选择目标和详情重绘共享取消标记，旧回调比较当前对象。含快速 NPC→物品切换与地图跳转。

[TopSearch.lua L165-170](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L165-L170) · [TopSearch.lua L420-440](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L420-L440) · [TopSearch.lua L509-536](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L509-L536) · [ModuleSearch.lua L511-525](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L511-L525) · [IntentSearch.lua L841-848](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L841-L848) · [TopSearch.lua L225-238](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L225-L238) · [QuestSearchUI.lua L4379-4404](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4379-L4404) · [QuestSearchUI.lua L5660-5733](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5660-L5733) · [QuestSearchUI.lua L5792-5824](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5792-L5824)

### P2-5　成立　预览干扰副本小地图

预览可把真实外壳移到设置页并将楼层置 1。初始没有 curId 时不会还原空值。退出仅隐藏外壳，子框仍可能 IsShown，影响待办地图卡、自动逻辑及可见判断。遇无图分支、打开大地图或切大区会有其他隐藏路径。

**建议与验收**　先标记确有预览，保存外壳与子框显隐、空 ID、楼层、锚点和比例。测从未开地图、已有小地图、无预览直接切设置。

[MapWindow.lua L1607-1625](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L1607-L1625) · [MapWindow.lua L1946-1984](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L1946-L1984) · [MapWindow.lua L2091-2110](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2091-L2110) · [SettingsUI.lua L6617-6629](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6617-L6629) · [MapWindow.lua L2058-2062](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2058-L2062) · [MapWindow.lua L2237-2239](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2237-L2239) · [MapWindow.lua L2266-2274](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2266-L2274) · [MapWindow.lua L2452](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2452) · [MapWindow.lua L2504-2507](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2504-L2507) · [MapWindow.lua L2582-2587](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2582-L2587) · [ZoneOrb.lua L4391](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L4391)

### P2-6　限定　搜索缓存与全量 GC

内页自身 shown 时 45 秒检查可续期，正常关外层是否会触发完整释放未证。若完整调用链走通，两次清数据叠加内外两处全量 GC 合计四次。静态奖励被清时 REV_MEMO 未同步重置，已建与未建反查会分叉。普通关窗不能据此计四次。

**建议与验收**　先分离静态数据和可重建缓存，统一失效，再按实际可见性决定释放。分开跟踪定时器、驻留表和 GC 次数。

[QuestSearchUI.lua L1553-1561](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1553-L1561) · [QuestSearchUI.lua L5904-5938](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5938) · [QuestSearchUI.lua L6113-6143](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6113-L6143) · [DungeonUI.lua L14355](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14355) · [SearchStore.lua L386-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L438) · [QuestSearchUI.lua L2276-2300](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L2276-L2300) · [QuestSearchUI.lua L4662](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4662) · [QuestSearchUI.lua L5523-5536](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5523-L5536)

### P2-7　成立　共享菜单重复建框

实际构造时创建一个外框及每行按钮，关闭隐藏并解除父级。再次点击同一已开按钮只关闭，不应按点击总次数推算分配。未由静态代码推出每小时内存增长。同类情况还出现在指南方案菜单，每次先隐藏旧子项再按筛选结果新建按钮和字体。

**建议与验收**　缓存外框和固定行数的按钮，清旧回调。测反复展开、关闭、子菜单和重新绑定。

[Hui.lua L1421-1443](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1421-L1443) · [Hui.lua L1475-1479](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1475-L1479) · [Hui.lua L1540-1548](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1540-L1548) · [Hui.lua L1699-1722](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1699-L1722) · [TalentTabUI.lua L643-659](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L643-L659) · [TalentTabUI.lua L691-715](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L691-L715)

### P2-8　限定　背包事件与重画

0.3 秒合并事件后仍可强制扫描。未建管理窗时跳过绘制，曾建后隐藏仍可能重画。移出或跳过会经名单函数刷新，再显式更新。Get 有缓存，两次绘制不能直接计两次全包扫描。

**建议与验收**　按待补 ID 过滤信息事件，隐藏时只记变更。保护和摧毁前仍须读最新槽位。

[BagCleanup.lua L331-345](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L331-L345) · [BagCleanup.lua L394-418](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L394-L418) · [BagCleanupUI.lua L338-345](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L338-L345) · [BagCleanupUI.lua L382-415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L382-L415) · [BagCleanup.lua L132-140](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L132-L140) · [BagCleanup.lua L347-353](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L347-L353)

### P2-9　修正　专业物品回填

SweepNames 的多返回被短路表达式丢弃，确有调度入口。另一处 UnpriceMatsText 读复数 unpricedMats，仓内只找到读取，常规路线写单数 unpricedMat，后者直接走 PD.ItemName。普通材料必定显示编号的推断不成立。另有品质或悬停到货回填。

**建议与验收**　修正真实调度入口并核对每个 ID 是否已就绪。若保留复数字段，单独构造其输入，不能把它当作常规触发频率。

[ProfessionUI.lua L9931-9952](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L9931-L9952) · [ProfessionUI.lua L18892-18916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L18892-L18916) · [ProfHostBridge.lua L432-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfHostBridge.lua#L432-L438) · [ProfTooltips.lua L477-478](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L477-L478) · [ProfTooltips.lua L514-515](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L514-L515) · [ProfTooltips.lua L670-676](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L670-L676) · [ProfessionUI.lua L2393-2424](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L2393-L2424) · [ProfessionUI.lua L18914-18922](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L18914-L18922) · [ProfRouteAuto.lua L1936](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfRouteAuto.lua#L1936) · [ProfRouteAuto.lua L2067-2082](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfRouteAuto.lua#L2067-L2082) · [ProfessionUI.lua L25191-25215](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L25191-L25215)

### P3-1　限定　可选预构建残留任务

仅开启 dfPrebuild。8 个候选均主动续排，返回 nil 又被调度器保留，持续隐藏且无异常时可有 9 份队列回调。可见判断先于结束判断，窗口再显示时每次调用还可各挂 0.5 秒计时器。9 不是所有待执行工作的上限。

**建议与验收**　只保留一种续排，结束显式 true，等待只挂一个计时器。分别记录队列深度、未到期计时器和实际建页次数。

[Core.lua L1022-1059](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1022-L1059) · [Core.lua L1220-1264](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1220-L1264) · [DungeonUI.lua L14268-14305](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14268-L14305) · [Core.lua L1255-1272](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1255-L1272)

### P3-2　观察　登录模块加载

七个包按需标记与开关驱动登录加载可以同时成立，搜索包标记 0。快捷栏重置会改变模块意愿。仅凭 TOC 或登录调用不能证明性能缺陷。

**建议与验收**　固定模块开关和存档，分开测文件加载、初始化、首开成本，保留为策略观察。

[Core.lua L40-57](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L40-L57) · [Core.lua L110-120](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L110-L120) · [Core.lua L1454-1463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1454-L1463) · [Core.lua L1521-1541](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1521-L1541) · [DungeonsForeverSearch.toc L14-16](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L14-L16) · [SettingsUI.lua L2157-2161](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2157-L2161) · [Core.lua L196-206](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L196-L206)

### P3-3　限定　预算与 GC 拆分

核心按帧初始紧急队列决定战斗门槛，紧急队列排空且还有预算才轮到普通任务。延后列表尚未放回，P3-1 可以反复满足前置条件。模块自身另有战斗判断。三处全局回收调参是尝试，任务总览有独立恢复。

**建议与验收**　进普通队列前复核战斗。分别验紧急任务残留和无紧急任务，记录全局参数是否接受，不从预算相加推算真实帧耗。

[Core.lua L1232-1248](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1232-L1248) · [ModulePaint.lua L101-148](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L101-L148) · [ModulePaint.lua L233-264](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L233-L264) · [ProfPaint.lua L360-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfPaint.lua#L360-L375) · [DungeonUI.lua L1911-1924](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L1911-L1924) · [DungeonUI.lua L2767-2773](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L2767-L2773) · [DungeonUI.lua L4480-4483](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L4480-L4483) · [Core.lua L979-980](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L979-L980) · [Core.lua L1039-1058](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1039-L1058) · [Core.lua L1265-1272](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1265-L1272)

### P3-4　限定　自动诊断与首绘

dfAutoTest 下 CreateFrame 正常还原，其余包装未见同样清理。自动尖峰按帧号乘固定时长，样本另有限制。普通页面还共用一个当前样本，外层打开装备后内层再次 Begin 会提前提交上段，随后外层就绪可关闭内层。无标记超时沿用旧时间。

**建议与验收**　包装逐一复原，计数与样本分离。用独立页面序号关联 Begin 与实际完成，验证异步迟到不会污染下一页。

[Core.lua L1084-1115](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1084-L1115) · [Core.lua L1153-1185](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1153-L1185) · [Core.lua L1386-1434](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1386-L1434) · [DungeonUI.lua L14388-14399](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14388-L14399) · [GearUI.lua L4677-4684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L4677-L4684) · [DungeonUI.lua L14338](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14338) · [GearUI.lua L4387-4411](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L4387-L4411) · [ModulePaint.lua L249-270](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L249-L270)

### P3-5　成立　变量作用域

货币提示先读后声明主要影响获取说明，价格另走 vcur。传奇独立文件满足装载条件时覆盖同名空间，步骤框可显示，发光调用却不在原局部作用域。若跳过发光仍可能记为已处理。全局写入尚无跨插件冲突实证。

**建议与验收**　提前声明或明确导出。用商人 227853、货币 3469 区分价格和说明，分开验步骤框和发光。

[GearUI.lua L1097-1108](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1097-L1108) · [MainFrame.lua L1577](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L1577) · [BisUI.lua L3115-3118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/BisUI.lua#L3115-L3118) · [LocalQuestDB.lua L850-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L850-L853) · [DungeonsForeverClass.toc L42-44](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/DungeonsForeverClass.toc#L42-L44) · [TierUI.lua L824](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L824) · [TierUI.lua L3354-3367](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3354-L3367) · [LegendaryUI.lua L1-20](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L1-L20) · [LegendaryUI.lua L1064](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L1064) · [GearUI.lua L1030-1038](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1030-L1038) · [GearUI.lua L1815-1823](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1815-L1823) · [Data_GearVendorGoods.lua L7-17](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/Data/Data_GearVendorGoods.lua#L7-L17) · [LegendaryUI.lua L1062-1065](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L1062-L1065)

## 五、新增 · 天赋方案和加点

### F01　P1　切换职业后可把旧点数保存到另一职业

职业指南有一份共用的模拟点数。切换职业只改当前职业并重绘，隐藏时保留模拟。未选预设且没有匹配的 pick 时，渲染仅在 UI.mock 不存在时才创建空表。保存却按新职业取列表，直接复制旧点数。

**样本与范围**　圣骑士导入 5--，首个节点精神集中上限 5。切换战士后，强化英勇打击上限 3，可按原数显示 5/3 并保存到 warrior。若 cur 是有效数字则会套用新职业的同序号预设，故不一定残留原点数。

**建议与验收**　职业切换时按职业恢复独立草稿和选中项。保存前验证职业与整棵树。测圣骑士→战士→圣骑士，以及两个职业都存在序号 1 的情况。

[TierUI.lua L625-627](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L625-L627) · [TierUI.lua L3216-3224](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3216-L3224) · [TierUI.lua L3411-3431](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3411-L3431) · [TalentTabUI.lua L58-81](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L58-L81) · [TalentTabUI.lua L570-580](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L570-L580) · [TalentTabUI.lua L620-640](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L620-L640) · [TalentTabUI.lua L873-895](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L873-L895) · [TalentTabUI.lua L1550-1555](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1550-L1555) · [TalentTabUI.lua L1591-1599](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1591-L1599) · [TalentTabUI.lua L1809-1842](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1809-L1842) · [Data_TalentTrees.lua L5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentTrees.lua#L5) · [Data_TalentTrees.lua L66](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentTrees.lua#L66)

### F02　P1　指南的旧菜单可能把删除或改名指向下一条

菜单创建时保留旧名称和序号。保存到满 20 条的列表时首条被移除，菜单没有重建。删除确认重新按可变数组的旧下标取对象，改名同样按旧下标写。

**样本与范围**　有甲、乙等 20 条，保持“我的”展开再点保存。若原菜单仍能交互，原首行和弹窗写甲，实际索引 1 已是乙。甲因 T01 被移除，确认后乙也可能被删。列表没变时删除循环不会自行连删。需要实机核对菜单遮挡与点击可达性。

**建议与验收**　列表变更关闭旧菜单，确认时用打开菜单时捕获的对象或稳定 ID 复核。过期只提示重选。分别验 19、20 条及同名两条。

[TalentTabUI.lua L643-659](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L643-L659) · [TalentTabUI.lua L698-715](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L698-L715) · [TalentTabUI.lua L768-790](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L768-L790) · [TalentTabUI.lua L816-823](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L816-L823) · [TalentTabUI.lua L849-852](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L849-L852) · [TalentTabUI.lua L1550-1564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1550-L1564)

### F03　P2　原生页载入自定义方案后，再进页面可能撤销编辑

自定义条目的序号为预设数加自定义序号。刷新时 SyncPlanTag 只到预设列表里找，因而清掉方案标记，名称和顺序可回退到推荐。最初点数已载入，旧 selPts 却未随标记清空。后续点击仅在 NP.plan 存在时更新 selPts。

**样本与范围**　原生增强页已成功建立，战士载入一份 1--，改到 2-- 后用增强标签离开并返回。无中间改选时 Enter 会把旧 1-- 复制回去，随后可能又写入 sim。命名方案本身仍在。

**建议与验收**　用不同标识区分预设和自定义。进入页面只恢复有效草稿，验选中名称、顺序、编辑点数和重载四处一致。

[NativeTalentPage.lua L253-256](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L253-L256) · [NativeTalentPage.lua L363-385](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L363-L385) · [NativeTalentPage.lua L619-652](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L619-L652) · [NativeTalentPage.lua L944-949](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L944-L949) · [NativeTalentPage.lua L1010-1028](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1010-L1028) · [NativeTalentPage.lua L1193](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1193) · [NativeTalentPage.lua L1915-1919](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1915-L1919) · [NativeTalentPage.lua L1985](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L1985) · [NativeTalentPage.lua L2395-2406](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2395-L2406) · [NativeTalentPage.lua L2967-2989](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L2967-L2989) · [NativeTalentPage.lua L3187-3189](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L3187-L3189) · [NativeTalentPage.lua L3278-3295](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L3278-L3295)

### F04　P2　保存和导出的模拟与一键加点的目标可能不同

载入方案时点数被复制两次。手改、清空、保存及导出修改或读取 mock.pts，一键加点按 planAlloc 计算剩余序列。清空模拟仍可看见原方案的待加点。导入后 planAlloc 被清空，提前返回，旧 seq 单独留存不会继续执行。

**样本与范围**　战士选“武器·升级”再清空，导出可为 --，若能读实时配置且有余点，确认框仍可列出旧方案。另验合法导入 1-- 后一键提示“一致”。可能有意区分推荐和模拟，仍须确认才能提交，未证实真的错加。

**建议与验收**　明确标出将应用的方案、当前模拟和实际差异。没有目标时禁用操作并说明原因。实机只观察确认框，取消即可。

[Data_TalentPlans.lua L4](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentPlans.lua#L4) · [TalentTabUI.lua L605-617](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L605-L617) · [TalentTabUI.lua L855-895](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L855-L895) · [TalentTabUI.lua L1526-1555](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1526-L1555) · [TalentTabUI.lua L1639-1654](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1639-L1654) · [TalentTabUI.lua L340-351](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L340-L351) · [TalentTabUI.lua L390-417](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L390-L417) · [TalentTabUI.lua L953-1017](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L953-L1017)

### F05　P2　手动模拟可绕过前置天赋并保存

指南提示能识别前置未满，左键只看节点上限、本系累计和总点数，未用前置检查。两页右键都能减掉被后续节点依赖的点数。指南按全系点数判断层级，还会把本层及更深的点计入。

**样本与范围**　战士武器前 3 格分别投 3、5、2，共 10 点，跳过第 5 格强化战术掌握直接点第 7 格愤怒掌控。数据明确要求第 5 格点满 3。原生页在成功构建依赖表时会拦左键。149 份预设没有这个异常。

**建议与验收**　增减、导入、保存共用同一套整树检查。可允许临时编辑，但不应将未满足依赖的草稿标为可用。

[Data_TalentTrees.lua L5-11](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_TalentTrees.lua#L5-L11) · [TalentTabUI.lua L128-130](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L128-L130) · [TalentTabUI.lua L145-159](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L145-L159) · [TalentTabUI.lua L1639-1653](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1639-L1653) · [TalentTabUI.lua L1550-1555](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TalentTabUI.lua#L1550-L1555) · [NativeTalentPage.lua L619-652](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L619-L652) · [NativeTalentPage.lua L679-689](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L679-L689) · [NativeTalentPage.lua L816-821](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/NativeTalentPage.lua#L816-L821)

## 六、新增 · 设置和地图

### F06　P2　重置图钉后，新输入的大小和层级可能被覆盖

通用设置重置删除配置表，重建的 qc 只补表与 scope。地图端首次读取见 sizeVer、layerVer 缺失，会直接覆盖为 18、above。scope.take 未填时设置显示关闭，地图默认开启。

**样本与范围**　从通用设置重置图钉，首次 wpCfg 之前设 32 和 Questie 之下，再开地图读配置。若已先运行 wpCfg，标记齐全便避开。专用图钉窗的重置会立即调用它。

**建议与验收**　读写都走同一初始化和迁移入口，先补默认再接受输入。验两个重置入口和先开地图、后开地图的次序。

[SettingsUI.lua L2191-2194](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2191-L2194) · [SettingsUI.lua L2329-2344](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2329-L2344) · [SettingsUI.lua L5252-5255](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5252-L5255) · [SettingsUI.lua L5275-5283](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5275-L5283) · [MapUI.lua L5688-5720](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L5688-L5720) · [MapUI.lua L5792](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L5792) · [MapUI.lua L5815](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L5815) · [MapUI.lua L6241-6247](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L6241-L6247)

### F07　P2　已重置的路线配色和序号大小可被写回

重置删掉存档键，应用逻辑只在保存值存在时更新运行态配色和大小。图钉菜单切首领会保存整组地图状态，再将内存旧值写回。

**样本与范围**　改过配色和大小后重置副本地图，切一下首领图钉再重载。无后续整组保存时不能断定旧值会永久保留。另有新档显示大小 20、数据初值 16 的差异。

**建议与验收**　重置同时恢复内存默认值，图钉只保存自身字段。对照重置后立即重载和先切图钉再重载。

[SettingsUI.lua L2180-2190](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2180-L2190) · [SettingsUI.lua L2385-2403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2385-L2403) · [SettingsUI.lua L5202](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5202) · [MapUI.lua L2930-2938](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L2930-L2938) · [MapUI.lua L2946-2963](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L2946-L2963) · [MapUI.lua L3012-3018](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3012-L3018) · [MapUI.lua L3448-3453](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3448-L3453) · [MapUI.lua L4434-4437](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L4434-L4437) · [MapUI.lua L4492-4499](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L4492-L4499) · [Data_Route.lua L2439](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_Route.lua#L2439)

### F08　P2　路线精度档位没有接入实际采样

设置把档位乘到 M.ROUTE_STEP 并触发重绘。详情与世界地图实际调用 RouteDraw，线段、星点、圆点分别读取绘制器自己的步长，未找到 M.ROUTE_STEP 或 mapStep 进入这些计算的路径。

**样本与范围**　固定一条路线、比例和绘制样式，低、中、高分别可以保存不同档位。静态只能证明这条设置没传进去，不能声称帧率下降多少。

**建议与验收**　将明确的采样参数传给绘制器，分别计数线段、星点、圆点。在重载及两种地图上复查。

[SettingsUI.lua L2397-2408](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2397-L2408) · [SettingsUI.lua L2423-2434](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2423-L2434) · [SettingsUI.lua L5197-5204](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5197-L5204) · [MapUI.lua L307](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L307) · [MapUI.lua L3390-3423](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3390-L3423) · [MapOnWorld.lua L973-996](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapOnWorld.lua#L973-L996) · [RouteDraw.lua L12](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RouteDraw.lua#L12) · [RouteDraw.lua L328](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RouteDraw.lua#L328) · [RouteDraw.lua L346](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RouteDraw.lua#L346) · [RouteDraw.lua L418](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RouteDraw.lua#L418) · [RouteDraw.lua L463-472](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RouteDraw.lua#L463-L472)

### F09　P3　大地图允许填 150%，实际只应用到 130%

设置允许 75% 至 150%，地图窗口应用范围是 70% 至 130%。首次建窗应用不带保存标记，存档可以仍为 150%，实际内部比例和窗口标签则为 130%。

**样本与范围**　非战斗时先在设置填 150%，再首次建窗。旧窗复用还可能沿用旧比例，不能假定每次打开都重读配置。

**建议与验收**　两处共用边界和设置函数。测 75%、130%、135%、150% 和重载后的标签值。

[SettingsUI.lua L5240-5241](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5240-L5241) · [MapWindow.lua L24](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L24) · [MapWindow.lua L305-323](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L305-L323) · [MapWindow.lua L632-636](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L632-L636) · [MapWindow.lua L1059-1060](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L1059-L1060) · [MapWindow.lua L2416-2439](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2416-L2439)

### F10　P2　小地图按钮重置后可能仍然写旧表

随包 LibDBIcon 注册时保存 db 表引用，拖动直接写该表。其它页更改显示和位置只写字段，重置则将 ui.minimap 置空。仓内没有实现 ApplyMinimapIcon，后续新表没有重新绑定。

**样本与范围**　前提是按钮已经按随包库成功注册。重置后拖动，再改设置位置并重载，两个入口可写不同对象。正常重新注册会按届时存档恢复。

**建议与验收**　保留表身份并调用库的 Refresh，或者在换表时明确重绑。对照设置移动、拖动、重置、重载。

[SettingsUI.lua L2210-2215](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2210-L2215) · [SettingsUI.lua L5353-5360](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5353-L5360) · [MainFrame.lua L2396-2416](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L2396-L2416) · [LibDBIcon-1.0.lua L203](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua#L203) · [LibDBIcon-1.0.lua L254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua#L254) · [LibDBIcon-1.0.lua L410-422](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua#L410-L422)

### F11　P3　按钮音效关闭没有持久化

设置读写 ns.options.buttonSound，播放时也读取它。主模块启动时在内存默认开启，未找到从保存变量恢复该偏好的路径。

**样本与范围**　关闭后本次会话可以静音，重载后会重新按默认开启。如果仅设计为本次静音，应标注有效期。

**建议与验收**　采用统一持久键并在播放前初始化，或标明仅本次。测重载和重置其它页。

[Core.lua L179-180](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L179-L180) · [Core.lua L832](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L832) · [SettingsUI.lua L2211-2213](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2211-L2213) · [SettingsUI.lua L5353-5359](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5353-L5359) · [DungeonsForever.toc L14](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/DungeonsForever.toc#L14)

## 七、新增 · 搜索和跳转

### F12　P2　名称中含有数字，反而挡住同号任务或物品

独立页分页只查名称，物品和任务的客户端兜底以整类结果为空为条件。其他条目的名称只要含有同一串数字，就能挡住精确编号的兜底。与 N06 的普通 NPC、T07 的假命中触发条件不同。

**样本与范围**　在完整主名称页且没有额外缓存时，输入 1200，只按名称命中 7940、7981 两个奖券任务，1200“黑暗深渊中的恶魔”不进入探测。输入 711 只撞到物品 8524 的 4711，711“破布手套”不进物品兜底。主表有 1 个探测范围内任务和 18 个物品符合这种数字冲突条件。顶部另有判断。

**建议与验收**　精确 ID 单独查询和置顶，名称命中仅作补充。加上前导零、关闭客户端补名、同号跨类型对照。

[QuestSearchUI.lua L751-779](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L751-L779) · [QuestSearchUI.lua L873-875](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L873-L875) · [QuestSearchUI.lua L916-924](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L916-L924) · [QuestSearchUI.lua L957-961](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L957-L961) · [LocalQuestDB.lua L996-1021](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L996-L1021) · [TopSearch.lua L287-311](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L287-L311) · [DungeonsForeverSearch.toc L3022](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L3022) · [DungeonsForeverSearch.toc L3161](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L3161) · [DungeonsForeverSearch.toc L4741](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4741) · [DungeonsForeverSearch.toc L4797](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4797)

### F13　P2　补表有同名任务时，可能删掉主表中的其他有效 ID

补表当前可枚举的名字被收为集合。当主表有同名、其 ID 未在补表且 __cli 也为空时，只要客户端接口存在却没给出名称，该候选就会被滤掉。与 N08 不同，这里主表本来已有结果。

**样本与范围**　“最后的奖赏”主表 34 个 ID，8 个在补表。让补表中这一名称可枚举，客户端连续空返回，可从 34 个筛到 8 个。8999 与 84204 在要求表职业值分别是 1024 和 4。全库有 19 个名称、95 个主表独有 ID 符合重名条件。接口不存在或已有客户端名时不会照此删。

**建议与验收**　以 ID 去重。未返回客户端名应保留本地结果并标记来源。对照冷搜、预热补表、客户端有名和接口缺失。

[QuestSearchUI.lua L220-229](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L220-L229) · [QuestSearchUI.lua L642-654](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L642-L654) · [QuestSearchUI.lua L834-875](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L834-L875) · [SearchStore.lua L366-379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L366-L379) · [DungeonsForeverSearch.toc L426](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L426) · [DungeonsForeverSearch.toc L4317](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4317) · [DungeonsForeverSearch.toc L4822](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4822)

### F14　P2　独立搜索已找到物体，却没有物体标签可选

扫描顺序包含 object，结果和数量已填入。独立页只创建任务、NPC、物品、区域四个标签，执行重查还会主动切离 object。顶部的 OpenAt 却能在 Apply 之后重新指定该类别。

**样本与范围**　“石狮子”在四张主名称表仅有物体 31 命中。对照独立页手输和顶部点选同一物体。若其他提供者补出结果也不会增加物体标签。月亮井还会叠加 N07 的截断。

**建议与验收**　让标签列表、结果选择和重查使用同一类别定义。验纯物体命中、顶部跳入后重查、清空与返回。

[DungeonsForeverSearch.toc L9-12](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L9-L12) · [DungeonsForeverSearch.toc L4156](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4156) · [QuestSearchUI.lua L51-52](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L51-L52) · [QuestSearchUI.lua L753-779](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L753-L779) · [QuestSearchUI.lua L1563-1574](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1563-L1574) · [QuestSearchUI.lua L5996-6008](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5996-L6008) · [TopSearch.lua L33-38](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L33-L38) · [TopSearch.lua L417-431](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L417-L431) · [QuestSearchUI.lua L5792-5818](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5792-L5818)

### F15　P2　任务详情与反向检索采用的 NPC 关系存在差异

QREQ 的发放、交付关系与 NPCSTART、NPCEND 完全一致。详情却从另一份 questStartEnd 回退，未用 GetQuest 已给出的 startedByNpc、finishedByNpc。比较两套关系，发放相差 83 个任务、交付相差 69 个，去重共 91 个任务。即使异步加载全完成仍存在差异。

**样本与范围**　687 在 QREQ 由 2786 和 2787 发放，详情副本只有 2787。7562 还出现详情独有 5753。60860 的另一表有数据而 QREQ 缺整行。不能由此认定哪份与服务器一致，也不能直接删除或无条件合并。

**建议与验收**　按 ID 列差异并注明来源。确定权威源后共用，保留缺行兜底。用 687、7562、78124、60860 分别验一对多、冲突与缺行。

[LocalQuestDB.lua L412-417](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L412-L417) · [LocalQuestDB.lua L454-455](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L454-L455) · [LocalQuestDB.lua L654-665](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L654-L665) · [LocalQuestDB.lua L924-925](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L924-L925) · [QuestSearchUI.lua L4578-4618](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4578-L4618) · [QuestSearchUI.lua L4950-4958](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4950-L4958) · [DungeonsForeverSearch.toc L2885](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L2885) · [DungeonsForeverSearch.toc L4317](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4317) · [DungeonsForeverSearch.toc L4490](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4490) · [DungeonsForeverSearch.toc L4541](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4541)

### F16　P2　同件物品的奖励来源与相关任务数量可能不一致

将三种数据都还原成去重的物品、任务对。静态奖励有 3982 对，压缩奖励与 ITEMQ 的 w 都是相同的 3954 对。28 对差异涉及 18 个任务、23 件物品，其中 17 件在 ITEMQ 完全没有行。列表、状态标签和“相关任务”直接使用 ITEMQ。

**样本与范围**　物品 17726“熏木农场特殊礼物”可在独立奖励来源显示 6984、7045，关联列表却没有这两条。不同于 T13，这里等到解析结束也补不出。已有独立合并逻辑的提示框不能一概算漏项。

**建议与验收**　复核资料生成版本，在构建时校验关系对。保留收集、道具、发放、奖励各自语义。对照 17726、6076、182。

[Data_QuestRewards.lua L909](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestRewards.lua#L909) · [Data_QuestRewards.lua L915](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestRewards.lua#L915) · [DungeonsForeverSearch.toc L383](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L383) · [DungeonsForeverSearch.toc L4608](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4608) · [QuestSearchUI.lua L1218-1224](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1218-L1224) · [QuestSearchUI.lua L1244-1254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1244-L1254) · [QuestSearchUI.lua L1293-1301](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1293-L1301) · [QuestSearchUI.lua L2278-2300](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L2278-L2300) · [QuestSearchUI.lua L5523-5536](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5523-L5536) · [QuestSearchUI.lua L5617-5634](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5617-L5634) · [TipLines.lua L170-189](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/TipLines.lua#L170-L189) · [TipLines.lua L371-386](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/TipLines.lua#L371-L386)

### F17　P2　区域“可接取”筛选会放过明确不满足条件的任务

默认筛选依赖阵营和主包的职业、专业、种族检查。身份检查缺少主包记录时可放行，未直接使用 QREQ 的职业与最低等级。状态只参与计数，未用于排除已接、已完成任务。

**样本与范围**　6721“猎人之道”在区域 1537，最低 10、种族值 8、职业值 4。主包的副本任务与专业表没有此 ID。低等级联盟人类法师仍可能通过。若设计目标是“角色相关的进度”，保留已完成有意义，但标签“可接取”会误导。

**建议与验收**　将角色相关、当前可接和完成进度明确分开。验缺主包行、职业不符、等级不足、已完成、可重复任务。

[QuestSearchUI.lua L3669-3688](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3669-L3688) · [QuestSearchUI.lua L5091-5106](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5091-L5106) · [QuestSearchUI.lua L5141-5147](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5141-L5147) · [QuestSearchUI.lua L5174-5202](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5174-L5202) · [DungeonUI.lua L8981-8993](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L8981-L8993) · [DungeonUI.lua L9388-9408](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9388-L9408) · [DungeonUI.lua L9430-9435](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9430-L9435) · [DungeonUI.lua L9506-9525](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L9506-L9525) · [LocalQuestDB.lua L641-645](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L641-L645) · [DungeonsForeverSearch.toc L4317](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4317) · [DungeonsForeverSearch.toc L4769](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4769) · [QuestSearchUI.lua L3631-3651](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3631-L3651) · [QuestSearchUI.lua L3690-3698](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3690-L3698)

### F18　P2　首次搜索未得到藏品名称，后续仍可能漏掉入口

顶部每次非空查询都会遍历提供者。坐骑和宠物首次创建列表时跳过尚无名称的条目，之后直接返回旧表，未见数据到货时补齐。此路径不依赖 N05 的八类构建器。

**样本与范围**　以 4401 机械松鼠笼为例，初次未取到物品名且无覆盖名时不加入宠物列表。后来主物品名称可命中，藏品入口仍可能没有。首次已有名称则正常。

**建议与验收**　未就绪的 ID 保留待补状态，模块加载或名称到货时补齐。对照先搜其他词、首次就搜宠物和完全预热。

[TopSearch.lua L276-285](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L285) · [ModuleSearch.lua L587-601](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L587-L601) · [ModuleSearch.lua L617-644](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L617-L644) · [ModuleSearch.lua L671-680](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L671-L680) · [Data_CollectionPets.lua L3-8](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/Data/Data_CollectionPets.lua#L3-L8) · [DungeonUI.lua L5660-5668](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L5660-L5668) · [DungeonsForeverSearch.toc L3075](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L3075)

### F19　P2　顶部团本首领结果只把玩家带到团本

掉落提供者的结果 ID 内已带团本和首领，打开函数只取前两段。普通副本另按名字选中掉落首领，团本只调用 OpenDetail(团本名)，已在同一详情时还可能直接返回。

**样本与范围**　在注册时有团本映射的前提下，寒嚎和翁布里诺斯都只传“深穴”。上次选择或默认首领恰好匹配时看不出差异。意图搜索另有定位逻辑。

**建议与验收**　保留首领键，在当前详情完成后一次定位。分别点两个首领，确认落点不同，并覆盖快速连续点击。

[ModuleSearch.lua L511-559](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L511-L559) · [ModuleSearch.lua L564-585](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L564-L585) · [RaidUI.lua L70-77](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RaidUI.lua#L70-L77) · [RaidUI.lua L1017-1044](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/RaidUI.lua#L1017-L1044) · [Data_DungeonLoot.lua L3-4](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonLoot.lua#L3-L4) · [Data_DungeonLoot.lua L12](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonLoot.lua#L12) · [IntentSearch.lua L807](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L807) · [IntentSearch.lua L841-845](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L841-L845)

### F20　P2　物品头部的来源分类读取了本地库未提供的字段

任务来源判断请求 startQuest、questRewards，物品字段分支没有提供它们。副本掉落判断依赖 LocalZoneDB.IsDungeonZone，随包对象只提供地图号转换。列表和详情头部共用此分类器，正文另有奖励和掉落补充。

**样本与范围**　12563 有发放关系，6076 是任务奖励。7230 在掉落表明确属于重拳先生，但 646 的坐标为负，位置过滤后不应断言一定误标为世界掉落。能确认的是这里没有算出副本来源，正文仍能补出。

**建议与验收**　统一列表与正文的分类依据，保留无坐标但有副本来源的记录。对比三个 ID 的列表、标题、正文。

[QuestSearchUI.lua L103-104](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L103-L104) · [QuestSearchUI.lua L251-273](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L251-L273) · [QuestSearchUI.lua L1162-1216](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1162-L1216) · [QuestSearchUI.lua L1382-1386](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1382-L1386) · [QuestSearchUI.lua L5224-5232](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5224-L5232) · [QuestSearchUI.lua L5537-5546](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5537-L5546) · [LocalQuestDB.lua L442-453](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L442-L453) · [LocalQuestDB.lua L957-971](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L957-L971) · [Data_DungeonLoot.lua L437-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Data/Data_DungeonLoot.lua#L437-L438) · [DungeonsForeverSearch.toc L806](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L806) · [DungeonsForeverSearch.toc L1275](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L1275)

### F21　P2　装备和 BIS 候选共用去重键，BIS 打开函数还指向装备页

普通物品先入候选，模块项后入。去重把 gear、bis 归为 item，同 ID 只留首条，排序前已丢其他跳转。即使 BIS 项单独入围，openBis 先打开 Gear，随后 BG.Open 并不负责切换至 Bis，未建页时直接返回。

**样本与范围**　7230 在三个库同名同 ID。861 个 BIS 编号都在装备库且与主物品名逐个相同，同 ID 装备与 BIS 中 827 个同名。是否同时入围取决于 N05、查询、类别上限与加载时序。合并重复项可能有意，独立落点缺失仍需核对。

**建议与验收**　同一结果可提供多种跳转，或按目的页去重。先验 N05 再验普通物品、装备、BIS 各自落点，另测单独命中 BIS。

[TopSearch.lua L276-285](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L285) · [TopSearch.lua L312-323](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L312-L323) · [TopSearch.lua L380-401](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L380-L401) · [ModuleSearch.lua L231-238](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L231-L238) · [DungeonUI.lua L14324-14332](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14324-L14332) · [DungeonUI.lua L14374-14390](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14374-L14390) · [BisUI.lua L6138-6149](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/BisUI.lua#L6138-L6149) · [IntentSearch.lua L127](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L127) · [DungeonsForeverSearch.toc L18](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L18) · [DungeonsForeverSearch.toc L3133](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L3133)

## 八、验收次序和审计边界

| 场景 | 首轮对照 | 再次对照 | 合格条件 |
| --- | --- | --- | --- |
| 方案保全 | 同职业 19、20、21、40 条，各存一次 | 菜单保持展开、换职业、新旧档同号、混合大小写、重载两次 | 命名方案只按确认的目标变化，迁移重复执行结果稳定。 |
| 模拟与加点 | 5--、1--、abc、清空模拟 | 退出再进、切职业、查看确认框后取消 | 无效输入不覆盖草稿，显示目标与计划相符。 |
| 重置 | 改非默认值，单页重置 | 另开缓存页、切图钉、关闭重开、重载、全部重置 | 只改指定字段，控件与运行时和存档一致。 |
| 搜索 | 196、1200、711、石狮子、最后的奖赏、敏捷卷轴 II | 冷搜、只到名称、只到要求、全热、同词重搜 | 精确 ID 始终可用，未就绪不能变成假命中，物体有明确入口。 |
| 资料关联 | 248、687、4903、12563 | 182、6076、17726、7230，分开看列表、标题和正文 | 重绘后无缺失或重项，不用另一块已有结果代替验收。 |
| 持续运行 | 连续切页、关闭、重新打开 | 记录在途计时器、行数、旧提示框引用与回收次数 | 避免旧任务覆盖新内容。帧耗、内存曲线及 GC 停顿另测。 |

建议后续先用独立测试存档或替身验证上述流程。涉及物品、宏、动作条和真实天赋的路径只核对候选及请求参数，保留取消和失败对照。

### 本轮做过的检查

- 对照 GitHub 默认分支 master 及本地固定提交。482 个跟踪文件，302 份 Lua 文件与首轮清单逐个哈希一致。以源码声明的 16001 分支为目标，跨端共用的函数名不代表客户端实测。
- 逐个用 Lua 5.1 编译，不调用生成的函数。重新运行 10 份 TOC 校验、API、敏感值、全局变量扫描与 120 个逻辑文件的 Luacheck。14 份日志与第一、三轮逐份相同。TOC 校验没有报告项。Luacheck 有 8761 条警告、0 个错误，含大量宿主全局变量提示，未按警告总数认定缺陷。
- 独立解析简中天赋树、预设、设置页注册和搜索 TOC 内的压缩数据。重建分页顺序、关系集合、名称冲突和奖励差集。第二、三轮留存的数据结果复算一致。统计均为随包记录或静态条件，不能解读为玩家受影响次数。
- 审计阶段仅在仓库外生成资料，未运行插件、启动客户端、访问玩家存档、执行物品或天赋操作、修改源码或部署。静态检查不能确定服务器资料哪份权威，不能确认受保护接口行为、菜单遮挡、帧耗或长期内存趋势。

### 追溯资料

[第一轮报告](round-1.md)　[第二轮报告](round-2.md)　[第三轮报告](round-3.md)

[四审数据明细](data/cross-check-r4.json)　[复核条目](data/reviewed.json)　[新增条目](data/additions.json)

复核条目按编号、判定、标题、依据、建议、源码位置、原优先级排列。新增条目按编号、优先级、标题、依据、样本、建议、源码位置排列。源码链接统一指向上述固定提交。
