# 圆圆的《无限副本手册》静态审计

> 历史审计记录。修正内容、触发条件与最终优先级请以[第四轮复核](round-4.md)为准。

**2026 年 12 月 26 日 · 2.2.83 · 无限服 16001**

审计基线为 [ayuanbro/DungeonsForever 的 master 固定提交 676b5cb](https://github.com/ayuanbro/DungeonsForever/tree/676b5cbe4905d839678806c79d87349a14389d90)。核对时，本地副本与 GitHub 分支头相同。主插件版本取自 [DungeonsForever.toc L1-16](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/DungeonsForever.toc#L1-L16)。各子模块独立编号，版本号不同本身不构成错误。

## 先看结论

建议最先处理三个可能改动玩家原有内容的入口。**批量摧毁要锁定确认时的清单，动作条替换要复核旧槽位，创建同名宏前要保护玩家已有正文。** 这三处都有直接可达的写入路径。源码足以确认缺失的检查，尚无证据表明已经发生物品损失或配置被覆盖。

日常功能优先复查路线菜单、NPC 接交任务、顶部搜索回车和地图预览。性能先改共享菜单重复建框、搜索释放流程和背包事件过滤。首屏和团本耗时需要再采样，本报告不估算帧率收益。

| 优先级 | 数量 | 建议安排 |
| --- | ---: | --- |
| P1 | 3 | 下次发版前给会改动物品、动作条和宏的入口补校验 |
| P2 | 9 | 处理直接影响日常使用的错误、过期任务和持续分配 |
| P3 | 5 | 收紧可选诊断、全局变量、载入和调度边界 |

以下每项均提供触发条件、源码位置、最小修改和验收方法。P1 表示误操作后果较重，不表示已在无限服复现。验收建议均为后续测试，涉及写入时请先用替身函数记录调用，不对真实物品、动作条或宏做破坏性试验。

## P1　优先保护玩家已有内容


### P1-1　背包批量摧毁的实际清单可能超出确认范围

弹窗按第一次扫描显示件数和总价，点击确认只传入完成回调。随后 `DestroyAll` 再做一次 `BC.Get(true)`，用新清单执行。假如弹窗显示 A，此时又拾取灰色物品 B，点击确认后 A 和 B 都可能进入销毁队列。队列每隔 0.08 秒处理一格，执行前只核对物品 ID，同 ID 数量增加、超出价值上限或新加入保留名单都不会在这一步拦截。

单件卡片展示时保存了物品信息，按钮却重新取当前最低价候选。拾取和销毁的 `pcall` 结果也没有用于判断成功，拾取如失败仍会继续调用销毁。战斗检查和 ID 检查已有，不能覆盖这些变化。

[BagCleanupUI.lua L473-497](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L473-L497) · [BagCleanup.lua L96-118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L96-L118) · [BagCleanup.lua L244-254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L244-L254) · [BagCleanup.lua L263-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L321)

**建议改法**　确认弹窗保存不可变的格子、ID、数量和价值快照。确认时若清单变化就重新提示。执行每一步前核对锁定、任务、保留名单、价格和光标归属，取物失败立即停队列。单件按钮绑定展示的候选，双击也按同一候选识别。

**验收方法**　模拟弹窗期间新增 B、同格 1 件变成 20 件、排队中加入保留名单、光标已有物品和拾取失败。所有变化都应停止或重确认，不得再向销毁接口提交新候选。

### P1-2　法术替换排队后仍写入旧动作条槽位

扫描结果保存要升级到的法术和槽号，未保存每格原法术 ID。战斗中或光标忙时直接保存整批旧行。解除限制后按旧槽号执行，`GetActionInfo` 的核对发生在 `PlaceAction` 之后。比如原第 5 格是低级治疗术，等待期间变成宏，队列仍会尝试把高级法术放进第 5 格。

动作条变化事件会标记扫描缓存失效，但不会替换队列里的旧行。再次排队的 `queued = rows` 还会覆盖上一批请求。见 [SpellRank.lua L757-771](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L757-L771)。

[SpellRankUI.lua L505-515](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L505-L515) · [SpellRankUI.lua L680-699](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L680-L699) · [SpellRank.lua L358-409](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L358-L409) · [SpellRank.lua L550-571](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L571) · [SpellRank.lua L600-631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L600-L631)

**建议改法**　保留每格原类型和法术 ID。执行前检查功能开关、忽略名单、槽位原值和当前最高等级。只处理玩家确认过且内容未变的槽位。明确多次排队是合并还是覆盖，并让用户知情。

**验收方法**　模拟两次排队、换宏、换专精、关闭功能和同法术多槽。变化的槽位应跳过，未变槽位只执行一次，并分别报告完成和跳过数量。

### P1-3　创建同名宏时可能覆盖原文，暗月分支还丢失原索引

职业页按当前或旧宏名查找，命中后直接调用 `EditMacro`。暗月页面也会改写同名通用宏。两处都没有比较正文或识别创建者，玩家自己修改过的内容可能被替换。

暗月还有一条确定的索引错误。若只找到角色宏，`zone == 2` 时先将 `idx` 归零，再把零传给 `DeleteMacro`。传参已丢失原槽号。客户端究竟拒绝还是忽略该调用需要实测，不能据此认定删除了别的宏。

[ClassCombatUI.lua L175-180](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L175-L180) · [ClassCombatUI.lua L198-223](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L198-L223) · [ClassCombatUI.lua L449-463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L449-L463) · [ExploreDarkmoon.lua L76-119](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L76-L119) · [ExploreDarkmoon.lua L1733-1755](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L1733-L1755)

**建议改法**　同名同正文直接使用。同名不同正文先预览差异，让玩家选择另存或替换。默认不删除角色宏，也不要只把零改成旧索引后继续自动删除。

**验收方法**　使用模拟宏表覆盖同名通用宏、同名角色宏、旧名称、正文被改和空间已满。任何失败都应保留旧正文，不得调用删除索引 0。

## P2　日常功能和性能

### P2-1　地图路线菜单切换样式时调用了未定义的全局函数

打开有路线分段的副本地图，在路线菜单点“路线样式”。菜单回调先设置并保存样式，再调用 `resyncRouteAll()`。同名局部函数到第 3714 行才声明。Lua 5.1 编译结果显示第 3695 行读取全局变量，仓库内没有对应全局定义。

未被其他插件恰巧定义该全局时，这个回调会在刷新前报错，造成设置已保存、显示未更新。后面定义的另一套菜单在局部声明之后，不受同一作用域问题影响。

[MapUI.lua L2458](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L2458) · [MapUI.lua L3604-3609](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3604-L3609) · [MapUI.lua L3683-3697](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3683-L3697) · [MapUI.lua L3714-3725](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3714-L3725) · [Hui.lua L1627-1631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1627-L1631)

**建议改法**　把函数定义移到两个菜单之前，或在点击时调用已导出的 `M.ResyncRouteAll()`。避免再新增同名全局。

**验收方法**　分别从地图菜单和设置页切换样式，检查详情图、独立地图、小地图和世界地图同步更新，关窗再打开仍保持选择。

### P2-2　首次查询 NPC 或物体时，接交任务索引可能一直为空

本地查询第一次读取五张反向索引时，`idxStep` 先从队列移除键。数据尚未解码时，`__SearchStoreText` 把请求排入后台并返回 nil。五张表读完仍可能全部为空，而已消费的 `IDX_QUEUE` 仍是空表。Lua 空表为真，下一次 `if not IDX_QUEUE` 不会重建它。

后台完成后调用的 `S.OnDataDecoded` 是空函数。直接解包确认不是源数据缺失。NPC 196 的开始任务含 33，交付任务含 33 和 5261。物体 31 的开始任务含 248、249，交付任务含 94。见 [SearchStore.lua L177-192](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L177-L192) · [SearchStore.lua L225-230](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L225-L230) · [LocalQuestDB.lua L1042-1043](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L1042-L1043) · [DungeonsForeverSearch.toc L4490](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4490) · [DungeonsForeverSearch.toc L4595](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4595)。

[QuestSearchUI.lua L1706-1716](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1706-L1716) · [QuestSearchUI.lua L4877-4878](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4877-L4878) · [LocalQuestDB.lua L431-439](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L431-L439) · [LocalQuestDB.lua L672-684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L672-L684) · [LocalQuestDB.lua L699-755](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L699-L755) · [SearchStore.lua L347-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L347-L354)

**建议改法**　把待解码、已就绪和确认无数据分开。完成一次读取后清除队列引用，订阅相关键的完成通知，只重试缺失键，最后刷新仍打开的详情。失败要有明确终止状态，避免每帧重试。

**验收方法**　从空缓存直接查询 NPC 196、物体 31。首次允许显示加载中，解码完成后应自动出现上述关联。再次打开、换查询、释放后重建结果应一致。这里只核实了表内映射，没有核对游戏服务器任务设定。

### P2-3　顶部搜索回车可能跳到上一条查询，或忽略方向键选择

回车重新执行 `T.Search(q)`，随后立即读取共享的 `T.results`。四类检索超过分帧预算时会延后执行，返回当下旧结果仍在，可能跳到上一个词条或首次按回车没反应。

即使本次能同步完成，完成函数也会把 `T.sel` 重设为第一项。按方向键选第 2 行再回车，重新搜索后就会丢掉该选择。

[SearchBar.lua L172-178](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchBar.lua#L172-L178) · [TopSearch.lua L225-244](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L225-L244) · [TopSearch.lua L371-403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L371-L403) · [TopSearch.lua L541-564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L541-L564)

**建议改法**　保存结果所属查询、序号和选择项 ID。同一查询已完成时直接打开选中项。新查询在完成回调中处理提交，期间如文本改变则取消旧提交。

**验收方法**　分别测试已完成列表选择第 2 行、快速由 A 改 B 立即回车、首次冷查直接回车和中文输入法提交。两种完成时机都只能打开最后一次确认的目标。

### P2-4　关闭搜索或选中首领后，延时回调仍可改写界面

关闭列表只隐藏控件并清选择，没有同时作废正在执行的分帧查询。后台完成会读取仍非空的输入框并重新搜索、渲染。搜索完成的 `drop:Show()` 可能使关闭的下拉列表再次出现，或在主窗口隐藏时做无效工作。见 [TopSearch.lua L165-170](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L165-L170) · [TopSearch.lua L221-223](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L221-L223) · [TopSearch.lua L376-382](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L376-L382)。

另一路是选中副本首领后固定在 0.3、0.9、1.6 秒各执行一次选择，第一次成功也不停。用户切到别的副本或自己点了别的首领，旧回调仍会尝试跳转、重置滚动位置或改写卡片筛选。见 [DungeonUI.lua L6194-6237](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L6194-L6237)。

[TopSearch.lua L406-415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L406-L415) · [TopSearch.lua L437-440](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L437-L440) · [TopSearch.lua L509-540](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L509-L540) · [SearchStore.lua L164-175](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L164-L175) · [SearchStore.lua L273-291](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L273-L291) · [ModuleSearch.lua L511-525](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L511-L525)

**建议改法**　查询与跳转各持有独立序号。关闭、清空、选择和换页时作废旧任务。首领跳转核对副本与当前用户选择，首次成功即停止重试。后台解码可继续，界面更新只服务仍有效的输入。

**验收方法**　在冷查中按 Esc、点选结果后等待解码、点 A 后立即切 B、手动滚动并等待 2 秒。旧下拉框不再打开，位置和筛选不回跳。

### P2-5　关闭地图预览后，位置和原楼层不能可靠恢复

预览把真实小地图外壳锚到设置页，设置 `MW.curLayer = 1`。收尾时的 `pcall(MiniRestorePos)` 读取全局，局部函数在后面才定义。全局为空时错误被吞掉，实际归位函数没有执行。

预览只保存旧副本 ID 和显示标志，没有保存旧楼层。旧 ID 本身为 nil 时，既用 nil 表示未开始预览，又用它代表原始状态，结束时无法区分。切页、关闭及重复结束预览都要考虑。

[SettingsUI.lua L5215-5234](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5215-L5234) · [SettingsUI.lua L6619-6626](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6619-L6626) · [SettingsUI.lua L6915-6923](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6915-L6923) · [MapWindow.lua L1946-1984](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L1946-L1984) · [MapWindow.lua L2091-2110](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2091-L2110)

**建议改法**　前置声明恢复函数。单独保存预览活动标志和副本、楼层、锚点、缩放、显示状态。重复结束直接返回。长期可使用独立预览容器。

**验收方法**　在第 2 层打开小地图，拖到非默认位置，再进入设置预览、切页、关窗。复核位置、缩放、楼层和可见性。再测原本没有地图的情况。

### P2-6　搜索释放可能一直延期，真正执行又会重复清理

切页时外层容器被隐藏，`QS.page` 是建在它下面的子框体。提交查询后安排 45 秒检查，调度器只看子框体的 `IsShown()`。父框隐藏时子框体仍可处于 shown 状态，于是任务可能每 45 秒重新安排，隐藏页也可能继续收到解码刷新。见 [IsShown 的父框示例](https://warcraft.wiki.gg/wiki/API_ScriptRegion_IsShown) 和 [SearchStore.lua L177-192](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L177-L192)。

另有三个相互关联的缺陷。① 进入完整释放且子调用均正常返回时，外层先清数据，随后页面释放又清一次，数据层与两层出口合计有 4 次完整 GC 调用，不能据此认定正常关窗每次都跑了 4 次。② `ReleaseCaches` 在局部声明前读取全局 `REQUPDATE`，要求表和反向索引清理可能跳过。③ 清空结果后未同步清 `COUNT`、`lastQuery` 等标记，同词同版本重开可能跳过重算。见 [SearchStore.lua L386-416](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L416) · [QuestSearchUI.lua L5904-5916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5916) · [QuestSearchUI.lua L6033-6041](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6033-L6041) · [LocalQuestDB.lua L337-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L337-L354) · [LocalQuestDB.lua L548-558](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L548-L558) · [LocalQuestDB.lua L685-699](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L685-L699) · [LocalQuestDB.lua L850-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L850-L853)。

[DungeonUI.lua L14302-14305](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14302-L14305) · [DungeonUI.lua L14355](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14355) · [QuestSearchUI.lua L6113-6143](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6113-L6143) · [QuestSearchUI.lua L5918-5936](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5918-L5936) · [SearchStore.lua L418-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L418-L438)

**建议改法**　按实际可见性和离开时间管理一个释放任务，重新显示就取消。由一个入口清数据和界面缓存，统一重置索引队列、解析进度与查询版本。先移除重复全收集，再决定是否需要空闲期增量回收。

**验收方法**　提交搜索后切页或关闭主窗，跨过两个 45 秒周期。只清理一次，不重复唤醒。重新打开同一查询时结果和计数一致。模拟旧解码任务迟到，确保不会写回已释放表。

### P2-7　通用菜单每次打开都创建新框体

主菜单和子菜单关闭时只隐藏、解除父级并清引用。下次 `BuildMenu` 新建弹出框，再为每一项创建按钮、纹理、文字和脚本。普通 10 项菜单重复完整打开 100 次，按这两处构造至少发起 1,100 次框体创建，尚未计入子菜单按钮。这是源码推算。

菜单选择后有多处再次调用显示函数，例如 [MapUI.lua L3666-3681](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3666-L3681)。按 [CreateFrame 的对象生命周期说明](https://warcraft.wiki.gg/wiki/API_CreateFrame)，丢掉 Lua 引用不能回收已创建的原生框体。增长与使用次数有关，不能用一次打开后的内存数值判定严重程度。

[Hui.lua L1421-1443](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1421-L1443) · [Hui.lua L1475-1485](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1475-L1485) · [Hui.lua L1540-1548](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1540-L1548) · [Hui.lua L1613-1634](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1613-L1634) · [Hui.lua L1699-1722](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1699-L1722)

**建议改法**　主、子菜单各保留一个框体，按历史最大行数扩容。复用时重置锚点、勾选、图标、选中状态和回调引用，隐藏多余行。菜单行按当前绑定的数据响应点击。

**验收方法**　反复打开等长菜单，再交替用 5、20、5 项。统计新建框体数量是否在达到最大行数后稳定，并检查旧菜单回调不会操作新对象。

### P2-8　关闭清理提醒后，无关物品事件仍会触发全包扫描

监听 `GET_ITEM_INFO_RECEIVED` 时未使用物品 ID 和成功标志。0.3 秒内事件能合并，但回调每次强制 `BC.Get(true)`，跳过已有缓存，遍历背包并排序。入口没有检查清理开关、管理窗可见性或是否在等该物品。

首次建过管理窗后，`U.Refresh` 只检查框体存在就开始取名单并重画。区域提示还可能继续调用整体更新。声望页每 0.1 秒最多请求 3 个物品，是值得联测的来源，实际产生多少回调需记录。见 [FactionUI.lua L3128-3137](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverFaction/Core/FactionUI.lua#L3128-L3137) · [FactionUI.lua L3174-3198](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverFaction/Core/FactionUI.lua#L3174-L3198)。

[BagCleanup.lua L74-111](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L74-L111) · [BagCleanup.lua L127-140](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L127-L140) · [BagCleanup.lua L394-418](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L394-L418) · [BagCleanupUI.lua L396-415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L396-L415) · [ZoneOrb.lua L6277-6279](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L6277-L6279)

**建议改法**　只在提醒或管理窗需要时扫描。背包变化标脏，记录扫描时缺资料的物品集合，仅对相关到货事件安排补查。关闭状态保留脏标记，重开时主动补一次。

**验收方法**　用等量无关物品事件分别测试开关关闭、仅管理窗显示、只开提醒三种状态。记录全包扫描次数、访问格数和绘制次数。两处均关闭时无关事件应为零扫描。

### P2-9　专业页丢掉物品名称就绪标志，部分提示缺少备用信息

物品名接口返回名称和就绪标志，但调用方把函数放在 `and` 表达式中再赋给两个变量。按 [Lua 5.1 多返回值规则](https://www.lua.org/manual/5.1/manual.html#2.5)，此时只传递第一个值，第二个变量恒为 nil。Luacheck 在 9937 和 18901 行都报告 W221。

结果是到货补刷不能走成功分支，首次扫过后还会清空等待列表。未定价材料提示会覆盖可用名称，退回“物品编号”。其他事件有机会刷新部分内容，不能推出整页永远不刷新。工具提示的地图备用 ID 和货币图标也有同类写法。见 [ProfessionUI.lua L2393-2415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L2393-L2415) · [ProfTooltips.lua L477-478](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L477-L478) · [ProfTooltips.lua L514-515](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L514-L515) · [ProfTooltips.lua L670-676](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfTooltips.lua#L670-L676) · [ProfMainExports.lua L544-548](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfMainExports.lua#L544-L548) · [ProfessionUI.lua L14410-14432](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L14410-L14432)。

[ProfessionUI.lua L9929-9952](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L9929-L9952) · [ProfessionUI.lua L18088-18089](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L18088-L18089) · [ProfessionUI.lua L18892-18916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L18892-L18916) · [ProfHostBridge.lua L432-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfHostBridge.lua#L432-L438) · [DungeonUI.lua L5660-5668](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L5660-L5668)

**建议改法**　先判断函数是否可调用，再直接用两个变量接收返回值。补查保留尚未到货的项目，重试次数有限，页面切换后取消旧任务。

**验收方法**　分别让接口返回已缓存名称、首次缺失随后到货和始终缺失。核对材料名称、货币图标、交付地备用地图和补查次数。

## P3　加载、诊断和维护

### P3-1　可选预构建任务完成后仍会逐帧运行

只在启用 `dfPrebuild` 的分支出现。调度器把返回值不等于 true 的任务留到下一帧。预构建函数处理完一页主动再次入队，同时自身默认返回 nil。处理完 8 页后，终止分支依旧只写日志并空返回。

只要调度持续正常，该任务就不会按完成规则退队。主窗口显示时还会同时安排 0.5 秒延时回调并保留帧队列任务。未找到当前发行代码默认开启该开关的证据。

[Core.lua L1022-1059](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1022-L1059) · [Core.lua L1220-1264](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1220-L1264)

**建议改法**　只保留一种续跑机制。未完成返回 false，完成返回 true。若主动改用定时器，当前队列任务必须完成，并确保同一时刻只存在一个计时器。

**验收方法**　在隔离配置中开启预构建，覆盖进入时已开窗、运行一半开窗和全部完成。结束后无预构建队列项、无重复计时器，空队列卸载 OnUpdate。

### P3-2　模块按需标记与实际登录加载策略存在差异

7 个功能包在 TOC 中标记按需加载，但核心模块表当前未设置 `gate`。主插件的加载事件会遍历模块，对希望启用且未加载的模块立即尝试启用和加载。默认多数页签为开，技能书另看增强开关。未勾选的模块还可能被调用禁用接口。

因此，页面首次构建分帧与模块文件加载是两件事。不能把 7 个按需标记理解为登录时一定跳过 7 个包。对工具提示、动作条、地图和专业接口有依赖的模块，也不宜直接全部推迟。

[Core.lua L40-57](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L40-L57) · [Core.lua L110-120](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L110-L120) · [Core.lua L229-232](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L229-L232) · [Core.lua L1454-1463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1454-L1463) · [Core.lua L1521-1556](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1521-L1556)

**建议改法**　先记录每个模块的载入起点、完成耗时和首个消费者。区分登录必需服务、随功能启用的监听器和首次展示才需要的页面与资料。明确插件列表与内部页签开关的优先关系。

**验收方法**　分别用全新配置、仅开搜索、关闭专业保留 BIS、关闭技能书增强四套配置核对加载集合、首次打开和下次登录状态。

### P3-3　调度预算会叠加，分帧构建还会尝试改动全局 GC 参数

通用模块各自创建驱动和 1 毫秒预算。遍历任务时没有在每个任务启动前判断剩余预算。紧急、步骤和普通队列也可能先执行一项再检查。核心另有 1.5 毫秒队列，普通任务在紧急任务排空后没有再次判断战斗状态。登录还连续加入两次相同的 90 步回收任务。

副本、模块、专业三条构建路径尝试调整 Lua GC，收尾写回固定值 200、200 并调用 restart，未保存进入前的状态。如果客户端允许这些操作，就可能影响其他任务。调用被保护时是否生效待测。见 [DungeonUI.lua L1911-1924](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L1911-L1924) · [ModulePaint.lua L233-248](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L233-L248) · [ProfPaint.lua L360-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfPaint.lua#L360-L375)。

[Core.lua L971-986](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L971-L986) · [Core.lua L1232-1248](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1232-L1248) · [ModulePaint.lua L35-56](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L35-L56) · [ModulePaint.lua L80-115](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L80-L115) · [ModulePaint.lua L117-148](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L117-L148)

**建议改法**　先在每项执行前检查截止时间和战斗状态，保留公平轮转。合并重复回收请求。优先去掉页面层全局 GC 调参，确需保留时只让一个管理器负责并在最后一项退出后还原实际旧值。

**验收方法**　同时触发多个模块构建，记录单帧累计耗时、各队列最长等待和战斗状态。对照单模块测试，单次切片目标不能直接当整帧上限。

### P3-4　自动测试的全局包装与超时统计可能污染后续诊断

启用 `dfAutoTest` 时直接替换全局 `CreateFrame`，正常路径靠多层延迟回调还原。额外包装的刷新、目录和数据函数未见对应还原，闭包会继续保留日志。若中途异常，还原全局函数的回调可能没有排入。

另一个独立问题在页面计时。无标记超时会传入 `now - s.t0 + 0.75`，这里的 now 就是起始时刻，后续按毫秒取整会记为约 1 毫秒。已有标记时则取最后一个标记。测试中的慢帧计数也和只保留前 24 条示例共用一个条件。

[Core.lua L1063-1115](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1063-L1115) · [Core.lua L1153-1186](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1153-L1186) · [Core.lua L1385-1434](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1385-L1434)

**建议改法**　诊断局部计数优先。若必须包装，登记并还原全部原函数，异常也要清理。超时以当下计时器减起始值并明确标记未完成。慢帧总数和示例上限独立。

**验收方法**　模拟无标记超时、超过 24 个慢帧样本、包装期间中断。结束后原函数引用恢复，日志停止追加，超时不再显示为近零。

### P3-5　几个内部变量越过模块边界，装备商人提示还使用了声明前的变量

装备商人页先检查全局 `curName`，之后才计算局部货币名。通常会漏掉获取说明，商品行本身仍能拿到局部值。把计算提前后还需要按对应货币筛选，避免给所有商人都显示同一条获得途径。

编译结果还确认 `UsableCap`、`BuildKeybindRow`、`ITEMQ_RESET` 被写成了通用全局。传奇页读到的 `SetStepGlow` 也不是另一个文件的局部函数。见 [LegendaryUI.lua L1064](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L1064) · [TierUI.lua L824](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L824)。这些现象说明存在命名冲突或缺省分支失效的可能，尚未发现特定插件冲突。

[GearUI.lua L1030-1039](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1030-L1039) · [GearUI.lua L1097-1108](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1097-L1108) · [BisUI.lua L3115-3118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/BisUI.lua#L3115-L3118) · [MainFrame.lua L1059](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L1059) · [MainFrame.lua L1577](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L1577) · [LocalQuestDB.lua L850-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L850-L853)

**建议改法**　内部函数提前声明为局部，跨文件用明确的模块表导出。需要兼容外部入口时只保留有前缀的接口。

**验收方法**　独立加载与并用其他插件时分别检查商人货币说明、装备等级上限、按键设置、任务索引重置和传奇步骤高亮。

## 审计范围和证据边界

| 模块 | 业务及配置 Lua 数 | 主要检查内容 |
| --- | ---: | --- |
| DungeonsForever | 34 | 核心启动、地图、清理、通用菜单、计时、保存与事件 |
| DungeonsForeverSearch | 8 | 文本解码、任务索引、搜索、提交与释放 |
| DungeonsForeverProf | 39 | 专业资料、价格提示、收藏导入、分帧与补刷 |
| DungeonsForeverGear | 7 | 商人、装备目录、BIS、加载和数据分页 |
| DungeonsForeverClass | 12 | 宏、传奇页、职业展示与跨文件依赖 |
| DungeonsForeverExplore | 6 | 暗月宏、计时与探索页入口 |
| DungeonsForeverSpell | 9 | 技能书资料、动作条替换、战斗排队 |
| DungeonsForeverFaction | 2 | 物品预热、滚动与刷新 |
| DungeonsForeverPvP | 2 | 物品读取、滚动与开页刷新 |
| DF_CNLocale | 1 | 语言选择和保存变量初始化 |

- **加载和语法**　10 个 TOC 均列出 16001，清单检查无报错。递归解析 3 个 XML 后找到 298 个直接或间接引用的 Lua 文件，包含语言条件分支。仓库全部 302 个 Lua 文件通过 Lua 5.1 纯编译。其余 4 个位于主模块的职业资料路径，职业子模块使用独立文件，未把这些副本当成重复运行。
- **静态分析**　120 个业务及配置文件约 22.4 万行。运行 TOC、API、全局变量、受限值扫描和 Luacheck，核查编译指令中的全局读写。人工逐条跟踪高影响调用链，没有逐行人工通读所有生成数据和第三方库。Lua 的局部变量可见性参见 [Lua 5.1 作用域说明](https://www.lua.org/manual/5.1/manual.html#2.6)。
- **数据完整性**　按仓库格式静态拼接并解压了 228 组搜索数据，共 4,643 片，长度全部与头部声明一致。装备 24,019 组数据可完成 Base64 解码与解压，另 4 项是数值元数据。技能书 36 组能解码为 UTF-8 文本。未逐条验证 CBOR 字段、法术等级、掉率、服务器任务条件或专业路线正确性。
- **API 与客户端**　本机无限服程序文件版本为 1.60.1.71619。[Core.lua L3-15](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L3-L15) 中的 `ns.IsTitan` 是数个受支持版本共用的布尔值，无限服也为真。通用 API 扫描的 3,596 条记录中有 2,943 条未收录或未验证，19 条旧接口提示、1 条迁移提示。两处受限值扫描命中不直接等同于无限服错误。未用泰坦或正式服接口规则代替无限服核验。
- **其他检查**　抽查了模块配置迁移、专业收藏导入、语言分支、战斗门禁和菜单关闭。未确认存在默认加载即崩溃、全账号存档必然丢失或团本卡顿的证据。声望、PvP 和语言模块未单独列出高优先级问题。调试开关问题单独降级。完整 GC 次数、框体数和队列推导均为代码路径分析，不是采样结果。
- **边界**　仅读取和静态分析原仓库。未执行插件主逻辑，未修改原仓库、游戏安装、配置和远端，未在无限服内做实测。

## 建议的验收顺序

1. **先用模拟接口保护玩家内容**。记录销毁、动作条和宏接口的输入，检查取消、角色状态变化、光标忙和失败分支。
2. **再测冷启动和连续操作**。从空缓存打开任务详情，验证 NPC 196 和物体 31。交替输入两个搜索词，方向键选第 2 行后回车。打开副本路线样式菜单，关闭设置后检查原地图位置和楼层。
3. **最后对比性能**。同角色、同插件组合，分别做冷登录、首次打开、连续切页、关窗后等待 90 秒。记录创建框体数、背包扫描次数、后台计时器、任务队列长度、GC 调用和慢帧。先确认行为修正，再讨论实机帧率改善。
