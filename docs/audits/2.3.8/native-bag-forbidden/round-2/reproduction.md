# 第二轮回放方法与数据字典

[返回结论](README.md) · [离线运行器](replay.py)

## 输入和运行方式

使用 Python 3.13、Git 和 Elune 4.0 的 lua 可执行文件。本次 Elune 可执行文件 SHA-256 为 `445AECA47A50F67D05FCB196F1A8E3D0DF500ADEB28617539E7D05739C612EAC`。输入为含历史对象的 DungeonsForever 仓库，以及 [Forever 71619 原生源码树](https://github.com/Gethe/wow-ui-source/tree/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac)，后者根目录应包含 version.txt 和 Interface。运行器从只读 Git 对象与指定原生源码抽取片段，通过标准输入在独立 Elune 进程中运行。它不操作客户端，不修改工作树，不加载玩家存档。仅使用经核实的源码、可信的本地解释器和 Git 仓库。

PowerShell 示例。三个路径变量指向本地仓库根目录、原生快照根目录、Elune 的 lua 可执行文件。在本报告目录内执行，结果发送到标准输出。

```powershell
python -B ./replay.py async --repo $repo --native $native --elune $elune
python -B ./replay.py fixed --repo $repo --native $native --elune $elune
```

| 参数 | 用例数 | 场景和数据 |
|---|---:|---|
| `buttons` | 198 | [分包与合并包、三种开关状态、11 种时序、三类标记](buttons.csv) |
| `async` | 144 | [9 种请求及反证条件 × 1 或 2 格 × 背包模式 × 包格隔离模型 × 加载或跳过 BagArrow](async.csv) |
| `fixed` | 120 | [容量固定在 1、2、16 格。战斗开关、请求顺序、槽号隔离、背包模式及另一物品最后返回](fixed.csv) |
| `history` | 80 | [五版 BagArrow × 背包模式 × 原生是否预热 × 包号、槽号分别是否隔离](history.csv) |
| `controls` | 36 | [9 种单因素对照 × 是否清除测试标记 × 背包模式](controls.csv) |
| `bis` | 4 | [属性就绪、回退、空行、提示框创建失败](bis.txt) |
| `coin` | 2 | [2.3.7、2.3.8 专业晚加载](coin.txt) |
| `batches` | 12 | [全开及仅箭头，重算序号分别落在末批或之前](batches.txt) |
| `visual` | 5 | [已建箭头或金币的显示、父层显示、卷轴改字、箭头隐藏失败](visual.txt) |

共 601 例。每种条件独立启进程，不是随机抽取的 601 次玩家操作。主矩阵 7,578 次仅统计 `buttons`。其他组含正对照和有意施加的失败，不合并为“故障率”。

## 模型边界

- 完整加载相应提交的 BagArrow.lua。主基线为 `b2f08abcba181149777b98a7ed5a64a3fdbdee63`，BagArrow 的 Git blob 为 `b5237617d68c2ee02448233516ea8fb993bb4895`。BisUI、DungeonUI、Core、TipLines 均按测试需要抽取函数，未启动整个插件。`debug` 仅在独立 Elune 内使用。
- 使用 71619 的 [原生 XML 分工](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.xml#L278-L305)、[背包索引](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/BagIndexConstantsDocumentation.lua#L25-L52) 和 [主背包限制](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L2790-L2798)。键鼠场景，构造 7 个命名容器与合并包。主背包号 0，普通包 1–4，材料包 5，钥匙链 −1。分包跨包测试为普通包 1 关闭后同一普通容器承接包 2。合并包是主背包加普通包，未假设主背包框能单独承接普通包。没有覆盖所有特殊容器。
- 使用原生 SecureTypes、ProxyUtil、Pools、ContinuableContainer 及 ContainerFrame 的查包、开关、绑定、布局排序、标脏、刷新、冷却、普通右键等代码。保留 [背包内选择来源](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_FrameXMLUtil/ItemUtil.lua#L138-L148) 和 [银行类型](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/BankFrameTemplates.lua#L93-L95) 的相关 Lua 逻辑。C 帧、事件分发、图形、实际物品、计时器和安全委托使用替身。渲染及计时按先后顺序推进，不代表真实耗时。
- `buttons` 使用可控的加载、评分和推荐替身，隔离其他模块；`async` 和 `fixed` 另接入原生 Item.lua 和 AsyncCallbackSystem.lua，按实验顺序投递事件。后两组的关键前提是客户端确实走 [ObjectAPI 清单](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_ObjectAPI/Blizzard_ObjectAPI.toc#L4-L8) 中的 Mainline 实现，且真实物品请求在原生注册时尚未返回。同步命中、不同版本实现、事件重入或底层隔离均可能改变结果。BIS 可见性、装备、缺失物品名称和请求时序由实验输入指定。
- `clean` 表示 Elune 当前栈无标记，`DungeonsForeverGear` 是加载实验时指定的来源标签。`TestSource` 是人工对照。没有向游戏发送任何点击、调用任何真实受保护 API，也没有产生真实 FORBIDDEN。[安全执行模型](https://warcraft.wiki.gg/wiki/Taint)、[使用物品的调用限制](https://warcraft.wiki.gg/wiki/API%3AUseContainerItem) 与 [战斗锁定](https://warcraft.wiki.gg/wiki/API%3AInCombatLockdown) 用来确定观测点。是否被暴雪引擎拒绝只能由实机判定。
- 测试中的 `fakeID` 是普通 Lua 字段，真实 `SetID/GetID` 由客户端实现。隔离模式在实验台用干净常量独立回写，代表另一端假设。没有证据认为任一端完全等于 71619 的真实行为。点击从独立安全栈进入按钮，避免把诊断代码查找按钮时读到的污染计入硬件点击。
- 结果按行校验。合并包 `cancel` 的 `attributes` 可能随 Lua 表迭代顺序变化，回收时按钮与包号配对不同。复核以同一用例的绑定、点击、创建及实际标记状态为准。

## 如何读数据

**buttons**　`absent` 只跳过 BagArrow，`off` 加载该文件并关闭箭头、金币、卷轴，`on` 全开。`sync` 同步，`same` 同格，`moveslot` 同包换格，`cross` 跨包，`cancel` 关包取消，`stack` 连续标脏，`dirty` 加背包与物品事件，`cold` 战斗首开，`late` 战斗开包后加载插件，`unreadable` 注入不可读哨兵，`retry` 在不可读期间再派发事件。最后两项恢复可读后才脱战。[SecretArguments](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua#L209-L223) 约束实参，不能由此推断返回值必为秘密值。

`old → rebound → delivered → regen → next_refresh` 依次表示换物前、重绑后、交付后、脱战后、再次正常刷新。A 为箭头，C 为金币，S 后接卷轴文字，横线表示没有可见标记。10001、10002 为合成样本，274947 使用插件自带映射。随后循环四轮战斗切换，交替放入标记物品和普通物品，检查实际包号与槽号。`combat_created` 仅统计按钮附属层、贴图和文字。`combat_writes` 是替身记录的显隐和改字操作，不含所有颜色设置，亦不含隐藏评分提示框。

**async**　`first` 为 BIS 先请求同 ID，`second` 为原生先，`other` 不同 ID，`hidden` 页面隐藏，`cached` 手册已命中，`canceled` 在原生数据返回前关包，`none` 不请求。`without_callback` 仅在回放台跳过额外登记；`reset` 仅在回放台清除首钮扩展状态。`queue` 是读队列后的执行状态。`new_frame_entry` 和 `new_attribute_entry` 分别在构造及写属性的替身入口采样。为隔离造帧误差，新增按钮由预先干净构造的对象代表。`second_both_isolated` 只控制该新增按钮的包号和槽号。`-` 表示无该步骤。

**fixed**　每个按钮在新栈独立模拟右键。`other_last=1` 表示第二件无关物品最后返回，只用于 2、16 格。`extended_d1 / bag_d1 / slot_d1 / click_d1` 是首轮带标记的扩展状态、包号、模拟槽号和点击计数，`d2` 指同容量再开包。`slot_isolated=1` 对所有按钮隔离模拟槽号。原生对象池可能重新排列按钮，不按索引猜测对象身份。

**history 和 controls**　历史组固定原生端，只替换 BagArrow，预热发生在加载插件之前。2.2.87、2.3.3 在未预热时共 16 组进入带标记的创建入口；2.3.5、2.3.7、2.3.8 共 48 组未出现。阳性对照刻意改变离线模型输入，不能当作真实插件写入。

**其他输出**　`bis` 的 TIP / SCAN 是提示框创建和 SetHyperlink 调用，TIPSTATE 依次为创建数、扫描数、永久停用标志、属性负缓存与伤害缺失标志。`coin` 的 PROF 依次为专业加载数、订阅数、接口就绪状态。`batches` 的四次 VISIBLE 依次为预热、重算、脱战、再刷新。`visual` 的 PARENT 为自有层是否显示，CHILD 为仍处于显示状态的子资源。父层隐藏时，子资源即使标为显示也暂不可见。
