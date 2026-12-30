# 原生背包使用物品触发 ADDON_ACTION_FORBIDDEN

**建议升级到 2.3.8 取证，故障仍待实机确认。** 12 月 26 日接入原生背包后，Gear 有机会抢先初始化暴雪的容器枚举缓存。2.3.5 已移除这条主动枚举路径。离线测试能跟踪到查包时的污点，尚未证明它跨过物品按钮的属性隔离并导致下一次右键被拒。2.3.8 又清理了公共 API 包装、收窄了金币查询的加载范围，并首次为本案记录被禁函数名。

| 想核对的内容 | 入口 |
|---|---|
| 第二轮交叉验证（2.3.8） | [审计报告](round-2/README.md) · [修复建议](round-2/recommendations.md) · [601 例模拟结果](round-2/reproduction.md) · [复现包 ZIP](round-2/native-bag-forbidden-round-2-b2f08ab.zip?raw=true) |
| 第一份玩家回报要收什么、如何分组 | [实机取证与 A–G 隔离验证](verification.md) |
| 哪些场景复现了污点、哪些没有 | [模拟方法、结果及限制](simulation.md) · [132 行逐项数据](simulation.csv) |
| 2.3.8 的每处调整能解决什么 | [修复评估](#238-修复评估) |

## 报告范围

玩家反馈主要来自使用原生背包的角色。有人在副本打过几场后用物品时首次看到 Gear 弹窗，随后脱战用炉石、合剂也会触发。据回忆，最早出现问题的时间约为 12 月 20–30 日。**首批反馈者使用的确切版本、客户端构建、被禁止的函数名及第一条污染日志均缺失。** 现象提示应追查两次点击之间保留的状态，无法单独判定战斗是必要条件。

- 代码固定在 [master 的 2.3.8 提交 b2f08ab](https://github.com/ayuanbro/DungeonsForever/commit/b2f08abcba181149777b98a7ed5a64a3fdbdee63)，提交时间为 2026-12-30 19:35:10（北京时间）。完整历史截至该点有 384 个提交。筛查 12 月 14–30 日 40 个提交的完整补丁，涉及 207 个文件，重点复核 12 月 20–30 日的 28 个提交。下文日期均为北京时间。
- 原生基线为 [Forever 1.60.1.71619](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/version.txt)。这个诊断分支保留早期代码，文中指向源码的链接均固定到审计提交。此目录仅用于审计，请勿把诊断分支当作 2.3.8 客户端安装包。
- [此前的 ESC 关窗调查](https://github.com/ayuanbro/DungeonsForever/blob/ca73f4917fc386eea4e693eac30fb2b0e0159c5c/docs/audits/2.3.3/combat-esc/README.md#L1-L5)与本案共用部分容器代码。两者的观察终点分别为关窗和使用物品，关窗测试的拒绝数不计入本案。

## 从弹窗回溯右键

[事件定义](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/RestrictedActionsDocumentation.lua#L85-L94)有两个字符串参数。[原生弹窗入口](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_Game/Shared/EventImplementation.lua#L90-L92)只把第一个参数传给弹窗，[点“禁用”才会禁用并重载](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_StaticPopup_Game/GameDialogDefs.lua#L718-L731)。事件归名可以指出执行路径涉及 Gear，不能单凭它确定最早写入污点的代码。第二参数才是被禁止的函数名。应将 `ADDON_ACTION_BLOCKED` 单独记录。[事件语义](https://warcraft.wiki.gg/wiki/Event%3AADDON_ACTION_FORBIDDEN)

以鼠标无修饰键右键、普通物品、未打开商人或银行等特殊界面为例。

1. [物品按钮模板](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.xml#L157-L168)把点击交给 [OnClick](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1683-L1698)，后者分发到 `ContainerFrameItemButton_OnClick`。
2. [右键分支](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1544-L1580)读取袋号和槽号，检查物品是否存在、当前面板与物品类别。普通路径在 [1605–1621 行](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1605-L1621)记录选择来源，再调用 [C_Container.UseContainerItem](https://warcraft.wiki.gg/wiki/API%3AUseContainerItem)。点击通知在调用之后发出。
3. 这是应优先核对的受保护入口。当前不能把它写成玩家已经触发的函数。该路径没有直接遍历 `containerFrames`，也没有直接调用 `C_Item.RequestLoadItemDataByID`。全仓未发现 Gear 代调物品使用 API、覆盖原生物品按钮 `OnClick` 或给其 `bagID` 直接赋值。

## 回归窗口与证据强弱

| 时间与版本 | 可核对的变更 | 对本案的意义 |
|---|---|---|
| 12-16 至 12-25，2.2.66–2.2.83 | [2.2.66](https://github.com/ayuanbro/DungeonsForever/commit/bfc931df14a2017823aa7da3934d2e54dfa66745) 开始检查合并包可见性。[2.2.79](https://github.com/ayuanbro/DungeonsForever/commit/e2b1d5b7f39f7924e6847e5cad3d083d4e2e45f0) 调整评分。[2.2.83](https://github.com/ayuanbro/DungeonsForever/blob/676b5cbe4905d839678806c79d87349a14389d90/DungeonsForeverGear/Core/BagArrow.lua#L76-L92) 仍只检查可见性 | 若有 12 月 26 日接入前的确切同类案例，后加的原生标记解释不了该案例 |
| 12-26 22:58，2.2.85 | [首次枚举原生容器](https://github.com/ayuanbro/DungeonsForever/blob/62680f33db765ad7c6e9bf24d22f2d680edf6e53/DungeonsForeverGear/Core/BagArrow.lua#L79-L95)、[挂接 UpdateItems](https://github.com/ayuanbro/DungeonsForever/blob/62680f33db765ad7c6e9bf24d22f2d680edf6e53/DungeonsForeverGear/Core/BagArrow.lua#L239-L257)、[加载时绑定](https://github.com/ayuanbro/DungeonsForever/blob/62680f33db765ad7c6e9bf24d22f2d680edf6e53/DungeonsForeverGear/Core/BagArrow.lua#L678-L697) | 旧版本首查对象。时间、模块、原生包特征吻合，查包污点可在离线模型中出现 |
| 12-27，2.2.87–2.2.90 | [在按钮上创建金币贴图](https://github.com/ayuanbro/DungeonsForever/blob/b4d64008c55567f2903c4109f881c2c406f39364/DungeonsForeverGear/Core/BagArrow.lua#L168-L192)、[查询推荐售价](https://github.com/ayuanbro/DungeonsForever/blob/b4d64008c55567f2903c4109f881c2c406f39364/DungeonsForeverGear/Core/BagArrow.lua#L590-L607)。[2.2.90](https://github.com/ayuanbro/DungeonsForever/commit/20b299d11b0ab0798f8d05b59655a9a4da07ce55) 开始读取背包堆叠数 | 金币与提升箭头分开判断。查询、绘制和点击是不同步骤 |
| 12-29，2.3.1–2.3.4 | [改用自有子帧](https://github.com/ayuanbro/DungeonsForever/blob/aa7549649c7629fca12f66a5a1d2020aa8c95fca/DungeonsForeverGear/Core/BagArrow.lua#L192-L215)、[战斗中推迟创建](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L381-L394)、[清理提示框脚本钩子](https://github.com/ayuanbro/DungeonsForever/commit/87d4647275cde8464913b16739a8620bcdf806d2) | 收窄了直接接触原生按钮的范围，旧枚举调用仍在 |
| 12-30 02:14，2.3.5 | [改按名称读取现有帧](https://github.com/ayuanbro/DungeonsForever/blob/2dd879479ccf40fd870f98c672f7d160012e5e0f/DungeonsForeverGear/Core/BagArrow.lua#L328-L342)，并[检查 size 后选择遍历方式](https://github.com/ayuanbro/DungeonsForever/blob/2dd879479ccf40fd870f98c672f7d160012e5e0f/DungeonsForeverGear/Core/BagArrow.lua#L635-L658) | 与旧版枚举风险最直接相关的修复。完整安装后若仍复现，优先调查其他路径 |
| 12-30，2.3.6–2.3.7 | [减少重复显隐](https://github.com/ayuanbro/DungeonsForever/commit/3aa268f89c640313f0cb3ffcac831aa7b8d8af57)及[收口背包事件与刷新](https://github.com/ayuanbro/DungeonsForever/commit/397e425fb3483f4aa106d26bd336236a47efa99c) | 改变触发频率。没有找到由这些变更直接改写物品点击的证据 |

### 旧版最值得查的路径

[原生枚举器](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L2334-L2381)首次调用时会初始化共享表。若 Gear 抢先调用，随后 [开包查找](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L290-L308)、[选择空闲容器](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L436-L449)及[生成窗口](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1295-L1304)可能在受污染的执行路径上运行。这里存在两个需要分开检查的环节。

- **物品按钮是否带入跨点击状态。** [新建或复用物品按钮](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1046-L1077)依赖[对象池](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_SharedXMLBase/Pools.lua#L41-L69)。原生 [SetBagID 与 Initialize](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1824-L1864)特意经 `bagid` 属性隔离交互。必须证明后续点击实际读取的字段、方法或脚本仍带污点，才能把旧枚举和拒绝动作连起来。
- **`size` 是否尚未初始化。** [GetBagSize 和迭代器](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L535-L578)在缺值时可回写大小。但正常生成窗口会先设大小，[原生 UpdateItems](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1189-L1197)也会先遍历。仅在简化模型中省略原生预处理就得到的 `size` 污点，不能当作正常流程的结论。

### 新版仍需排除的路径

[原生后钩](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L756-L775)在刷新后同步扫描，[标记层](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L432-L470)仍以物品按钮为父帧。创建新资源有战斗限制，已有层可以显隐。[安全后钩机制](https://warcraft.wiki.gg/wiki/Taint)本身不能证明点击遭到污染。建议先隔离整个原生适配，再区分扫描、绘制和评分。关闭显示选项仍会执行[加载与挂钩](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1364-L1417)。

也检查了[背包清理](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/BagCleanup.lua#L264-L305)、[饰品手动恢复](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/ZoneHint.lua#L3024-L3039)、区域提示安全按钮和装备库页面。前两者确有拾取、转移或删除操作，归属主插件且有其他触发条件。现有记录未把它们与玩家普通右键相连。若实际被禁函数指向拾取、属性或显隐，应据此重新排序。

## 2.3.8 修复评估

[2.3.7 至 2.3.8 的差异](https://github.com/ayuanbro/DungeonsForever/compare/397e425fb3483f4aa106d26bd336236a47efa99c...b2f08abcba181149777b98a7ed5a64a3fdbdee63)中，`BagArrow.lua` 只改了金币查询的参数，并增加拒绝事件记录器。原生挂钩、按钮父子关系与主要刷新逻辑未在本次改变。

| 改动 | 代码证据与反证 | 判断 |
|---|---|---|
| 移除对外部对象的性能统计包装 | 2.3.7 的 [pfCount](https://github.com/ayuanbro/DungeonsForever/blob/397e425fb3483f4aa106d26bd336236a47efa99c/DungeonsForeverProf/Core/ProfessionUI.lua#L25982-L25993) 在函数体内才判断 `PD.PERF`。[安装包装](https://github.com/ayuanbro/DungeonsForever/blob/397e425fb3483f4aa106d26bd336236a47efa99c/DungeonsForeverProf/Core/ProfessionUI.lua#L26143-L26156)和 [initPerf 调用](https://github.com/ayuanbro/DungeonsForever/blob/397e425fb3483f4aa106d26bd336236a47efa99c/DungeonsForeverProf/Core/ProfessionUI.lua#L26553-L26556)仍会改写公共字段。该写法[至少自 10 月 19 日就存在](https://github.com/ayuanbro/DungeonsForever/blob/2879df9c27c2679e970e3682fdba0efee967a29f/Core/ProfessionUI.lua#L7488-L7494)。原生异步系统[预存函数并使用 accessor](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_ObjectAPI/Mainline/AsyncCallbackSystem.lua#L15-L54)，后续改写该键不会替换已保存的引用 | [限制包装目标为 PD](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverProf/Core/ProfessionUI.lua#L25982-L25993)值得保留。没有证明这一项能污染 `DoesItemExist` 或普通右键 |
| 金币推荐传入 `noLoad` | [CoinWant](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1171-L1193)经[推荐判定](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/TipLines.lua#L1125-L1148)调用[专业入口](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L592-L615)。默认[专业排在装备之前](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L319-L335)，主插件会[按需顺序加载](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L1859-L1877)，成功后[入口直接返回 API](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverProf/Core/ProfAPI.lua#L1513-L1522)。提示框的 `VendorRecRows` 及[登录之后的任务](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForever/Core/Core.lua#L1328-L1336)仍有独立入口 | 保护未就绪的特殊时序，常规状态下对照无差异。晚就绪可能暂时漏画金币 |
| 调整 BIS 扫描提示框 | [透明扫描框](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BisUI.lua#L604-L614)仍在[武器扫描](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BisUI.lua#L635-L665)和[属性扫描](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BisUI.lua#L714-L744)中调用 `SetHyperlink`。暴雪[注册访问器](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua#L590-L609)后经[安全委托](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua#L488-L518)处理，有效数据仍可触发[回调及 Show](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua#L292-L300)。同时，类别信息可读时[箭头过滤非武器、非护甲](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1066-L1084)，[无装备槽评分提前返回](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BisUI.lua#L9751-L9755) | 删去显式显隐不能保证彻底隔离提示框。需检查扫描结束后透明框状态，直接解释炉石和合剂的证据弱 |
| [新增 FORBIDDEN 记录器](https://github.com/ayuanbro/DungeonsForever/blob/b2f08abcba181149777b98a7ed5a64a3fdbdee63/DungeonsForeverGear/Core/BagArrow.lua#L1435-L1457) | 按函数保存计数、首次和末次时间及最近战斗锁定状态。仅接收归名 Gear 的该类事件 | 最能减少当前不确定性。它无法还原首笔写入或完整栈 |

**处理建议**　先取得被拒函数和对应时间，再决定隔离哪条路径。从 2.3.4 或更早直接升级后恢复，也无法区分 2.3.5 和 2.3.8 的贡献。要单独评价 2.3.8，应在相同环境比较 2.3.7 与 2.3.8，并以外部观察结果作为共同判据。
