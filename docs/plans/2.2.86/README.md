# 圆圆的无限副本手册 · 优化修复方案

**评审入口**　[四轮审计 PR #40](https://github.com/ayuanbro/DungeonsForever/pull/40) · [可筛选清单](index.html) · [数据差异](search-diff.json)

可直接在 GitHub 的 README.md 变更行批注，或下载 index.html 在浏览器中按编号和优先级筛选。建议先审第一批的 9 项保护措施，再确认天赋满额处理、加点目标、地图缩放范围和资料冲突的取舍。

**结论**　第一批只做 9 项保护措施。先止住可能丢失天赋方案、误处理物品或覆盖玩家设置的路径，再修操作一致性和搜索，最后做性能优化。第一批内按天赋存档、物品、动作条、宏、饰品拆开交付，每项可单独撤回。

> **版本说明**　方案按 2.2.86 的固定提交编写。创建评审分支时，主分支指向 2.2.85。下文所称“新版”、源码行号及数据统计均指 2.2.86。实际动工前请对照届时的主分支复核，尤其是任务搜索、设置重置和数据来源。

**基线**　2026-12-27 · 无限服 16001 简体中文 · Lua 5.1。依据 [2.2.83 四审最终结论](https://github.com/ayuanbro/DungeonsForever/blob/e4b2f967dd7cfb84f0ca24d5f7f92f7ba6619322/docs/audits/2.2.83/round-4.md)，对照 [原仓库 2.2.86 固定提交](https://github.com/ayuanbro/DungeonsForever/tree/596a04c842ee60e90e9f494de5ea4d756e984f84)。页面数、源码入口与测试样本按新版本调整。未对新版做第五轮全量审计。

**范围**　前三轮 44 项里，22 项成立、15 项有触发条件、6 项已修正表述、1 项仅观察。第四轮新增 21 项。下文沿用原优先级 P1 共 9 项、P2 共 45 项、P3 共 11 项。65 项是核对清单，不能据此认定有 65 个已复现的故障。

## 先看新版有什么变化

| 范围 | 复核结果 | 本次决策 |
| --- | --- | --- |
| 天赋方案 | 指南仍在超过 20 条时删除首条，原生页和职业库用 40 条。迁移先按不同来源整理，后合并大小写键，可能提前截断。 | 先保护旧存档，再统一两端保存。 |
| 背包和动作条 | 批量确认后仍调用 BC.Get(true) 重新组队列。动作条仍缺逐槽原值，登录卡仍缺 bestId。 | 先做写入保护，后接通登录卡。 |
| 配置重置 | 仍有 11 页 30 标签。增强页由五项变四项，外观多了画面补偿。原先的增强第五项空重置已不适用。 | 复查快捷栏与模块开关、提示框第 5 和第 6 项、全部重置回报。 |
| 任务查询 | P2-2 已有重试和重置，T06 已补 Starts 与 Finisher，F17 已增加职业、种族、等级与状态分组。区域详情分行加载和首次建索引仍是两段处理。 | 三项先回归，能通过就保留上游实现。T10 单独计时。 |
| 来源冲突 | 五类反查与要求表逐对相符。旧 NPC 资料与要求表仍有差异，详情已优先读新字段。 | F15 重点查缺失时的回退。F16 对照三份奖励资料，不把旧缺口直接写回新版。 |

## 六批交付顺序

| 批次 | 项数 | 工作范围 | 交付标准 |
| --- | ---: | --- | --- |
| 1 · 先保护已保存内容 | 9 | 先取消可能误写的路径，再恢复操作能力。 | 原有方案可恢复，未经确认的摧毁、替换、编辑和换装请求均为零。 |
| 2 · 校验天赋与操作入口 | 8 | 先统一模拟规则，再接真实操作的确认框。 | 导入失败保留草稿，预览与目标一致，不能把未知结果报为成功。 |
| 3 · 修复设置重置和地图 | 10 | 用新版注册表确定每个标签能改哪些值。 | 只改目标字段。设置、运行态、重开页面及重载四处读数相符。 |
| 4 · 找得到，也跳得对 | 15 | 先保证冷启动能拿到候选，再排序、选择和跳转。 | 冷搜与热搜的精确命中一致，过期查询不覆盖新选择。 |
| 5 · 对齐任务和物品来源 | 8 | 复验上游已改动的入口，分开处理资料差异和界面回填。 | 五类反查保持一致，已证实的关系能显示，冲突项有来源和处理记录。 |
| 6 · 降低重复开销并实测 | 15 | 先消除可计数的重复工作，再评价帧耗和内存。 | 隐藏页无无效重画，任务可结束，池规模稳定，功能结果与优化前一致。 |

## 实施边界和五个重点用例

1. **迁移之前**，留存主库 DungeonsForeverDB 与职业库 DungeonsForeverClassDB 的可恢复副本。分别检查主库旧键、职业库新旧键、临时表和 moved 标志。按职业小写键汇总，保留现有顺序，重复名字不代表重复方案。两个库同序号放不同点数，不能递归拼成一条。
2. **存档格式**建议将职业方案版本从 3 升为 4，仅在需要新增稳定 ID 时采用。先在副本上试迁移，统计原始、去重、有效、超额及异常记录，校验每条去向。第 41 条进入可查看和恢复的溢出区，不自动清理。未来版本只读。核对完成再标已迁移，失败保持原档，禁止用降版代码读写新格式。
3. **物品与真实操作**，确认后新增同 ID 同数量的物品也不能自动获得授权。有可靠实例标识就核对，否则在来源槽发生不可解释的变动时取消。光标状态、受保护调用、换装、宏作用域、天赋提交与回滚在 16001 均待实机核实。先让替身只记录请求，真实客户端只预览或取消，不执行破坏性测试。
4. **重置与预览**，从未打开真实地图就进设置再退出，初值为空也要恢复。页面缓存和持久化分别核对。对每个标签写不同哨兵值，检查非目标字段没有变化。预览、筛选、快捷栏的临时状态不得覆盖存档。
5. **异步完成**，让 A 查询先发、B 后发，关闭页面再打开 C，最后才返回 A 的数据。A 可以补公共缓存，不能覆盖 C 的列表、选择和详情。释放前取消旧任务。清缓存后同词重查的结果须与首次完整加载一致。

## 新版随包数据复算

离线读取两个固定提交的简中搜索 TOC 及静态 Lua 数据，解压后按编号与关系去重。未执行插件。可查看[完整数据差异](search-diff.json)。

| 指标 | 2.2.83 | 2.2.86 |
| --- | ---: | ---: |
| 任务名称 ID | 6,111 | 6,134 |
| NPC 发放 / 交付关系 | 5,414 / 5,791 | 5,449 / 5,831 |
| 物体发放 / 交付关系 | 392 / 264 | 392 / 263 |
| 物品发放关系 | 4 | 422 |
| 旧 questStartEnd 与 QREQ 两端有差异的任务数 | 91 | 112 |
| 静态奖励 / QuestRew / ITEMQ 的 w 关系 | 3,982 / 3,954 / 3,954 | 3,982 / 3,954 / 4,508 |
| 静态奖励独有 / ITEMQ 奖励独有，双方互比 | 28 / 0 | 11 / 537 |

旧版 28 对差异中，新版 ITEMQ 已包含 17 对，包括 17726 对应的 6984、7045。压缩奖励表 QuestRew 与新版 ITEMQ 之间还差 554 对，方向为仅 ITEMQ 有。各表覆盖范围可能不同，先确认生成源、资料版本及用途。禁止将差集整体追加或删除。下表的“缺名”表示该版主名称表没有提供名称。

| 物品 ID | 物品 | 任务 ID | 任务 |
| ---: | --- | ---: | --- |
| 217274 | 设计图：金鳞护手 | 80241 | 锻造的本源 |
| 8404 | 图样：蛮皮外衣 | 82656 | 蛮皮外衣 |
| 274020 | 护甲制造印记 | 96344 | 善意的忠告 |
| 277718 | 鬼灵熊的缰绳 | 96385 | 缺名 |
| 275968 | 见习者的残暴印记 | 97235 | 宝石之戒 |
| 275969 | 见习者的光辉印记 | 97235 | 宝石之戒 |
| 275970 | 见习者的决意印记 | 97235 | 宝石之戒 |
| 275971 | 见习者的警戒印记 | 97235 | 宝石之戒 |
| 276502 | 暗矛军服 | 98916 | 全盘掌控 |
| 276504 | 塞拉摩军服 | 98917 | 制霸暗矛群岛 |
| 294110 | 缺名 | 99602 | 荒野之王必须死 |

## 执行和验收

- [ ] 每个小组先把下列用例固化到独立离线测试目录。拟新增脚本按各组所列路径命名，不写入插件 TOC。用 Lua 5.1 运行对应脚本，先记旧版实际结果。预期已由上游解决的用例直接留作回归，不为制造失败修改实现。
- [ ] 只处理能复现的差异，修后重跑同组与依赖组。脚本断言全部通过、无意外写请求后，复核改动范围、Lua 5.1 编译、10 份 TOC 的引用和加载顺序。每个独立改动分开留档。下文脚本名是拟建测试，当前未运行。
- [ ] 客户端使用隔离存档，覆盖新档、旧档、重载、模块未加载、切换角色、开关窗口及进出战斗。以 16001 简中为验收目标，新增提示通过现有本地化入口，检查繁中和英文回退。共享代码保留其他客户端分支，不推断泰坦服行为。
- [ ] 性能组先验证计时准确性，再用同角色、同开关、同输入对照前后两版。建议预热 5 次，重复 50 次，分记首次与热查、每次耗时中位数与 P95、创建数、在途计时器、扫描、重画和内存。隐藏 60 秒、重新打开、连续 30 分钟后各取样一次。单次高水位不足以证明泄漏。
- [ ] 任一用例出现非目标写入、存档丢项、旧回调改新页面或搜索结果缺失，停止该组交付。撤回对应改动，涉及迁移时退出游戏，用同一时间点的程序与两份存档恢复，再核对方案 ID 和数量。不得用旧备份覆盖测试后新增的玩家记录。
- [ ] 实施从届时最新主分支另开修复分支，核对上游变化。每组附复现、修后结果、待实测项及回退方式。本次仅提交方案供评审，未改动插件源码、版本或玩家存档。

### 仍需实测或作者确认

一键加点默认目标、40 条满额处理和地图缩放边界属于建议。宏归属、跨角色恢复、战斗限制、旧菜单能否点击、资料冲突的权威来源及团本帧耗均需另验。暂不改登录加载策略、不引入全局 GC 调参、不增加常驻轮询。性能项优先验行为计数，待同条件采样再判断实际收益。

## 分组实施与逐项验收清单

源码入口链接固定到 2.2.86。括号中的判定沿用第四轮对 2.2.83 的复核结论，“新增”指第四轮首次记录。每一项的勾选条件均为完成所列验证。没有进入验证的条目保持未勾选。

## 第 1 批 · 先保护已保存内容（9 项）

先取消可能误写的路径，再恢复操作能力。原有方案可恢复，未经确认的摧毁、替换、编辑和换装请求均为零。

### A1　天赋存档与菜单

涉及 Core、ModuleDB、职业包 ModuleInit、TierUI、TalentTabUI、NativeTalentPage。

沿用 ns.TalentBuildStore()。新增统一保存入口，输入职业、点数副本、目标 ID 和修订号，输出已追加、待替换、目标过期或未写入。通用合并只为职业方案列表分流。

拟用 `lua5.1 tests/df/talent_store.lua` 做离线回归。

- [ ] **T01　同一份职业天赋方案有两个容量上限**（P1 · 成立）　[TalentTabUI.lua 第 1558 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L1558)
  - 指南与原生页共用每职业 40 条上限。移除自动删首条，满额只提供取消或明确选择替换对象，默认取消。
  - **验收**　每次从 19、20、21、39、40 条起步交替保存。未满只追加，满额取消后原 ID、名称、顺序和点数均不变。

- [ ] **T02　新旧存档同时存在时，迁移可能丢失不同的方案**（P1 · 限定）　[ModuleInit.lua 第 65 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/ModuleInit.lua#L65)
  - 在通用补缺与 moved 清理前取出方案列表。先合并同职业来源，再按完整内容辨别重复，保留冲突及超额副本。
  - **验收**　同序号不同方案、39 条加重复甲和新乙、41 条唯一、版本过新、中途失败及两次重载。无拼接、无丢项、无二次导入。

- [ ] **F01　切换职业后可把旧点数保存到另一职业**（P1 · 新增）　[TalentTabUI.lua 第 1831 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L1831)
  - 按职业分别保存草稿、选择类别和目标。切职业时撤销旧确认，禁止沿用别的职业的模拟或相同预设序号。
  - **验收**　圣骑士 5-- → 战士 → 圣骑士。战士不出现 5/3，返回后圣骑士草稿仍为 5--。

- [ ] **F02　指南的旧菜单可能把删除或改名指向下一条**（P1 · 新增）　[TalentTabUI.lua 第 788 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L788)
  - 菜单和弹窗捕获职业、方案 ID 与列表修订号。列表变更即关菜单，过期回调终止并提示重选。
  - **验收**　同名甲乙、菜单展开后新增或删除、确认前切职业。旧回调不能改乙，另在客户端核对菜单可达性。

### A2　物品清单与双击确认

涉及 BagCleanup、BagCleanupUI、ZoneOrb、SettingsUI。

让卡片、单行和全选共用快照与资格判定。批量调用只消费确认时的只读清单和单次确认标记，不能重新扩大集合。

拟用 `lua5.1 tests/df/bag_guard.lua` 做离线回归。

- [ ] **P1-1　批量摧毁**（P1 · 限定）　[BagCleanup.lua 第 292 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/BagCleanup.lua#L292)
  - 展示确认框前冻结候选清单。执行时逐格重验身份、数量、灰色品质、锁定、任务保护、阈值、保留名单和战斗状态。光标状态或拾取结果不明即停。
  - **验收**　打开后新增灰物、同 ID 换堆、锁定、改保护、拾取异常、光标已有内容。新增目标请求数为零，未知状态禁止清光标或继续摧毁。

- [ ] **N02　两次点击的目标可能不同**（P1 · 成立）　[BagCleanup.lua 第 163 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/BagCleanup.lua#L163)
  - 卡片和管理行两次点击须对应同一候选快照。目标、数量、保护设置或名单变化使第一次点击失效。
  - **验收**　0.5 秒内重绘、换物、开关双击或重置再点均不执行旧请求。固定目标在有效时窗仅通过一次。

### A3　动作条、宏和饰品

涉及 SpellRank、SpellRankUI、ClassCombatUI、ExploreDarkmoon、ZoneHint、ZoneOrb。

三类操作各用自己的预检和回读，分三次独立交付。保护校验失败就跳过，不在出战后自动重放旧确认。

拟用 `lua5.1 tests/df/protected_writes.lua` 做离线回归。

- [ ] **P1-2　管理窗替换动作条**（P1 · 修正）　[SpellRank.lua 第 552 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSpell/Core/SpellRank.lua#L552)
  - 扫描时保存每个槽的原类型与法术 ID，复核当前等级目标、保护与战斗状态。写前核对、写后回读，分别记录成功、跳过和失败。
  - **验收**　单行和批量排队中把第二格改为宏、移除第一格或进战斗。新动作保留，成功数只计已确认写入。

- [ ] **P1-3　同名宏和暗月宏**（P1 · 修正）　[ClassCombatUI.lua 第 210 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/ClassCombatUI.lua#L210)
  - 把新名、旧名、猎人模板和暗月宏都纳入归属检查。核对账号或角色范围、有效索引和上次生成内容，冲突时只预览差异或另存。
  - **验收**　只有角色同名、两端同名、用户编辑过和原模板四组。无凭据不改写，不以 0 为目标，不自动删除同名宏。

- [ ] **N01　饰品换回可能跨角色**（P1 · 限定）　[ZoneHint.lua 第 2576 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/ZoneHint.lua#L2576)
  - 按角色标识与饰品类型分开记录。换装前只记意图，确认实际槽位后才保存恢复记录，无归属旧记录不自动套用。
  - **验收**　甲换入，乙登录、手动换装、换装失败和原槽为空。乙不恢复或清除甲的记录，手动改装后不强行覆盖。

## 第 2 批 · 校验天赋与操作入口（8 项）

先统一模拟规则，再接真实操作的确认框。导入失败保留草稿，预览与目标一致，不能把未知结果报为成功。

### B1　草稿和整树合法性

涉及 TalentTabUI、NativeTalentPage、Data_TalentTrees、Data_TalentPlans。

依赖 A1。两页共用输入为职业和候选点数的只读检查，返回合法状态及首个失败节点。预设数据只作样本。

拟用 `lua5.1 tests/df/talent_draft.lua` 做离线回归。

- [ ] **T12　两套天赋导入都能接受无效文本并清空当前模拟**（P2 · 修正）　[TalentTabUI.lua 第 894 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L894)
  - 两个入口先解析到临时点数表，校验格式、职业、上限、层级、依赖后再换入。将主动清空与错误输入分开。
  - **验收**　abc、战士 5--、合法 1--、明确清空 --。失败时选中项、草稿、命名列表、重载恢复值均保留。

- [ ] **F03　原生页载入自定义方案后，再进页面可能撤销编辑**（P2 · 新增）　[NativeTalentPage.lua 第 363 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/NativeTalentPage.lua#L363)
  - 自定义方案 ID 与预设序号分别保存。进入页面优先恢复当前职业的有效编辑，不让旧 selPts 回写。
  - **验收**　战士自定义 1-- 改成 2--，切出再进并重载。草稿仍为 2--，未主动保存的命名方案保持 1--。

- [ ] **F05　手动模拟可绕过前置天赋并保存**（P2 · 新增）　[NativeTalentPage.lua 第 627 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/NativeTalentPage.lua#L627)
  - 增减点、导入和保存共用整树校验，层级只计较低层。减点破坏后续依赖时拒绝提交并定位节点。
  - **验收**　战士武器前三格 3、5、2，跳过第 5 格点第 7 格，以及先点后回退前置，均拦截。另回放当前包所有预设。

### B2　一键加点的预览与结果

涉及 TalentTabUI、NativeTalentPage。

依赖 B1。确认时重算实时差异，配置标识、职业、节点和点数与预览不一致就重新确认。无可核实接口时只保留预览。

拟用 `lua5.1 tests/df/talent_apply.lua` 做离线回归。

- [ ] **F04　保存和导出的模拟与一键加点的目标可能不同**（P2 · 新增）　[TalentTabUI.lua 第 620 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L620)
  - 建议以当前有效模拟作为应用目标。编辑、清空或切职业后废止旧序列，没有可验证顺序时只给预览。确认框列出目标与实时差异。
  - **验收**　选择“武器·升级”后清空，旧方案不可应用。手改或导入后，导出点数、确认目标一致。客户端查看后取消。

- [ ] **T11　职业指南一键加点可能把异常提示成成功**（P2 · 成立）　[TalentTabUI.lua 第 1037 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverClass/Core/TalentTabUI.lua#L1037)
  - 接受确认时重新读取职业、配置、节点和可用点。区分异常、业务拒绝、结果未知及已核实成功。失败后先核实当前状态，回滚未经确认不得报成功。
  - **验收**　替身注入抛错、返回 false、节点缺失、配置改变、回滚不可用。后续请求停止，无假成功或假回滚。

### B3　恢复三个操作入口

涉及 SpellRankUI、BagCleanupUI、SettingsUI、ZoneHint、ZoneOrb。

依赖 A2、A3。登录卡、名单按钮和饰品控制器只转发已验证的目标。分开验证正常与不可操作状态。

拟用 `lua5.1 tests/df/action_entry.lua` 做离线回归。

- [ ] **N03　登录卡缺 bestId**（P2 · 限定）　[SpellRankUI.lua 第 877 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSpell/Core/SpellRankUI.lua#L877)
  - 仅在动作条保护生效后，登录卡复用管理窗候选，完整带入 bestId 与逐槽快照，失效时要求重新扫描。
  - **验收**　正常注册、延迟注册、显示前进战斗、确认前替换动作。缺快照时不能调用写入。

- [ ] **N04　清空白名单按钮缺点击脚本**（P3 · 成立）　[BagCleanupUI.lua 第 272 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/BagCleanupUI.lua#L272)
  - 管理窗、设置页、区域菜单共用清空确认。确认后撤销旧候选和双击状态，普通重置保留名单。
  - **验收**　三个入口分别取消及确认，名单只在明确确认后清空一次，空名单不重复提示。

- [ ] **T03　银色黎明饰品的“自动”按钮可能切换坐骑饰品**（P2 · 限定）　[ZoneOrb.lua 第 3431 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/ZoneOrb.lua#L3431)
  - 用行上的饰品类型选择控制器，分开表示是否允许恢复。缺记录时不触发另一类型的自动开关。
  - **验收**　银色黎明已佩戴且无记录、已崇拜、区域外手动佩戴。银色操作不改变坐骑开关。

## 第 3 批 · 修复设置重置和地图（10 项）

用新版注册表确定每个标签能改哪些值。只改目标字段。设置、运行态、重开页面及重载四处读数相符。

### C1　按标签重置

涉及 SettingsUI、Core、DungeonUI、MainFrame。

使用稳定标签键和字段清单，输出已恢复、未变化、需专用入口、失败。多标签共同字段只有一个所有者，全部重置最后一次性刷新受影响页面。

拟用 `lua5.1 tests/df/settings_reset.lua` 做离线回归。

- [ ] **T04　设置页重置会改动其他标签，部分标签空操作也提示成功**（P2 · 修正）　[SettingsUI.lua 第 2168 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L2168)
  - 以现有 11 页 30 标签重新列字段归属。增强现为四项，旧版第五项已不存在。重点保护 quick.tabs、名单和按键，逐项汇总成功、跳过和失败。
  - **验收**　各标签写入哨兵值后单页及全部重置。提示框第 5、6 项和模块、全局搜索、快捷键不得静默报成功。重开缓存页、重载均核对。

- [ ] **T05　“显示已完成任务”在设置和详情页使用两种值**（P2 · 成立）　[SettingsUI.lua 第 5872 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L5872)
  - 读写统一归一到 all 或 todo，兼容旧布尔值。跳到已完成任务只临时放开筛选，不改长期偏好。
  - **验收**　设置关后重载、详情关再开设置、临时定位完成任务后返回，三个结果一致。

- [ ] **F10　小地图按钮重置后可能仍然写旧表**（P2 · 新增）　[MainFrame.lua 第 2403 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/MainFrame.lua#L2403)
  - 保持已注册的小地图配置表引用，原位恢复默认并通知图标库刷新。未加载时延至首次注册。
  - **验收**　按钮已建和未建两种初态，重置、拖动、设置移动再重载，位置和显示状态一致。

- [ ] **F11　按钮音效关闭没有持久化**（P3 · 新增）　[Core.lua 第 384 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Core.lua#L384)
  - 建议将按钮音效按账号持久化。缺省开启，显式关闭不可被初始化覆盖，只由所属页重置。
  - **验收**　关闭音效后切页、重载、重置其他页均保持关闭，重置所属页后恢复默认。

### C2　地图应用与预览退出

涉及 SettingsUI、MapUI、MapWindow、MapOnWorld、RouteDraw。

依赖 C1 的字段归属。设置和地图共用默认值与应用入口。关闭预览时按会话恢复现场，预览不持久化真实地图状态。

拟用 `lua5.1 tests/df/map_state.lua` 做离线回归。

- [ ] **P2-1　路线样式回调**（P2 · 成立）　[MapUI.lua 第 3695 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/MapUI.lua#L3695)
  - 将样式菜单中的前向引用改走已导出的路线刷新函数，确保运行时可用。粗细、设置、世界地图保留各自入口。
  - **验收**　有路线且有有效楼层时从四个入口分别改样式和粗细，均生效且无全局函数报错。

- [ ] **P2-5　预览干扰副本小地图**（P2 · 成立）　[MapWindow.lua 第 1946 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/MapWindow.lua#L1946)
  - 预览只在真正进入时保存现场，退出恢复初始空 ID、父级、锚点、楼层、缩放及外壳和子框显隐。
  - **验收**　从未开图、已在二层、打开设置但无预览、预览后切区。退出不丢现场，未预览不改真实地图。

- [ ] **F06　重置图钉后，新输入的大小和层级可能被覆盖**（P2 · 新增）　[MapUI.lua 第 5701 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/MapUI.lua#L5701)
  - 通用和专用重置共用图钉初始化，补齐版本标记和 scope 默认值再接受编辑。
  - **验收**　先设大小 32 和 Questie 下层再开图，对照先开图再编辑。两种顺序结果一致。

- [ ] **F07　已重置的路线配色和序号大小可被写回**（P2 · 新增）　[SettingsUI.lua 第 2205 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L2205)
  - 重置时同步运行态路线颜色和序号大小，图钉只保存自身字段。默认取绘制端与设置共用值。
  - **验收**　改配色与序号大小后重置，分别直接重载和先切首领图钉再重载，旧值不回写。

- [ ] **F08　路线精度档位没有接入实际采样**（P2 · 新增）　[SettingsUI.lua 第 2433 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L2433)
  - 将低、中、高档明确传到两张地图的绘制器，按样式控制实际采样，起终点和楼层分段不变。
  - **验收**　固定路线、相同缩放下逐档统计线段、星点、圆点数量。长路线有可解释的密度变化，重载档位不变。

- [ ] **F09　大地图允许填 150%，实际只应用到 130%**（P3 · 新增）　[MapWindow.lua 第 24 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/MapWindow.lua#L24)
  - 建议先遵守现有窗口 70%–130% 的可用范围，控件与应用函数共用边界。旧越界值显示实际效果，待用户确认才改写。
  - **验收**　70%、75%、130%、135%、150%，新建和复用窗口、重载后，标签与真实比例一致。

## 第 4 批 · 找得到，也跳得对（15 项）

先保证冷启动能拿到候选，再排序、选择和跳转。冷搜与热搜的精确命中一致，过期查询不覆盖新选择。

### D1　数据就绪和补全

涉及 ModuleSearch、SearchStore、QuestSearchUI、LocalQuestDB。

每个数据源有未请求、等待、构建中、已就绪状态。到货只唤醒当前查询，失败允许下一次重试，保留本地名字。

拟用 `lua5.1 tests/df/search_ready.lua` 做离线回归。

- [ ] **N05　八类顶部索引可能永久等候**（P2 · 成立）　[ModuleSearch.lua 第 295 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/ModuleSearch.lua#L295)
  - 判断构建函数是否真正启动，区分数据未就绪、构建中、已完成和异常。只在数据到货或新查询时重试，每类最多一个任务。
  - **验收**　八类索引分别冷搜、热搜、首次返回 false、异常再恢复。无永久等待、无重复挂起，结果与预热一致。

- [ ] **N08　补充任务依赖访问顺序**（P2 · 限定）　[QuestSearchUI.lua 第 812 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L812)
  - 为补充任务提供可枚举的 ID 与别名，避免只遍历已访问缓存。96265 同号异名保留来源，暂不改原始名称。
  - **验收**　冷搜、先访问补表再搜、同词重搜。96265 用“深穴的秘密”和“腐化的宝石”均能定位同一编号。

- [ ] **T07　未取得真实任务名时，数字检索可能把占位符当成命中**（P2 · 限定）　[QuestSearchUI.lua 第 711 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L711)
  - 区分接口调用成功、名字可用和占位字符串。未就绪仅记待补，过期查询不接收迟到回填。
  - **验收**　构造本地无结果的合法编号，依次返回占位、真实名，再测一直缺名。不能把占位计作正式结果。

- [ ] **F13　补表有同名任务时，可能删掉主表中的其他有效 ID**（P2 · 新增）　[QuestSearchUI.lua 第 736 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L736)
  - 主表与补表先按 ID 并集，同名不同任务保留。客户端空结果不具有删除本地候选的含义。
  - **验收**　“最后的奖赏”在无额外筛选时保留 34 个主表 ID，预热补表且客户端空返回也不能缩成 8 个。

- [ ] **F18　首次搜索未得到藏品名称，后续仍可能漏掉入口**（P2 · 新增）　[ModuleSearch.lua 第 632 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/ModuleSearch.lua#L632)
  - 坐骑和宠物未取名时记录待补 ID，名称到货时只补受影响的藏品入口。
  - **验收**　4401 首次无名后到货，宠物入口可用且去重。普通物品入口出现不能替代宠物入口验收。

### D2　编号、候选与目的页

涉及 LocalQuestDB、TopSearch、QuestSearchUI、ModuleSearch、BisUI。

依赖 D1。候选用类别和编号标识，另存目的页。先精确匹配，再保留有上限的普通候选。始终显示原始名称。

拟用 `lua5.1 tests/df/search_match.lua` 做离线回归。

- [ ] **N06　普通 NPC 数字查询漏项**（P2 · 成立）　[LocalQuestDB.lua 第 1038 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/LocalQuestDB.lua#L1038)
  - 每类先按完整数字查本地 ID，再追加名称候选。只把全数字输入作为编号，规范前导零。
  - **验收**　196 和 0196 均可找到普通 NPC 196。名称含数字的其他 NPC 不能挤掉它。

- [ ] **F12　名称中含有数字，反而挡住同号任务或物品**（P2 · 新增）　[QuestSearchUI.lua 第 736 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L736)
  - 独立页精确任务和物品候选不再依赖整类是否为空。客户端补名只填缺失的那个 ID。
  - **验收**　1200 应命中任务本身，另保留 7940、7981。711 应命中物品本身，另保留 8524。关掉客户端补名再测。

- [ ] **T08　完整复制带空格的中文名称仍可能漏搜**（P2 · 成立）　[TopSearch.lua 第 238 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/TopSearch.lua#L238)
  - 主名、别名和查询共用同一种规范化，保留显示原文和英文分词，避免每次输入复制全库。
  - **验收**　“敏捷卷轴 II”“治疗结界 V”“荆棘谷的青山 - 第一章”分别带空格、去空格、带引号测试。英文与纯数字不退化。

- [ ] **N07　先截断再排序**（P2 · 成立）　[TopSearch.lua 第 396 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/TopSearch.lua#L396)
  - 各类保留精确 ID、完整同名的优先席位，再用有界列表筛前缀和子串。近期加分不能压过精确命中。
  - **验收**　衬衣 223323、召唤 1713、月亮井 177232 在原有 16、16、8 上限中均能入围，记录截断前与最终顺序。

- [ ] **F14　独立搜索已找到物体，却没有物体标签可选**（P2 · 新增）　[QuestSearchUI.lua 第 52 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L52)
  - 独立页与顶部共用类别定义，增加物体标签。重查只在当前类别无有效结果时切走。
  - **验收**　独立页搜索“石狮子”能选物体 31，顶部跳入、同词重查、清空再搜均可达。

- [ ] **F21　装备和 BIS 候选共用去重键，BIS 打开函数还指向装备页**（P2 · 新增）　[TopSearch.lua 第 326 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/TopSearch.lua#L326)
  - 保留物品、装备和 BIS 的不同目的地。列表可合并显示，选择 BIS 时先切正确页，建页完成再定位。
  - **验收**　7230 从三条路径打开各自页面。单独命中 BIS、未加载模块和已打开装备页都要覆盖。

### D3　异步选择与跳转

涉及 TopSearch、SearchBar、ModuleSearch、IntentSearch、QuestSearchUI、SettingsUI、RaidUI。

依赖 D2。查询序号和已提交导航序号分开。点击后收起下拉框只终止搜索，新导航或主动取消才撤销先前的跳转。

拟用 `lua5.1 tests/df/search_navigation.lua` 做离线回归。

- [ ] **N09　设置检索启动与地图预览耦合**（P2 · 成立）　[SettingsUI.lua 第 903 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L903)
  - 让设置索引基于标签和字段元数据构建，与地图预览、快捷栏实例分离。两个搜索入口共用同一个就绪通知。
  - **验收**　先真实快捷栏再搜设置，与先顶部搜后开设置对照。真实面板引用、预览宿主和跳转位置不变。

- [ ] **P2-3　回车可能跳错行**（P2 · 成立）　[TopSearch.lua 第 571 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/TopSearch.lua#L571)
  - 同一查询直接提交当前选中项身份。输入变化先等待新批次结果，禁止用旧列表或重置后的首行提交。
  - **验收**　方向键选第二行回车、改词立即回车、首屏异步未完成，各次只导航一次且目标正确。

- [ ] **P2-4　关闭和延时跳转**（P2 · 限定）　[TopSearch.lua 第 447 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/TopSearch.lua#L447)
  - 关闭、清空、换词和选新目标分别使旧查询或旧导航失效。模型、地图和延时选择回调核对可见性和目标。
  - **验收**　快速 NPC → 物品、换词后清空、打开后立即关闭。让最旧请求最后完成，旧内容不能回写或抢焦点。

- [ ] **F19　顶部团本首领结果只把玩家带到团本**（P2 · 新增）　[ModuleSearch.lua 第 511 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/ModuleSearch.lua#L511)
  - 团本跳转保存团本和首领键，详情就绪后消费一次。已在同一团本也要重新定位。
  - **验收**　有映射时连续点击深穴的寒嚎和翁布里诺斯，分别命中两个首领。快速连点以最后一次为准。

## 第 5 批 · 对齐任务和物品来源（8 项）

复验上游已改动的入口，分开处理资料差异和界面回填。五类反查保持一致，已证实的关系能显示，冲突项有来源和处理记录。

### E1　任务双向关系

涉及 LocalQuestDB、QuestSearchUI、SearchStore。

沿用新版关系字段，先回归再补缺。任务 ID、实体类型、实体 ID 和关系方向共同确定一条关系。将未就绪与空结果分开。

拟用 `lua5.1 tests/df/quest_links.lua` 做离线回归。

- [ ] **P2-2　接交任务反查**（P2 · 成立）　[LocalQuestDB.lua 第 722 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/LocalQuestDB.lua#L722)
  - 新版已有失败重排、120 次阈值及重置逻辑。先验超时后可恢复、释放后旧回调不参与新队列，仅在失败处补处理。
  - **验收**　NPC 196、物体 31、任务 248 比较首次未解码、超时后到货、释放再查和热查，五表结果一致。

- [ ] **T06　任务详情未接通物体和物品来源**（P2 · 成立）　[LocalQuestDB.lua 第 962 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/LocalQuestDB.lua#L962)
  - 新版已构造 Starts 和 Finisher。先验证任务详情的物体、物品、NPC 混合来源，再查物品详情是否消费发放关系。
  - **验收**　248 显示物体 31 到 76，94 显示 NPC 313 到物体 31，4903 同时有 9077 和 12563。另查 12563 发放 4903。

- [ ] **F15　任务详情与反向检索采用的 NPC 关系存在差异**（P2 · 新增）　[QuestSearchUI.lua 第 4973 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4973)
  - 当前优先用 QREQ 提供的关系，缺项仍有回退。对差异标明取值来源，统一正查和反查的缺行策略，保留争议资料。
  - **验收**　687、7562、78124、60860 分测多来源、冲突与回退。复核新清单 112 个任务，不将其计为 112 个错误。

- [ ] **F17　区域“可接取”筛选会放过明确不满足条件的任务**（P2 · 新增）　[QuestSearchUI.lua 第 5673 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5673)
  - 新版已有职业、种族、等级和任务状态分类，按新版分组验证。数据未到时保留未知，必要时补刷新。
  - **验收**　低等级人类法师查 6721 不进可接取。对照合格猎人、已接、已完成、可重复、条件晚到。

- [ ] **T09　任务等级字段在读写两端名称不一致**（P2 · 成立）　[QuestSearchUI.lua 第 220 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L220)
  - 任务等级统一读取 questLevel，接取要求保留 requiredLevel。列表、详情和发送链接各用对应语义。
  - **验收**　关闭其他补全来源后，33 号任务最低等级 1、任务等级 2，链接不写成 0。再开启补全复测。

### E2　奖励、发放与收集

涉及 LocalQuestDB、QuestSearchUI、TipLines、Data_QuestRewards、搜索包 TOC。

依赖 E1。解码完成事件只更新受影响的查询。生成资料的差异另存清单，未经证实不覆盖原表。

拟用 `lua5.1 tests/df/item_sources.lua` 做离线回归。

- [ ] **T13　物品关联任务分帧完成后只通知了顶部搜索**（P2 · 修正）　[LocalQuestDB.lua 第 863 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/LocalQuestDB.lua#L863)
  - 新版会提前启动 ITEMQ，解析完成仍需验证独立页。只对同一代查询和仍选中的物品合并更新列表与相关任务。
  - **验收**　强制解析跨帧，物品 182 应补出任务 6 的收集关系。切至其他物品后旧结果不覆盖。6076 仅作奖励对照。

- [ ] **F16　同件物品的奖励来源与相关任务数量可能不一致**（P2 · 新增）　[QuestSearchUI.lua 第 5068 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5068)
  - 按数据版本比较静态奖励、压缩奖励和 ITEMQ 的 w 关系。先查生成源和例外，避免通过无条件合并制造假来源。
  - **验收**　17726 已含 6984、7045，作为已补对照。复查 217274 与 80241 等剩余 11 对及反向差异，每项保留来源或处理依据。

- [ ] **F20　物品头部的来源分类读取了本地库未提供的字段**（P2 · 新增）　[QuestSearchUI.lua 第 1166 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1166)
  - 让标题、列表和正文共用来源判定。区分发放、奖励、收集和副本掉落，缺坐标不推断为世界掉落。
  - **验收**　12563 发放、6076 奖励、7230 副本掉落。分别查三处，来源字段缺失显示待补。

## 第 6 批 · 降低重复开销并实测（15 项）

先消除可计数的重复工作，再评价帧耗和内存。隐藏页无无效重画，任务可结束，池规模稳定，功能结果与优化前一致。

### G1　可见性、控件复用与局部刷新

涉及 Hui、SettingsUI、TalentTabUI、QuestSearchUI、BagCleanup、BagCleanupUI、SpellRankUI。

在 A2、C1、D3 的回归样本通过后逐个优化。计数分开收集创建、唤醒、扫描、实际绘制和在用引用。

拟用 `lua5.1 tests/df/ui_lifecycle.lua` 做离线回归。

- [ ] **N10　重复建框及样品引用滞留**（P2 · 成立）　[SettingsUI.lua 第 1625 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/SettingsUI.lua#L1625)
  - 设置页按现有最大可见行复用按钮和样品。正文失效时解除旧提示框引用。同一开关操作合并为一次实际刷新。
  - **验收**　预热后重复切页、关闭重开和重建提示框页面 50 次。引用数回到可见池范围，开关一次只触发一次有效刷新。

- [ ] **P2-7　共享菜单重复建框**（P2 · 成立）　[Hui.lua 第 1478 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Hui.lua#L1478)
  - 复用共享菜单、子菜单和指南方案行。每次重新绑定前清旧回调、父级和不可见行状态。
  - **验收**　交替长短列表及子菜单 50 次，同等最大行数下不再持续建框，点当前行不执行旧回调。

- [ ] **N11　隐藏后的任务详情检查**（P2 · 成立）　[QuestSearchUI.lua 第 6293 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6293)
  - 仅在独立搜索页实际可见且选中任务时启用详情检查，切走停止，回到页面时追一次最新签名。
  - **验收**　保留选中任务隐藏 60 秒，签名查询与绘制均为 0。恢复后有变化只刷新一次。

- [ ] **P2-8　背包事件与重画**（P2 · 限定）　[BagCleanup.lua 第 395 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/BagCleanup.lua#L395)
  - 按待补物品 ID 过滤信息事件，合并刷新。已建但隐藏的管理窗只标记变化，提醒仍按需更新，执行前实时校验保留。
  - **验收**　无关物品到货不触发扫描，隐藏管理窗绘制为 0，重新打开只补一轮。扫描次数与绘制次数分别统计。

- [ ] **T14　技能书入口在同一轮更新重复刷新**（P3 · 成立）　[SpellRankUI.lua 第 1119 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSpell/Core/SpellRankUI.lua#L1119)
  - 已有入口时只让一处执行刷新。文字未变不重新量宽，保留战斗与禁用分支。
  - **验收**　显示、隐藏、禁用、战斗四态下分别数计时唤醒、入口刷新和动作条扫描。单轮刷新至多一次。

### G2　分帧、释放、队列

涉及 QuestSearchUI、SearchStore、LocalQuestDB、Core、DungeonUI、ModulePaint、ProfPaint。

依赖 D1、E2。释放和重新打开都更新代次，过期工作不可发布结果。只使用现有调度入口，关窗不强制全量回收。

拟用 `lua5.1 tests/df/work_queue.lua` 做离线回归。

- [ ] **T10　区域索引首次构建可在一次回调中遍历 6,111 个任务**（P2 · 限定）　[QuestSearchUI.lua 第 3712 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3712)
  - 区域行分批渲染与区域索引是两段逻辑。名称及要求表就绪后按预算构建一次索引，完成只重查当前请求。
  - **验收**　6,134 个名称的冷查、仅要求表晚到、回调乱序、热查。不能同帧全量重建，最终区域集合与离线结果相同。

- [ ] **P2-6　搜索缓存与全量 GC**（P2 · 限定）　[SearchStore.lua 第 411 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverSearch/Core/SearchStore.lua#L411)
  - 统一释放入口，区分静态资料、衍生索引和在途任务。清理同步失效相关缓存，消除重复强制全量回收，不改变全局 GC 参数。
  - **验收**　页签隐藏、整窗关闭、45 秒内重开、超时再开。释放一次只清一次，奖励结果可重建，跟踪真实回收调用数。

- [ ] **P3-1　可选预构建残留任务**（P3 · 限定）　[DungeonUI.lua 第 14317 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/DungeonUI.lua#L14317)
  - 可选预构建只用一种续排方式。完成后明确退出，等待窗口变化时只保留一个计时器。
  - **验收**　dfPrebuild 关和开分别测持续隐藏、途中显示、完成后再开。无重复建页，结束后队列回到基线。

- [ ] **P3-3　预算与 GC 拆分**（P3 · 限定）　[Core.lua 第 1489 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Core.lua#L1489)
  - 紧急任务执行完再查战斗状态与剩余预算，普通任务满足条件才运行。分开记录各队列和回收开销。
  - **验收**　紧急队列为空、未排空、刚排空及中途进战斗。战斗时普通任务不越界，出战后仅恢复有效任务。

### G3　诊断与加载策略

涉及 Core、DungeonUI、GearUI、ModulePaint。

性能对照前先独立核实采样准确性。诊断与正常模式分开跑，关闭时只撤回自己安装的包装。加载策略暂不改。

拟用 `lua5.1 tests/df/profiling.lua` 做离线回归。

- [ ] **P3-4　自动诊断与首绘**（P3 · 限定）　[Core.lua 第 1665 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Core.lua#L1665)
  - 按页面和请求序号分别记录起点、可见、完成和超时。诊断结束或异常时恢复自己安装的包装，使用实际时间差。
  - **验收**　外层打开装备页、内层再开页、迟到完成、超时、异常退出。样本不串页，原函数引用可恢复。

- [ ] **P3-2　登录模块加载**（P3 · 观察）　[Core.lua 第 245 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Core.lua#L245)
  - 保持当前登录加载策略。固定模块开关和存档，拆分文件加载、初始化与首次打开，取得实测再决定是否改成延迟加载。
  - **验收**　冷登录、重载、首开和二次打开分记，确认开关不被快捷栏重置改变。无可重复收益则保持原状。

- [ ] **N12　手柄检测与公共提示**（P3 · 限定）　[Core.lua 第 1057 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/Core.lua#L1057)
  - 断连或超时停止手柄探测。只控制本插件自己的提示，不注销公共错误事件。
  - **验收**　连接、断连、重连、禁用手柄，活动计时器至多一个，结束归零。区分 FORBIDDEN 与 BLOCKED。

### G4　独立的小修复

涉及 ProfessionUI、ProfHostBridge、DungeonUI、ZoneHint、GearUI、LegendaryUI、TierUI。

三个问题分别提交和回退。校验名称返回值、字面前缀与局部变量作用域，不顺手改资料。

拟用 `lua5.1 tests/df/fallbacks.lua` 做离线回归。

- [ ] **P2-9　专业物品回填**（P2 · 修正）　[ProfessionUI.lua 第 9935 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverProf/Core/ProfessionUI.lua#L9935)
  - 修正 SweepNames 实际调用点的多返回接收，按缺名 ID 补查。单数常规路径与复数备用字段分开处理。
  - **验收**　模拟首次缺名后补齐，只有受影响行更新。正常 unpricedMat 与专门构造的 unpricedMats 分开验。

- [ ] **T15　两处带起始符的字面查找不会按前缀匹配**（P3 · 成立）　[DungeonUI.lua 第 9971 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForever/Core/DungeonUI.lua#L9971)
  - 在副本任务和传承技能处做字面前缀比较。技能占位名保持待补，避免进入正式缓存。
  - **验收**　92415 在符合路径时进入物品分组。1225469 从占位换成真名后刷新，不执行真实施法。

- [ ] **P3-5　变量作用域**（P3 · 成立）　[GearUI.lua 第 1098 行](https://github.com/ayuanbro/DungeonsForever/blob/596a04c842ee60e90e9f494de5ea4d756e984f84/DungeonsForeverGear/Core/GearUI.lua#L1098)
  - 提前声明货币名称并显式传递传奇步骤发光函数。只在效果完成后记录状态，检查意外全局写入。
  - **验收**　商人 227853 与货币 3469 分开验价格和获取说明。传奇步骤框与发光独立核对。
