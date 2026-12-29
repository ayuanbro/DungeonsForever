# 第三轮补充回放与复现包勘误

[资料目录](README.md) · [独立审稿](review-round3.md) · [修订方案](repair-notes.md)

适用于 Forever 1.60.1.71619、Windows x64 Elune 4.0。所有表格来自离线观察。单个场景用全新 Elune 进程回放，少数探针在一次进程中顺序记录多个状态。各矩阵有交集，不能累加推定现场故障概率。

## 1. 旧包错误和防回潮

旧包可从[历史提交 764a331](https://github.com/ayuanbro/DungeonsForever/blob/764a3319222a3189d41b1ef46c00fe227a54977e/docs/audits/2.3.3/combat-esc/ESC-evidence.zip)回溯，旧 SHA-256 为 `484ff0017d3544eefc6a70ddce49c950ec8a2c0ee28e6e8618bc511c9f6d5dfc`。同路径的新包已修正下表。原插件没有被改动。

| 旧回放的模拟常量 | 71619 核定值 |
|---|---|
| 钥匙链 −2 | Keyring = −1。−2 为 Characterbanktab，−3 为 Accountbanktab |
| 普通包和材料包未完整定义 | Backpack = 0，Bag_1 至 Bag_4 为 1 至 4，ReagentBag = 5 |
| 角色银行 20–28 | CharacterBankTab_1 至 _9 为 6–14 |
| 战团银行 30–38 | AccountBankTab_1 至 _9 为 15–23 |
| 六类背包过滤位 1、2、4、8、16、32 | 对应装备、消耗品、专业、垃圾、任务及材料的位值为 2、4、8、16、32、128。另补齐禁用整理、排除卖垃圾和资料片过滤位 |

依据为 `Blizzard_APIDocumentationGenerated/BagIndexConstantsDocumentation.lua` 25–51 行、`BagConstantsDocumentation.lua` 50–59 行及 `Blizzard_FrameXMLBase/Constants.lua` 165–166 行。回放直接从 Enum.BagIndex 取主包、钥匙链常量。prepare.py 在提取片段前将 27 个 BagIndex 和 10 个 BagSlotFlags 与原生定义逐项比对，任一不一致就停止。本次在隔离副本中分别破坏钥匙链、角色银行首项、战团银行末项及材料分类位，四次都被拦下。

更正后重跑 [810 组面板](matrix.csv)、[10 组按键](keyboard.csv) 和 [12 组轨迹](trace.txt)，三个文件同历史提交逐字节一致，24 个基础输入片段和测试变体的哈希未变。枚举更正提升了模拟输入的准确性，没有改变这些场景的结果。没有据此推断银行功能已测。

## 2. 如何解读基础矩阵

按 build、skin、scenario、bags、panel 配对 original 和 named。以 denials 大于 0 统计出现过保护拒绝的场景。258 对中，原逻辑 204 组拒绝，按名称读取 0 组拒绝，余下 54 对双方均无拒绝。810 组中另含关闭模块、施法优先等对照。两次按键不是两组场景。首次成功关闭后重开再测，首次失败则保留原窗，最后脱战重试。

- blocked 表示目标仍显示且检测到原生保护拒绝。consumed 表示按键由其他步骤处理，目标仍显示。closed 表示目标已隐藏。拒绝计数通过模拟记录器得到，不代表屏幕提示次数。
- cold 先完成设置再让 DF 接触空缓存。warm 由原生先建缓存。late 延迟设置事件。rewarm 切换设置后让 DF 先重建。hotdirty 切换后由原生先重建。dirtyCombat 在设置变化后模拟进战。peace 为非战斗对照。
- merged 仅四个普通包参与合并，extra 打开材料包条件，key 打开钥匙链条件。无材料包或无钥匙链的场景用于隔离原生分支。带 extrakey 的补测固定五个装备包槽和七个原生容器候选框体。
- 主矩阵 named 是已有按名称模拟变体。extra_panels 的 aloneSafe 直接替换为[本轮 P0 评审函数](repair-notes.md)，增加类型判断和数量转换。所有变体仅作用于离线测试副本。

## 3. 三版本与菜单回退

[extra_panels.csv](extra_panels.csv) 共 420 行。仅装载对应提交的 BagArrow 和必要依赖，原生面板管理器执行 ShowUIPanel、最大化和关闭流程，另加入原生游戏菜单和清目标逻辑。框体、目标、声音及 C 接口由桩模拟。以 menu_shown_after_1、menu_shown_after_2 判断菜单实际模拟显示状态，同时记录打开次数。

| 固定版本 | 原始拒绝 | P0 拒绝 |
|---|---:|---:|
| [2.3.1](https://github.com/ayuanbro/DungeonsForever/commit/aa7549649c7629fca12f66a5a1d2020aa8c95fca) | 40/50 | 0/50 |
| [2.3.2](https://github.com/ayuanbro/DungeonsForever/commit/5fa52ac59a5aad70a9478d11fb000d429446c93c) | 40/50 | 0/50 |
| [2.3.3](https://github.com/ayuanbro/DungeonsForever/commit/89b8f6165c513973525797190e3da387c46f47cf) | 40/50 | 0/50 |

每版每侧 5 类面板 × 5 种时序 × 2 种布局。300 行面板场景组成 150 对，原逻辑 120/150，P0 0/150。剩余 120 行均无面板。empty 组首按显示菜单 60/60，再按关闭。target 组首按清目标，第二按显示菜单 60/60。该模型不能解释所有空屏 ESC 无反应的投诉。

## 4. 同时启用材料包与钥匙链

[extra_bags.csv](extra_bags.csv) 共 168 行。2.3.3 两种皮肤、7 种时序、合并和分离两种布局、地图及角色等 3 个面板位置。原始 48/84 组拒绝，按名称读取 0/84。warm、hotdirty 及 peace 提供阴性对照。

[extra_slots.csv](extra_slots.csv) 记录 11 个状态观察点，使用原生生成和遍历片段，物品池、容量、视觉和回调时机可控。

| 观察 | 结果 | 边界 |
|---|---|---|
| 4 个布局 | 合并、分离均覆盖设定的 74 个真实可用格，缺失 0，重复 0。存在扩展锁定格时调用物品查询桩 78 次，含额外 4 次。 | 74 是测试容量，不代表所有角色。 |
| 2 个容量状态 | 强制在未初始化时扫描，size 从干净变为带 DF-test 来源，正常初始化对照保持干净。 | 未证实实际登录会发生该异常顺序。 |
| 5 个复用阶段 | 物品 123 换成 456，等待数据期间旧层仍显示，完成加载后清除。主动注入 Hide 失败时旧层仍显示，warm_deferred 为 false。 | 隐藏失败由测试主动注入，不能据此断言实机会拒绝。 |

## 5. 分开验证引用、元素、设置与回调

[extra_reads.csv](extra_reads.csv) 的 6 组独立读操作覆盖初始干净、赋空表、赋已有表、只写首项、插入首项、两者同时发生。读引用和判断条件就可能传播 upvalue 来源。若仅元素带来源，读取干净引用和构造迭代器均保持安全，取得首项时才改变。

[extra_mechanism.csv](extra_mechanism.csv) 的 39 行分为三类。下面的状态操作只在隔离的 Elune 虚拟机中执行，不能用作插件修复或游戏内探针。

- callback 共 6 行。使用 71619 的 CallbackRegistry.lua 和 GlobalCallbackRegistry.lua。在干净栈预先建立事件键后，对比是否额外注册只记录自身状态的监听器。原始均拒绝，P0 和未加载 DF 均关闭。该桩没有复刻原生 AttributeDelegate 的完整 C 安全切换，不能外推到插件第一次创建事件键或任意第三方回调。
- trace 共 3 行。依次读取 secure_entry、secure_after_condition、secure_first_item。原始为 true/false/false，仅去引用来源为 true/true/false，P0 为 true/true/true。
- state 共 30 行。keep 保留现场，ref 仅去除 containerFrames 捕获引用的来源，clear 同时将这个缓存置空，flag 在干净栈重写合并设置，all 同时执行 clear 和 flag。flag_clean_before/after 记录设置字段的安全状态。表中“拒”代表两次拒绝，“关”代表两次均可关闭。各组脱战都能关窗。

| 设置时机与布局 | keep | ref | clear | flag | all |
|---|---|---|---|---|---|
| cold 纯合并 | 关 | 关 | 关 | 关 | 关 |
| cold 合并带额外单包 | 拒 | 拒 | 关 | 拒 | 关 |
| cold 分离带额外单包 | 拒 | 拒 | 关 | 拒 | 关 |
| late 纯合并 | 拒 | 拒 | 拒 | 关 | 关 |
| late 合并带额外单包 | 拒 | 拒 | 拒 | 拒 | 关 |
| late 分离带额外单包 | 拒 | 拒 | 拒 | 拒 | 关 |

这组结果把直接读缓存和经 isUsingCombinedBags 传播区分开来。模拟器的来源标签只能解释当前模型，无法证明真实 71619 C 引擎逐指令等价。

## 6. 第三方接口模拟

[extra_compat.csv](extra_compat.csv) 共 8 行。前两行验证 DF 的注册时机。模拟宿主早就绪时注册 dfbis、dfcoin，登录及计时器完成后再加载注册 0 个。所有相关功能开关关闭时，两组都替换了模拟 YUI 的文字方法。

其余 6 行在 named 版本下改变模拟 GetAllFrames 内部行为。返回空表时均正常。主动枚举或在 pcall 中枚举时，冷缓存两组均连续拒绝，热缓存两组正常。此项故意构造间接调用，不能归因于真实 Baganator 或任何未加载的第三方插件。

## 7. 离线复跑步骤

只在全新的独立目录解压。不要安装到 Interface/AddOns。复跑会重写副本中的结果文件，并在 parts 下生成源码片段。包内没有游戏源码、完整插件、存档或运行程序。

1. 准备 Python 3.11+、Git 和 [Elune 4.0 Windows amd64](https://github.com/Meorawr/elune/releases/tag/v4.0)。发行包 SHA-256 为 `7a293ff5124c398c8516b05f7deae552223b48415fcb27ee756661554e2d6646`。解压后可执行文件应在 `elune/elune-4.0-windows-amd64/bin/lua.exe`。
2. 将原生源码放入 `native/<唯一目录>/Interface/AddOns`，同一目录下与 Interface 并列放 version.txt。版本必须为 1.60.1.71619，快照 `2b3f09328bec9bc7ccc08aa3a15090d0307d86ac`。
3. 指定本地 DungeonsForever 仓库，保留 2.2.87 原版 b4d64008、双皮肤 97235e8、2.3.1 aa75496、2.3.2 5fa52ac、2.3.3 89b8f61 五个提交对象。rerun.py 按完整提交号只读提取。无需切换工作分支。不要启用 Python 的 -O。
4. 在解压目录运行以下命令，将参数替换为本地仓库路径。

```powershell
python -B rerun.py --repo "<DungeonsForever 本地 Git 仓库目录>"
```

脚本先校验 SHA256SUMS，随后执行 prepare.py、matrix.py、extra_panels.py、extra_bags.py、extra_compat.py、extra_mechanism.py，并检查输入、配对数、菜单状态及重建文件的字节一致性。CSV 按 Windows 风格写入，trace.txt 和 source-hashes.json 在本轮指定的 Windows 环境生成。缺少源版本、校验失败或断言失败时即停止。

仅排查基础场景可在准备完 parts 后运行以下命令。下列 Lua 命令只适用于离线 Elune。

```powershell
.\elune\elune-4.0-windows-amd64\bin\lua.exe -E replay.lua master alone - cold split map trace
.\elune\elune-4.0-windows-amd64\bin\lua.exe -E replay.lua master aloneSafe - cold split map trace
```

全套复跑后可删除专用测试副本。实机安全验收和证伪条件另见[整改方案](repair-notes.md)。
