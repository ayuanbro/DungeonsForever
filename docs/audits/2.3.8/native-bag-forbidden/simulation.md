# 原生背包使用物品的离线模拟

[返回审计结论](README.md) · [逐组 CSV](simulation.csv) · [转入实机验证](verification.md)

**查包和点击是两个独立的观测点。** 132 组中有 30 组在原生查包时观察到 Gear 污点。所有组使用预先干净的按钮时，普通右键进入 `UseContainerItem` 替身的执行路径均保持干净。最后人为污染实际读取的 `bagID`，132 组都能检出传播。现有证据没有把查包时的污点与真实的物品使用弹窗连起来。

## 输入与方法

使用 Elune 4.0 的读写污点模式，每个组合使用独立虚拟机。审计主线取 [2.3.8](https://github.com/ayuanbro/DungeonsForever/commit/b2f08abcba181149777b98a7ed5a64a3fdbdee63) 及祖先。按下列 Git 范围取 28 个提交，以 `DungeonsForeverGear/Core/BagArrow.lua` 的 Git blob 去重，保留每份实现的最早提交。下方第二条以末次提交为例。相同文件的多个版本共用一个样本，其他模块不一定相同。

```sh
git rev-list --reverse db8304c^..b2f08ab
git rev-parse b2f08ab:DungeonsForeverGear/Core/BagArrow.lua
```

每份完整的 `BagArrow.lua` 与 [71619 原生 UI](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/version.txt) 中的[枚举器](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L2334-L2381)、[按袋号查帧](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L2416-L2422)、[遍历物品](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L535-L578)、[刷新](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1189-L1241)、[点击分发](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1683-L1698)及[物品操作](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1503-L1622)等函数切片组合运行。基础环境只有一个可见性可切换的分包、一个袋号为 0、槽位为 1 的已有按钮。没有启用第三方背包，商人、银行和交易窗口均关闭。评分、推荐价格、游戏对象、定时器、部分事件和最终操作使用替身。计时器按队列排空，不测真实帧耗时或异步竞态。

1. 先确定由原生查包预热，还是在冷缓存下先载入 Gear。加载插件并派发登录与进入世界事件，然后在独立的干净执行入口调用查包函数，记录返回时的栈污点。
2. 每轮将模拟战斗锁定打开，调用原生刷新，送入背包更新与物品数据通知，模拟一次无修饰右键。取消锁定后送入 `PLAYER_REGEN_ENABLED`，再点一次。重复四轮后追加一次普通右键，共 9 次。交换物品的场景在每轮前先刷新装备，再切回炉石。
3. 核验 9 次调用的入口状态及袋号、槽号。单独核验按钮 `bagID` 仍干净。随后只在模型中将相同数值的带污点袋号写回，再点一次作为阳性对照。此处未向真实客户端写入属性，也未调用真实的受保护操作。

### 模型校准

最初的银行替身把 `Enum.BankType.Account` 写成了 7。对照 [ItemConstantsDocumentation.lua](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemConstantsDocumentation.lua#L17-L27) 已校准为 **2**，并核对 [银行退款判断](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1605-L1611)。本矩阵银行关闭，活动银行类型返回 `nil`。仅变更该枚举后重跑，132 行结果逐字节一致。单容器、单格是人为缩小的测试输入，不能据此推导客户端总袋数、钥匙链或账号银行行为。

## 主矩阵

每个场景覆盖 11 份实现 × 2 种初始顺序 × 2 种显示选项。带标记组按该版本已实现的功能运行，关闭组关闭箭头、金币和卷轴文字，所有场景均不启用卷轴。关闭组仍保留原生后钩与扫描。

| 场景 | 输入与开关 | 查包带 Gear 污点 | 普通点击检测到污点的组数 | 阳性对照检出 |
|---|---|---:|---:|---:|
| `fixed` | 固定炉石 6948，开启组启用箭头及金币 | 10/44 | 0/44 | 44/44 |
| `swap_arrow` | 同一按钮在模拟装备与炉石间轮换，开启组只开箭头 | 10/44 | 0/44 | 44/44 |
| `swap_both` | 同一按钮轮换，开启组同时启用箭头及金币 | 10/44 | 0/44 | 44/44 |

按实现再分组，每个初始顺序各含 3 个场景 × 2 种显示选项。

| 代表提交 | 对应主线版本 | 共用该文件的提交数 | 冷缓存查包受染 | 原生先预热后查包受染 |
|---|---|---:|---:|---:|
| [db8304c](https://github.com/ayuanbro/DungeonsForever/commit/db8304c02084c7cb14dcc0d32e4629d1e3bdcde6) | 2.2.73–2.2.78 | 6 | 0/6 | 0/6 |
| [e2b1d5b](https://github.com/ayuanbro/DungeonsForever/commit/e2b1d5b7f39f7924e6847e5cad3d083d4e2e45f0) | 2.2.79–2.2.83 及数据同步 | 6 | 0/6 | 0/6 |
| [62680f3](https://github.com/ayuanbro/DungeonsForever/commit/62680f33db765ad7c6e9bf24d22f2d680edf6e53) | 2.2.85 | 1 | 6/6 | 0/6 |
| [b4d6400](https://github.com/ayuanbro/DungeonsForever/commit/b4d64008c55567f2903c4109f881c2c406f39364) | 2.2.87–2.3.0 及皮肤同步 | 7 | 6/6 | 0/6 |
| [aa75496](https://github.com/ayuanbro/DungeonsForever/commit/aa7549649c7629fca12f66a5a1d2020aa8c95fca) | 2.3.1 | 1 | 6/6 | 0/6 |
| [5fa52ac](https://github.com/ayuanbro/DungeonsForever/commit/5fa52ac59a5aad70a9478d11fb000d429446c93c) | 2.3.2 | 1 | 6/6 | 0/6 |
| [89b8f61](https://github.com/ayuanbro/DungeonsForever/commit/89b8f6165c513973525797190e3da387c46f47cf) | 2.3.3、2.3.4 | 2 | 6/6 | 0/6 |
| [2dd8794](https://github.com/ayuanbro/DungeonsForever/commit/2dd879479ccf40fd870f98c672f7d160012e5e0f) | 2.3.5 | 1 | 0/6 | 0/6 |
| [3aa268f](https://github.com/ayuanbro/DungeonsForever/commit/3aa268f89c640313f0cb3ffcac831aa7b8d8af57) | 2.3.6 | 1 | 0/6 | 0/6 |
| [397e425](https://github.com/ayuanbro/DungeonsForever/commit/397e425fb3483f4aa106d26bd336236a47efa99c) | 2.3.7 | 1 | 0/6 | 0/6 |
| [b2f08ab](https://github.com/ayuanbro/DungeonsForever/commit/b2f08abcba181149777b98a7ed5a64a3fdbdee63) | 2.3.8 | 1 | 0/6 | 0/6 |

### CSV 字段和自检

- `scenario`、`representative`、`bagarrow_blob`、`commits` 标明场景、代表提交、完整文件对象 ID 和同文件提交数。按 blob 汇总时提交数只取一次。
- `preinitialized` 为 1 表示原生先预热。`markers_enabled` 为 1 表示使用该场景的开启组。`lookup_taint` 为查包阶段的栈标签。
- `link_reads` 和 `vendor_calls` 统计替身被调用的次数。它们只反映构造的输入与队列，不能折算为游戏性能。2.3.8 在 `fixed` 关闭组仍读取链接 12 次，说明关显示不能替代移除适配。
- `bagid_clean`、`updateitems_clean` 和 `size_clean` 分别记录注入前的袋号、运行结束时的更新函数与容器大小是否安全。`clean_use_entries` 为普通操作到达替身且入口干净的次数。`positive_tainted` 为阳性对照检出标志，`errors` 为错误处理器捕获数。
- 正常数据有 132 个不同的“场景、文件、预热、开关”组合，每个场景 44 行。每行普通入口 9 次干净，阳性标志 1，错误 0。所有计数是控制条件下的观测值，不代表玩家发生率或修复概率。

## 另外三类对照

以下是独立测试，不计入 CSV 的 132 组。

**一、查包之后才生成按钮。** 另取 [OpenBag_Individual](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L296-L311)、[生成和建槽](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1295-L1304)、[槽位初始化](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1058-L1077)、[SetBagID](https://github.com/Gethe/wow-ui-source/blob/2b3f09328bec9bc7ccc08aa3a15090d0307d86ac/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua#L1824-L1864)，分别模拟属性回调保留污点或切换到干净事件。只有旧实现抢先枚举的开包过程在调用属性设置时带 Gear 污点。若让属性回调直接继承它，下一次点击可检出污点。若属性事件隔离，点击干净。原生先初始化、无插件、2.3.5 按名读帧三组在两种假设下均干净。共 4 × 2 种组合。原生源码注释说明了隔离意图，真实 C 引擎是否在玩家那条路径上留下污染尚未验证。

**二、公共 API 与专业加载。** 在既有按钮上，干净对照、旧枚举、旧专业包装、无关字段写入与后钩、三项叠加，分别切换战斗状态，共 10 次均未污染使用入口。人为污染 `bagID` 或 `DoesItemExist` 的 4 次对照均能检出。替换 `RequestLoadItemDataByID` 确可使该键不安全，原生预存的引用仍保持原值。

再提取两个版本的 `CoinWant`、`VendorRec`、`EnsureProfAPI` 及已就绪的 getter。开启推荐，模拟可用的买卖价。表中计数仅指一次金币判定触发的模块加载尝试。

| 初始状态 | 2.3.7 | 2.3.8 |
|---|---:|---:|
| 专业 API 已可用 | 0 | 0 |
| 配置不需要专业模块 | 0 | 0 |
| 已禁用 | 0 | 0 |
| 已加载但 API 缺失 | 0 | 0 |
| 希望加载且已启用，尚未加载 | 1 | 0 |

最后一组中，2.3.8 在 API 稍后就绪后对同一物品仍返回缓存的 `false`，重置金币缓存后才得到 `true`。这是待检查的显示时序，未产生被禁事件。

**三、记录器。** 注入模拟事件后，其他插件的事件被忽略。同一测试函数在锁定及脱战各出现一次，计数为 2，末次锁定标志为 `false`。继续送入 21 个新函数名，持久表保留 20 种，`LastForbidden` 仍报告最后一个。该测试只验证处理逻辑与内存中的保存结构，没有证明玩家客户端一定会送达事件或写盘。

## 无法由本次模拟回答的问题

引擎如何建立和复用实际物品按钮、处理受保护的属性事件、传递秘密值、执行真实物品动作及其他插件的回调，均超出替身能力。这里没有复现真实客户端弹窗，也没有测量副本帧时间。请以[同条件实机对照](verification.md)和被拒函数的首条可追溯日志定案。
