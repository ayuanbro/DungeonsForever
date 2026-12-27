# 圆圆的《无限副本手册》第二轮静态审计

> 历史审计记录。修正内容、触发条件与最终优先级请以[第四轮复核](round-4.md)为准。

**2.2.83 · 无限服 16001 · 2026 年 12 月 26 日**

[GitHub 固定版本 676b5cb](https://github.com/ayuanbro/DungeonsForever/tree/676b5cbe4905d839678806c79d87349a14389d90) · [第一轮报告](round-1.md) · [索引、宏模板与复核样本数据](data/search-r2.json)

## 结论与优先顺序

第一轮 17 项中，**9 项保留，7 项收窄，1 项改列为加载策略**。未发现需要整项推翻的功能问题。第一轮已经给四次 GC 和登录加载加了条件，本轮进一步核对触发入口。需要特别区分法术管理窗与登录提醒卡，两者在写入前取得的数据不同。编号沿用第一轮，便于对照。

| 顺序 | 建议 | 判断依据 |
| --- | --- | --- |
| 1 | 先保护物品、装备、动作条和已有宏 | 操作目标可在确认和执行之间改变。新增的饰品自动换回还可能跨角色继承。 |
| 2 | 先修搜索数据就绪与失效，再改排序、去重和释放 | 分类索引、任务反查和设置索引是三条独立故障链。只靠重搜或增大缓存无法同时解决。 |
| 3 | 先去掉重复建框、陈旧引用和隐藏轮询，再评估 GC | 原生框体数量和 Lua 堆大小是两个指标。单纯提高 GC 频率不能解决反复创建框体。 |

**两处修改有先后顺序。** 登录卡缺字段使写入提前失败，补字段之前须先保护旧槽位。搜索关闭后清理长期被推迟，纠正可见性之前须先隔离不能重建的静态奖励表。细节见 N03 和下文“缓存释放的前置条件”。

## 一、逐项复核第一轮的 17 个问题

“保留”表示原结论在所列条件下有明确依据。“收窄”表示其中一个入口、表现或影响需要限定。优先级按玩家可能承受的后果排列，不代表线上发生率。每行末尾的链接均固定到本次检查的提交。


| 原编号 | 复核 | 检查项 | 结论与源码 |
| --- | --- | --- | --- |
| P1-1 | 收窄 | 批量摧毁 | 弹窗和确认时各扫描一次。确认前新增的合格灰物可能进入第二份清单，此时刚加白名单的会被排除。确认后队列只留袋、格、ID，之后加白名单、同 ID 数量或总价变化不会重验。战斗和 ID 检查确实存在。拾取、销毁的调用结果也未用来判断成功。不能推定实际已经误删。<br>[BagCleanupUI.lua L473-498](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L473-L498) · [BagCleanup.lua L96-118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L96-L118) · [BagCleanup.lua L263-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L321) |
| P1-2 | 收窄 | 动作条替换 | 管理窗单项和批量路径传入有效的最高法术 ID，但没有保留每格原 ID。战斗或光标忙时只保留最后一批，执行前不核对原槽和新黑名单，写入后才查结果。正常启动后 Stop 会清队列。登录卡实际显示后的路径另见 N03。<br>[SpellRankUI.lua L505-515](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L505-L515) · [SpellRankUI.lua L680-699](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L680-L699) · [SpellRank.lua L398-409](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L398-L409) · [SpellRank.lua L550-561](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L561) · [SpellRank.lua L600-660](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L600-L660) |
| P1-3 | 收窄 | 同名宏 | 职业宏会附加空格和 DF。仅基础名相同通常不命中，命中完整名或旧名时直接编辑，未核对宏正文归属。内置模板也有同名异文。暗月“找弗里克”没有该后缀，只找到角色宏时索引先被置零，再尝试 DeleteMacro(0)。确定的是错误参数，不能由此判定删除了哪个宏。<br>[ClassCombatUI.lua L46](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L46) · [ClassCombatUI.lua L198-223](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L198-L223) · [ClassCombatUI.lua L735-741](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L735-L741) · [ExploreDarkmoon.lua L76-110](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L76-L110) · [ExploreDarkmoon.lua L1733-1755](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L1733-L1755) |
| P2-1 | 保留 | 路线样式菜单 | 详情页路线按钮在有路线时显示，选中具体有分段的楼层可进入回调。3695 行读取全局 resyncRouteAll，3714 行局部定义无法被前面捕获。菜单直接调用该函数，正常环境会在保存样式后中断。设置页走已导出方法，不能混为一谈。<br>[MapUI.lua L4418-4430](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L4418-L4430) · [MapUI.lua L3604-3609](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3604-L3609) · [MapUI.lua L3683-3725](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapUI.lua#L3683-L3725) · [Hui.lua L1627-1631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1627-L1631) · [SettingsUI.lua L2391-2408](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2391-L2408) |
| P2-2 | 保留 | 接交任务索引 | 首次读取五个延迟键时，先移出队列，再取尚未解码的文本。队列耗尽仍是非 nil 的空表，后续进不了初始化分支。完成回调为空。原始数据含有效映射，普通 NPC 详情可走到该路径。<br>[LocalQuestDB.lua L672-684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L672-L684) · [LocalQuestDB.lua L699-755](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L699-L755) · [LocalQuestDB.lua L1042-1043](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L1042-L1043) · [SearchStore.lua L347-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L347-L354) · [QuestSearchUI.lua L4876-4896](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4876-L4896) |
| P2-3 | 保留 | 回车选错结果 | 同步完成会把方向键选中的行重置为第一项。跨帧时回车会立即读取上一批或空结果。前者不要求机器慢，后者与调度时序有关。<br>[SearchBar.lua L172-175](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchBar.lua#L172-L175) · [TopSearch.lua L376-403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L376-L403) · [TopSearch.lua L541-564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L541-L564) |
| P2-4 | 保留 | 关窗和首领跳转 | 关闭没有使分帧查询失效。解码完成可按非空输入再查，隐藏列表有再次显示的路径。普通副本首领入口定时执行三次，意图搜索的掉落入口最多六次，缺少用户后续选择校验。两条是不同入口，不能相加为一次操作九次。<br>[TopSearch.lua L437-440](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L437-L440) · [SearchStore.lua L164-175](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L164-L175) · [SearchStore.lua L274-291](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L274-L291) · [ModuleSearch.lua L511-525](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L511-L525) · [IntentSearch.lua L841-848](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L841-L848) · [DungeonUI.lua L6194-6237](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L6194-L6237) |
| P2-5 | 保留 | 地图预览 | 预览操作实际小地图外壳，结束时 pcall 读取未定义的全局 MiniRestorePos，错误被吞掉。没有保存原楼层，原副本为空时也缺少独立的预览标志。首次设置搜索建索引亦可触发，见 N09。<br>[MapWindow.lua L1946-1984](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L1946-L1984) · [MapWindow.lua L2091-2110](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MapWindow.lua#L2091-L2110) · [SettingsUI.lua L6619-6630](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6619-L6630) · [SettingsUI.lua L6719-6725](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6719-L6725) |
| P2-6 | 收窄 | 搜索缓存和 GC | 只有搜索页回车或 Esc 触发的 Commit 安排 45 秒检查。顶部检索不负责安排。切页藏的是外层，内层仍可为 shown，检查会续期。完整释放链无异常执行才有四次全收集调用。正常关闭时不能认定已执行。<br>[QuestSearchUI.lua L1553-1561](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1553-L1561) · [QuestSearchUI.lua L5904-5935](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5935) · [QuestSearchUI.lua L6113-6143](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6113-L6143) · [DungeonUI.lua L14355](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14355) · [SearchStore.lua L386-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L438) |
| P2-7 | 保留 | 菜单建框 | 同一按钮在菜单已打开时再按只关闭。真正构造一次会新建弹出框和每行按钮，关闭只隐藏、解除父级。按 100 次真正构造、每次 10 行推算，至少 1,100 次建框调用。<br>[Hui.lua L1421-1443](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1421-L1443) · [Hui.lua L1475-1478](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1475-L1478) · [Hui.lua L1540-1548](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1540-L1548) · [Hui.lua L1699-1722](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Hui.lua#L1699-L1722) |
| P2-8 | 收窄 | 背包事件 | 0.3 秒内事件已合并，不能按事件总数计算扫描次数。但无关物品也触发强制扫描。关闭提醒仍允许单开管理窗。管理窗从未创建时跳过重画，建过再隐藏时仍可绘制。<br>[BagCleanup.lua L394-418](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L394-L418) · [BagCleanupUI.lua L396-415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L396-L415) · [SettingsUI.lua L5488-5499](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5488-L5499) · [ZoneOrb.lua L6277-6279](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneOrb.lua#L6277-L6279) |
| P2-9 | 保留 | 专业物品补刷 | 短路表达式把双返回值压成一个，就绪变量恒为 nil。首次扫过还会清掉待补列表，未定价材料名可能退回编号。其他事件有独立刷新路径，影响限定在上述分支。<br>[ProfessionUI.lua L9931-9952](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L9931-L9952) · [ProfessionUI.lua L18892-18916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L18892-L18916) · [ProfHostBridge.lua L432-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfHostBridge.lua#L432-L438) · [DungeonUI.lua L5660-5668](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L5660-L5668) · [ProfessionUI.lua L2393-2416](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfessionUI.lua#L2393-L2416) |
| P3-1 | 保留 | 可选预构建 | 仅 dfPrebuild 开启时。每页主动再入队，回调自身又未返回 true，完成分支同样空返回。主窗持续关闭且无异常时，8 页后可留下 9 份同一回调逐帧执行。主窗显示时还可另排延时任务。<br>[Core.lua L1022-1059](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1022-L1059) · [Core.lua L1220-1264](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1220-L1264) |
| P3-2 | 改列策略 | 登录载入 | 7 个包声明按需载入，主模块仍会在自身载入后尝试启动已启用的功能。源码只能证明加载时机，不能证明它超出预算或应该完全延后。保留为性能验证项。<br>[Core.lua L40-57](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L40-L57) · [Core.lua L110-120](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L110-L120) · [Core.lua L1454-1463](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1454-L1463) · [Core.lua L1521-1541](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1521-L1541) |
| P3-3 | 收窄 | 预算和回收参数 | 模块预算独立，均为软限制。模块普通队列已有战斗判断。核心的例外要求该帧有紧急任务、随后排空且预算有余。三处会尝试设置 GC 参数并写死恢复值，是否获准需客户端验证。<br>[Core.lua L1232-1248](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1232-L1248) · [ModulePaint.lua L88-148](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L88-L148) · [ModulePaint.lua L233-248](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ModulePaint.lua#L233-L248) · [ProfPaint.lua L360-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverProf/Core/ProfPaint.lua#L360-L375) · [DungeonUI.lua L1911-1924](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L1911-L1924) |
| P3-4 | 收窄 | 诊断与首绘 | 全局包装残留和 24 条慢帧计数上限只涉及 dfAutoTest。普通页面另有无阶段标记时的超时计时单位错误、就绪标记提前的问题。比如装备页排入 RefreshSoon 后即记首绘，实际绘制可能下一帧才发生。<br>[Core.lua L1063-1115](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1063-L1115) · [Core.lua L1153-1186](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1153-L1186) · [Core.lua L1386-1434](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1386-L1434) · [DungeonUI.lua L14388-14399](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L14388-L14399) · [GearUI.lua L4369-4390](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L4369-L4390) · [GearUI.lua L4677-4684](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L4677-L4684) |
| P3-5 | 保留 | 变量作用域 | 货币提示使用了声明前的 curName。BuildKeybindRow、UsableCap、ITEMQ_RESET 为全局写入，属于冲突隐患。传奇页有内嵌和独立两份实现，后加载的独立实现读全局 SetStepGlow。不能据此认定已有跨插件冲突。<br>[GearUI.lua L1097-1108](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/GearUI.lua#L1097-L1108) · [MainFrame.lua L1577](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/MainFrame.lua#L1577) · [BisUI.lua L3115-3118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/BisUI.lua#L3115-L3118) · [LocalQuestDB.lua L850-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L850-L853) · [DungeonsForeverClass.toc L42-44](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/DungeonsForeverClass.toc#L42-L44) · [TierUI.lua L3816-3817](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/TierUI.lua#L3816-L3817) · [LegendaryUI.lua L19-20](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L19-L20) · [LegendaryUI.lua L1064](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/LegendaryUI.lua#L1064) |

## 二、第二轮补充的 12 项发现

本轮补充 2 项 P1、8 项 P2 和 2 项 P3。P1 优先保护玩家物品，P2 涉及功能正确性和长期使用，P3 涉及局部交互或特定环境。下列例子是根据代码和数据设计的核验条件。

### 物品、动作条与白名单

#### N01　P1　换回饰品时可能沿用另一个角色的记录

账号存档 ui.zoneHint 的 carrotSwap、argentSwap 只记栏位、原饰品或空标记、临时饰品 ID。写入发生在 EquipTo 之前，未先确认装备成功。登录会读出这份记录，进入世界会执行 Heal 和 Sync。自动装备的开关只约束换入，已有记录可继续触发换回。参见 [SavedVariables 存档范围](https://warcraft.wiki.gg/wiki/SavedVariables)。

**触发条件与边界**　设角色甲从空栏自动装备 11122 后正常退出，角色乙手动佩戴同款饰品并使用同一栏。乙登录时若未骑乘、有空背包格且不处于忙碌状态，就可能按甲的空栏记录把乙的饰品放进背包。12846 分支有同类风险，触发条件是离开适用区域。已有战斗、光标、施法和临时物品 ID 检查，不能据此推断物品会丢失。

**建议与验收**　待恢复记录按角色 GUID 隔离，身份未就绪或旧记录没有归属时不自动写入。装备成功才提交，手动换装后作废。历史日志虽有角色名和 12 条上限，但完成后仍可被 Heal 重新采用，应只用于诊断。替身测试要覆盖跨角色、同角色手动重戴、换入失败、两栏互换和正常重登恢复。

[DungeonsForever.toc L14](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/DungeonsForever.toc#L14) · [Core.lua L123-126](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L123-L126) · [ZoneHint.lua L38-42](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L38-L42) · [ZoneHint.lua L1594](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L1594) · [ZoneHint.lua L2411](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2411) · [ZoneHint.lua L2468-2483](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2468-L2483) · [ZoneHint.lua L2522-2546](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2522-L2546) · [ZoneHint.lua L2555-2577](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2555-L2577) · [ZoneHint.lua L2580-2613](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2580-L2613) · [ZoneHint.lua L2616-2646](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2616-L2646) · [ZoneHint.lua L2649-2681](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2649-L2681) · [ZoneHint.lua L2754-2803](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2754-L2803) · [ZoneHint.lua L2842-2873](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2842-L2873) · [ZoneHint.lua L2902-2907](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L2902-L2907) · [ZoneHint.lua L3520-3533](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3520-L3533) · [ZoneHint.lua L3565-3573](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/ZoneHint.lua#L3565-L3573)

#### N02　P1　双击摧毁可以把对甲的一次点击用于乙

可选的双击模式使用 0.5 秒窗口。提醒卡的键固定为 card，列表键只包含背包号和格号。第一轮已经指出卡片会重取候选。本轮确认列表行也存在相似问题。第二击执行当时的回调，提醒卡还会重新取当前最便宜的候选。

**触发条件与边界**　先点一次甲，在 0.5 秒内让卡片改为乙，或者让同一格被乙替换并重绘行回调，再点一次。第二次传给 DeleteSlot 的期望 ID 可能已经是乙，现有校验可以通过。若旧行未重绘且 ID 改变，现有校验会挡住。此风险与 P1-1 批量确认独立。

**建议与验收**　首击保存候选快照，重绘换目标、换页、关闭或过期时撤销。第二击比较实际物品、数量和保护规则，变化后重新开始计数。用替身验证两击不同目标时删除调用为零，同一目标稳定时最多一次。

[BagCleanup.lua L155-174](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L155-L174) · [BagCleanup.lua L244-254](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L244-L254) · [BagCleanup.lua L263-289](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L289) · [BagCleanupUI.lua L359-378](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L359-L378)

#### N03　P2　法术提醒卡缺少真正执行替换所需的 ID

ShowCard 把待选项复制成展示行，保留名称、槽位和等级，漏掉 bestId。点击“全部替换”将这些展示行直接交给 SR.Apply，执行函数在拿取法术前就会因缺失 ID 失败，有槽位的失败行会汇总到手动拖动提示，卡片随后隐藏。

**触发条件与边界**　对比同一待替换法术从管理窗和已显示的提醒卡进入时传入的数据。结论限于提醒卡实际显示且有勾选项的路径，不能认定每次登录都会弹卡，亦不能把该路径计为已发生的动作条覆盖。

**建议与验收**　先为 P1-2 增加执行前原槽检查，再让两处共用同一替换请求。未勾选、原槽变化、有效目标缺失和黑名单变化时不得写入。失败应保留原因。

[SpellRankUI.lua L859-884](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L859-L884) · [SpellRankUI.lua L821-831](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRankUI.lua#L821-L831) · [SpellRank.lua L550-593](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L593) · [SpellRank.lua L600-631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L600-L631)

#### N04　P3　名单管理窗的清空按钮缺少点击处理

管理窗构造 clearBtn 只设置了悬停和离开脚本，白名单页会显示“清空白名单”。相邻的全部摧毁按钮有独立点击脚本。

**触发条件与边界**　在管理窗和设置页各查看一次清空入口。设置页另有绑定，范围仅限管理窗。没有证据表明点击管理窗按钮会误删物品。

**建议与验收**　两处共用确认流程，标明清空后会失去保护的条目数。取消不改变名单，确认后刷新候选、取消旧摧毁请求。

[BagCleanupUI.lua L272-294](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L272-L294) · [BagCleanupUI.lua L418-425](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L418-L425) · [SettingsUI.lua L5488-5499](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5488-L5499) · [BagCleanup.lua L347-352](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L347-L352)

### 搜索结果与设置索引

#### N05　P2　八类顶部搜索首次访问可能停留在构建中

各分类的 slowSearch 先把 building 置为 true，再读延迟代理。SearchIdx 未就绪时取到 nil，buildSearchChunked 正常返回 false。pcall 的首个返回值仍为 true，失败分支不走，完成回调也不会执行。后续重搜被 building 挡住。

**触发条件与边界**　冷启动后首次通过顶部搜索查“炼金术”“秘法洞察宝珠”“铁炉堡”，观察专业、配方、声望三个目标入口。在相同会话等候数据到达后重查，对比预先解码完成的条件。普通物品等其他入口可以正常出现，不能拿它们证明分类已完成。

**建议与验收**　把等数据、构建中、可用和失败重试分开。数据到达时只唤醒等待者，构建拒绝和异常都必须复位。每个分类冷、热各查两遍，外加一次中断后重试，确认不会重复启动或永久空结果。

[Data_SearchIndex.lua L1-5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_SearchIndex.lua#L1-L5) · [ModuleSearch.lua L57-62](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L57-L62) · [ModuleSearch.lua L272-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L272-L321) · [SearchStore.lua L118-127](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L118-L127) · [SearchStore.lua L302-309](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L302-L309) · [SearchStore.lua L366-379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L366-L379) · [TopSearch.lua L276-286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L286)

#### N06　P2　普通 NPC 的数字 ID 被当成名称片段

搜索页提示支持编号。ScanKind 先在名称文本找数字，随后把数字规范化，再扫同一名称文本。第二次仍不比较 idList 中的实际编号。顶部另有部分数字兜底，未补齐普通 NPC。

**触发条件与边界**　16 个 NPC 名称分片含 15,569 条，名称中含“196”的有 0 条，ID 196 对应“伊根·派特斯金纳”。先按名字定位，再对照数字。首领、补充任务、客户端可回填物品要单独验收，不能一概而论。

**建议与验收**　纯数字优先复用 nameByIdPaged 按各类别的数值 ID 查询，按类别和 ID 去重，再保留普通名称中的数字匹配。测 196、0196、同号异类和数字恰好出现在名称中的记录。

[QuestSearchUI.lua L1544-1547](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1544-L1547) · [QuestSearchUI.lua L751-808](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L751-L808) · [QuestSearchUI.lua L916-960](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L916-L960) · [LocalQuestDB.lua L215-233](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L215-L233) · [LocalQuestDB.lua L996-1021](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L996-L1021) · [TopSearch.lua L287-311](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L287-L311) · [LocalQuestDB.lua L282-305](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L282-L305)

#### N07　P2　先截断再排序，完整同名结果可能没有入围

名称分页按数据顺序走，凑齐该类别上限就返回。顶部随后才用完全相等、前缀、子串排序。即便所有分片已经就绪，较后的精确匹配也进不了这次排序。

**触发条件与边界**　第四节的样本表给出三组真实名称的候选位置。用完整名称检查对应类别与 ID，其他类别补出同名结果也要分别记录。冷加载未齐时的命中顺序可以不同。

**建议与验收**　可建立精确名称索引，或按预算分帧维护每类最佳候选，发现更高优先级结果时替换。避免把每次按键改成同步全表扫描。测迟到的精确项和多个同名项。

[TopSearch.lua L33-38](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L33-L38) · [TopSearch.lua L325-375](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L325-L375) · [TopSearch.lua L383-391](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L383-L391) · [LocalQuestDB.lua L215-233](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L215-L233) · [LocalQuestDB.lua L261-269](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L261-L269)

#### N08　P2　补充任务按名称查找受此前浏览顺序影响

QuestExtra 是带 __index 的代理，按键访问才 rawset 已访问项。搜索页直接对代理做两轮 pairs，遍历时不能拉取未访问项。客户端已缓存名称还有另一条补充路径。

**触发条件与边界**　补充数据共 87 条，68 个 ID 不在主任务名称表中。这 68 条中有 52 个不同名称在主表也不存在。对比“吉姆的歌谣”1281 和“更合适的奖励”8259 在按 ID 访问前后按名称搜索的表现。不能认定 68 条都永远搜不到。

**建议与验收**　为补充任务提供可枚举的完整名称索引，或从解码结果构造一次只读列表。按 ID 合并主表、补充表、客户端名称，验收时交换访问顺序。

[Data_QuestExtra.lua L1-5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestExtra.lua#L1-L5) · [DungeonsForeverSearch.toc L426](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L426) · [SearchStore.lua L366-379](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L366-L379) · [QuestSearchUI.lua L834-854](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L834-L854)

#### N09　P2　顶部设置检索无法自行启动索引，建索引还可能改变真实预览

顶部提供者检查 IsIndexReady，初始为假时直接返回，跳过会调用 buildIndex 的 SearchSettings。未找到主动调用 PrewarmIndex 的加载路径。另一个入口启动索引时，captureTab 通过运行页面构建函数收集条目，副本地图页未隔离真实预览。

**触发条件与边界**　对比首次打开设置之前、在设置搜索框获得焦点后两次顶部搜索。同时检查当前地图、楼层和 SW.mapHolder。地图构建会写入 holder 并调用 RenderPreview，延后 0.05 秒的另一处预览也只检查自身 IsShown。

**建议与验收**　先拆出不创建控件、不应用地图配置、不接管小地图的设置元数据，再由顶部首次查询按需启动。完成后只恢复当前可见、同一查询的结果。避免为解决冷启动把整套页面构造提前到登录。

[ModuleSearch.lua L324-344](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L324-L344) · [SettingsUI.lua L41](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L41) · [SettingsUI.lua L877-929](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L877-L929) · [SettingsUI.lua L5179-5186](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5179-L5186) · [SettingsUI.lua L5215-5234](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L5215-L5234) · [SettingsUI.lua L6473-6475](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6473-L6475) · [SettingsUI.lua L6622-6629](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6622-L6629) · [SettingsUI.lua L6830](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6830) · [SettingsUI.lua L6943-6954](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6943-L6954)

### 长期占用与后台任务

#### N10　P2　设置页重复建按钮，关闭重开还会保留旧提示框

SelectTab 即使命中缓存的页面内容，renderTabs 仍会隐藏全部标签按钮、替换数组并重新创建。窗口再次显示且下一帧仍开着时会重建当前页，旧页被隐藏并解除父级。样品 GameTooltip 会追加进 H.activeTips，tt.__card 又指回旧卡片，未找到相应移除。

**触发条件与边界**　“提示框”有六个标签，100 次实际执行此页 renderTabs 对应 600 次创建按钮调用。“专业”预览每次正常重建有两个样品，100 次此类重建可追加 200 个提示框引用。只切标签不等于重建 100 个内容页。索引模式跳过样品，以上是按代码推算，未测内存字节数。

**建议与验收**　标签按钮按位置复用，展示页优先更新现有控件。样品使用固定数量的提示框，切页时解绑旧卡片和延迟回调。比较预热后第 1、10、100 次操作的框体数、样品引用数和 GC 后堆大小。

[SettingsUI.lua L6470](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6470) · [SettingsUI.lua L6541-6567](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6541-L6567) · [SettingsUI.lua L6570-6617](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6570-L6617) · [Core.lua L841-853](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L841-L853) · [SettingsUI.lua L6726-6733](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L6726-L6733) · [SettingsUI.lua L2275-2286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L2275-L2286) · [SettingsUI.lua L4928-4934](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L4928-L4934) · [SettingsUI.lua L1742-1778](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/SettingsUI.lua#L1742-L1778)

#### N11　P2　任务详情隐藏后仍有半秒轮询

StartWatch 创建没有挂在详情页下的独立框体。每帧累加时间，达到 0.5 秒检查当前选择。仍选中任务才读 QuestDataSig，签名变化才调用 PaintDetail。DET.watch 阻止重复创建，没有对应的隐藏停表逻辑。

**触发条件与边界**　看过一个任务后切页，再关主窗。分别检查无选择、选择非任务和保留任务三种状态。前两种只应计入空唤醒，最后一种还可能读取任务数据。没有依据断言每半秒必然重画或每次选中都增加一个计时器。

**建议与验收**　页面不可见、失去选择或离开任务类别时停用监听，重新显示后核验一次签名。用计数器分别检查唤醒、读签名、重画三种调用。

[QuestSearchUI.lua L5639-5658](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5639-L5658) · [QuestSearchUI.lua L5717-5724](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5717-L5724) · [DungeonUI.lua L8683-8695](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/DungeonUI.lua#L8683-L8695)

#### N12　P3　手柄检测可持续轮询，提示处理可能波及其他插件

收到 GAME_PAD_CONNECTED 后最多有一个五秒 ticker。若手柄 UI 一直未启用或检测 API 不可用，Try 提前返回，ticker 不停。检测到启用后会尝试注销公共对象的 ADDON_ACTION_FORBIDDEN 事件，未按插件来源区分。

**触发条件与边界**　将“设备已连接”和“手柄界面已启用”分开验证。前者可能留下轮询，后者才尝试注销事件。调用有 pcall，不能判定客户端一定允许注销，未发现同处对 ADDON_ACTION_BLOCKED 的处理。

**建议与验收**　优先使用状态变化事件，轮询要有超时和断开清理。保留公共报错渠道，只提示本插件与手柄相关的已知限制。

[Core.lua L761-810](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L761-L810)

## 三、物品保护和写入前检查

### 批量确认应当绑定哪份清单

| 时点 | 当前代码能确认什么 | 建议验收标准 |
| --- | --- | --- |
| 打开确认框后，背包多出一件可摧毁灰物 | 确认按钮触发第二轮扫描，可纳入弹窗没展示的物品 | 只允许执行玩家看到的清单。内容变化要重新确认 |
| 弹窗后加白名单，随后才按确认 | 第二轮扫描会排除已保护项 | 应继续排除。用这个反例防止误判“白名单完全不生效” |
| 确认后，轮到后续格之前才加白名单，或同 ID 的堆叠发生变化 | 每步核对 ID，没有核对白名单、数量和金额 | 重新取当前物品、锁定状态、规则和数量，变化就跳过并提示 |
| 光标已占用、拾取失败或客户端未允许销毁 | 有清光标、受保护调用和战斗检查，但删除调用没有以确认拿到目标为前提。返回 true 也不代表物品已消失 | 不干预玩家已有光标。只有确认持有请求对应物品时才继续，失败立即停止，并用背包状态确认结果 |
| 管理窗关闭、重复确认 | 确认框挂在 UIParent，管理窗的 Close 只隐藏管理窗。队列没有独占标志或撤销标记 | 关窗使未确认请求失效。一个批次执行期间不可启动第二个批次 |

[BagCleanupUI.lua L457-498](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L457-L498) · [BagCleanupUI.lua L510-512](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanupUI.lua#L510-L512) · [BagCleanup.lua L96-118](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L96-L118) · [BagCleanup.lua L263-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/BagCleanup.lua#L263-L321)

### 动作条和同名宏的反例

- 动作条要区分**检测时、排队时、写入前**。给同一法术的每个槽分别记录原类型和 ID。排队后把其中一格改成宏或另一技能，恢复可执行时只能改动其余仍符合条件的格子。当前写后验证只能证明新法术是否放上去，不能保护被替换的内容。[SpellRank.lua L550-580](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L550-L580) · [SpellRank.lua L600-631](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSpell/Core/SpellRank.lua#L600-L631)
- 对 272 个职业宏模板按简体中文名称和原始正文比对，找到四个同名异文组，分别为“破甲”“指向治疗”“自我治疗”“潜行”。例如四个职业的“自我治疗 DF”正文模板分别引用不同治疗技能。这里对比的是替换技能占位符之前的文本。角色隔离、职业可用性和宏作用域决定是否真的发生碰撞。[Data_ClassCombat.lua L1479-1480](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L1479-L1480) · [Data_ClassCombat.lua L2284-2285](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L2284-L2285) · [Data_ClassCombat.lua L2482-2483](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L2482-L2483) · [Data_ClassCombat.lua L3161-3162](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/Data/Data_ClassCombat.lua#L3161-L3162)
- 创建前查完整名称和所在作用域，核对是否为本插件上次写入且未被玩家改过的正文。重名且来源不明时可另存，或先让玩家查看差异。暗月分支应先验证索引为正且指向目标。[ClassCombatUI.lua L175-223](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L175-L223) · [ClassCombatUI.lua L711-712](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L711-L712) · [ClassCombatUI.lua L735-760](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverClass/Core/ClassCombatUI.lua#L735-L760) · [ExploreDarkmoon.lua L76-110](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverExplore/Core/ExploreDarkmoon.lua#L76-L110)

## 四、搜索数据交叉验证

### N05 的范围

八类提供者的索引分别有装备 12,410、配方 2,017、BIS 861、职业任务 202、声望 70、探索 45、职业专精 28、专业 13 条，合计 **15,646 条分类记录**。另有收藏 208 条，未并入这个计数。分类之间存在重复，同一名称还可以从普通物品或其他入口命中。这个数字只表示索引规模，不能当成玩家漏搜数量。[DungeonsForeverSearch.toc L18](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L18) · [ModuleSearch.lua L272-289](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L272-L289)

### N07 的最小数据样本

按名称分片原始顺序拼接，在每个类别内统计包含该词的候选，位置从 1 开始。这里模拟所有分片均已就绪，仅评估该类别能交给排序器的内容。

| 查询 | 类别 | 包含词的记录 | 候选上限 | 精确匹配在候选流中的位置 |
| --- | --- | ---: | ---: | --- |
| 衬衣 | 物品 | 73 | 16 | 第 62 条，ID 223323 |
| 召唤 | 任务 | 97 | 16 | 第 32、58 条，ID 1713、8315 |
| 月亮井 | 物体 | 20 | 8 | 第 9 至 20 条，首个 ID 177232 |

[DungeonsForeverSearch.toc L3022](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L3022) · [DungeonsForeverSearch.toc L4156](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4156) · [DungeonsForeverSearch.toc L4713](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4713) · [LocalQuestDB.lua L261-269](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L261-L269) · [TopSearch.lua L33-38](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L33-L38)

### 修复索引后还要检查的两件事

1. **不同跳转目标可能互相覆盖。** 普通物品先入列，装备、BIS 和普通物品统一为同一类键，按 ID 保留先到者，去重发生在排名之前。12,410 条装备中 12,087 条和普通物品同 ID，其中 10,506 条也同名。861 条 BIS 全都在普通物品中有同 ID 同名记录。用 7230“重拳先生的大锤”检查三个入口。产品若只希望一行，可以保留一行并允许选择跳转目标。数据重合本身不算缺陷。[TopSearch.lua L276-286](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L276-L286) · [TopSearch.lua L312-323](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L312-L323) · [TopSearch.lua L383-391](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L383-L391)
2. **NPC 接交任务数据恢复后，详情分帧要记住进度。** 用“伊根·派特斯金纳”按名称定位 NPC 196，应能查到发放任务 33、可交任务 33 和 5261。用顶部“石狮子”定位物体 31，应有发放 248、249 和交付 94。普通搜索页没有独立物体标签。详情阶段 4 在每行后检查 1.2 毫秒预算，跨帧返回时没有保存当前子段与行号，可能重画标题和前几行。阶段 0 保存了游标，可仿照处理。只有这些列表非空并且发生让帧时才有此风险。[QuestSearchUI.lua L1563-1568](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L1563-L1568) · [QuestSearchUI.lua L4765-4795](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4765-L4795) · [QuestSearchUI.lua L4876-4896](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4876-L4896) · [DungeonsForeverSearch.toc L4490](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4490) · [DungeonsForeverSearch.toc L4541](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4541) · [DungeonsForeverSearch.toc L4595](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4595) · [DungeonsForeverSearch.toc L4601](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4601)

### 回车、关窗与延迟跳转

建议把每个结果绑定到查询文字、查询序号和目标身份。测三条路径。第一，等查询完成，按下键选第二条，再回车，应打开第二条。第二，输入新词后立即回车，旧词结果不得被打开。第三，开始查询后关闭窗口或主动切换首领，等解码和延迟任务结束，窗口不得重开，目标不得被改回。[TopSearch.lua L376-403](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L376-L403) · [TopSearch.lua L437-440](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L437-L440) · [TopSearch.lua L541-564](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L541-L564) · [SearchStore.lua L164-196](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L164-L196) · [ModuleSearch.lua L511-525](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L511-L525) · [IntentSearch.lua L841-848](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/IntentSearch.lua#L841-L848)

## 五、长期占用与缓存释放的前置条件

**先保护任务奖励数据，再修关闭判断。** 当前释放函数把静态 QuestRewards 和懒加载代理放进同一个清理列表并逐键清空。QuestRewards 由加载时的 Lua 表直接赋值，共 **2,208 个任务键**。未找到释放后重新填充这张表的路径。任务详情、区域奖励和提示框仍读取它。完整清理一旦执行，本次界面的奖励资料就可能变空，重载插件会重新加载文件。玩家实际持有的物品、任务进度不受这张展示表影响。[SearchStore.lua L386-415](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L415) · [DungeonsForeverSearch.toc L4892](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/DungeonsForeverSearch.toc#L4892) · [Data_QuestRewards.lua L1-5](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/Data_QuestRewards.lua#L1-L5) · [QuestSearchUI.lua L3747-3757](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L3747-L3757) · [QuestSearchUI.lua L4662-4668](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L4662-L4668) · [TipLines.lua L174-179](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/TipLines.lua#L174-L179)

1. 把静态表和可重建缓存明确分开，释放时只处理后者。用任务 6 的三个奖励物品 6076、60、3070 做基准，连续两轮释放、重开，都要与首次相同。
2. 把索引失效做完整。ReleaseCaches 里的 REQUPDATE 在局部声明之前，读到的是全局。后面的重置函数也没有恢复 IDX_QUEUE、IDX_PENDING。清理 RES 时同步重置结果计数和上次查询标志，取消尚未完成的旧任务，避免同词重开走旧的快速返回。[LocalQuestDB.lua L337-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L337-L354) · [LocalQuestDB.lua L548-550](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L548-L550) · [LocalQuestDB.lua L688-699](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L688-L699) · [LocalQuestDB.lua L730-749](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L730-L749) · [QuestSearchUI.lua L5904-5938](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5938) · [QuestSearchUI.lua L6033-6041](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6033-L6041)
3. 让各个仍在使用数据的入口共同决定何时清理。父框隐藏时，子框自己的 [IsShown 状态](https://warcraft.wiki.gg/wiki/API_ScriptRegion_IsShown) 可能为真。关闭后应检查实际可见性、未结束查询和其他消费者。等待期内重开需要取消旧定时任务。[SearchStore.lua L420-438](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L420-L438) · [QuestSearchUI.lua L6113-6143](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L6113-L6143)
4. 合并释放入口。正常走完整条调用链时，外层调用一次数据释放，页面释放内部又调用一次，再加页面和最外层各一次全量回收，共四处调用。这里统计代码路径，未测每次回收的耗时或客户端是否接受。优先移除重复清理，观察自然回收表现。[SearchStore.lua L386-416](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L416) · [QuestSearchUI.lua L5904-5916](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/QuestSearchUI.lua#L5904-L5916)

### 查询时产生的临时表与长期持有的数据

- **反复分配。** scanNamePages 先在文本中找词，只在包含该词的分片上建三个新表，存行首、行尾和 ID。每次命中要重新遍历该片的所有 ID，纯数字查询还可能重复扫描。下一次查询可复用小写文本，三个表仍需重建。建议先消除数字重复扫描，再按实测热点决定是否把行偏移缓存到对应分片，随其一起淘汰。[LocalQuestDB.lua L215-275](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L215-L275) · [LocalQuestDB.lua L996-1021](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/LocalQuestDB.lua#L996-L1021)
- **分类构建成功后的常驻数据。** N05 解决后，提供者的 built 闭包会引用 ID、名称、起止位置和小写文本。清空 SearchIndex 代理和 LRU 并不会清空这些闭包。体量受分类数据规模限制，反复输入不会按次数复制同一份。应明确哪些分类需要常驻，需回收时同时重置构建状态，并阻止旧任务再次写回。[ModuleSearch.lua L57-69](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L57-L69) · [ModuleSearch.lua L93-155](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L93-L155) · [ModuleSearch.lua L292-321](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/ModuleSearch.lua#L292-L321) · [SearchStore.lua L386-408](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L386-L408)
- **缓存上限的例外。** 24 MiB 的 LRU 与 8 MiB 的文本缓存独立计量，两者都在剩一项时停止淘汰。单项过大时可越过名义上限。未据此判定当前数据越限。[SearchStore.lua L8-9](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L8-L9) · [SearchStore.lua L34-43](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L34-L43) · [SearchStore.lua L323-345](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L323-L345)

### 哪些迹象值得追踪

| 类型 | 依据 | 后续应记录的量 |
| --- | --- | --- |
| 重复创建并保留 | 共享菜单 P2-7、设置页 N10。隐藏或解除父级不能视作释放，参见 [CreateFrame 生命周期](https://warcraft.wiki.gg/wiki/API_CreateFrame) | 同一场景预热后的框体数、标签按钮数、样品引用数，以及切页遍历旧样品的次数 |
| 仍有后台工作 | N11 和 N12 都有单例保护。P3-1 额外要求开启预构建 | 隐藏 60 秒内分别记录轮询、签名读取、绘制、队列长度 |
| 使用过的不同结果逐渐积累 | recent 按类型和 ID 存时间，评分只判断键存在。同一项重复使用会覆盖，未见按年龄或上限清理 | 分开测试重复同一项和连续不同项。按产品意图限制最近记录的数量或期限 |
| 有上限或估算值 | 三个日志上限各为 50、80、50。LRU 的 24 MiB 是成本估算，部分按原始字符串长度的十倍计入 | 观察缓存淘汰后仍被页面、闭包或代理持有的对象。不能把上限当作插件总内存，也不能据此宣称无泄漏 |

[TopSearch.lua L349-354](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L349-L354) · [TopSearch.lua L406-410](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/TopSearch.lua#L406-L410) · [Core.lua L1363](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1363) · [Core.lua L1378](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1378) · [Core.lua L1405](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForever/Core/Core.lua#L1405) · [SearchStore.lua L8-18](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L8-L18) · [SearchStore.lua L135-146](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L135-L146) · [SearchStore.lua L302-316](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverSearch/Core/SearchStore.lua#L302-L316)

## 六、审计边界与复核方法

- 此轮核对 GitHub master 与本地 HEAD，检查基线与第一轮一致。302 份 Lua 文件逐一比对第一轮 SHA-256，并用 Lua 5.1 仅编译，复核 10 份 TOC 的第一轮检查结果。语法通过无法证明 UI、异步事件、受保护操作或真实耗时正常。短路表达式和多返回值参见 [Lua 5.1 手册](https://www.lua.org/manual/5.1/manual.html#2.5)。
- 离线按 TOC 元数据顺序拼接、Base64 解码、解压，解析结构化数据和文本映射。四类名称 55 个分片，四类关联数据 157 个分片，所核对的 ID 顺序、首尾、名称或文本行数和清单计数一致。宏模板按指定的简体中文数据文件统计。详细数据见 [复核样本](data/search-r2.json)。这里只验证结构和选取的关联关系，未对照游戏服务器逐条校订掉落、任务或物品内容。
- N01 至 N12 是第二轮补充检查项，包含第一轮同一功能下的独立路径。其余联动风险不再重复计数。P1 优先用模拟 API 记录调用，涉及摧毁、改宏、换装和动作条的验收均不应使用真实玩家资产。
- 本轮仅做静态读取和离线数据核验。未启动游戏，未运行插件逻辑，未改源码、客户端或玩家存档，未提交或推送。所有复测步骤是建议的验收条件。
