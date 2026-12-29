# 第三轮交叉验证 · 战斗中 ESC 关不掉原生面板

[资料目录](README.md) · [补测结果和复跑](reproduce.md) · [修订后的整改方案](repair-notes.md)

审稿基线为 [DungeonsForever 2.3.3](https://github.com/ayuanbro/DungeonsForever/tree/89b8f6165c513973525797190e3da387c46f47cf) 与 Forever 1.60.1.71619。原生源码采用 Lychee 的 `forever` 快照 `2b3f09328bec9bc7ccc08aa3a15090d0307d86ac`。下文行号只适用于这组输入。核对了 304 份 Lua、3 份 XML 和 10 份 TOC 与该 DF 提交的一致性。本次交付只更新诊断材料。

## 1. 给维护者的结论

**建议单独验证 P0，仅替换装备模块的原生背包框体发现方式。** 登录期由 DF 先建立原生缓存，是目前证据最强的候选根因。在 Elune 4.0 中，只加载 BagArrow 和最小依赖也能连续拒绝两次战斗关窗。换成按名称读取框体，原矩阵的 258 对中有拒绝的场景由 204 降至 0。覆盖报障版 2.3.1 的独立补测也支持这个方向。

实机归因仍待完成。没有玩家出错当次的首个写入栈，也没有真实 71619 的同条件 P0 前后对照。场景按触发条件构造，比例不能作为发生率或修复率。

- 保留已有的脚本钩子清理。离线结果推翻了“必须叠加旧 HookScript 才能触发”的假设，无法排除个别玩家另有输入拦截。
- 收窄“ESC 完全失效”的描述。有窗口时可能拒绝关闭并消耗 ESC。没有窗口时，补测中菜单仍能打开。有目标时通常先清目标。
- 推翻“按钮枚举严格只读”和“只在战斗中跳过创建就足够安全”两项泛化。查框体、取按钮、显示标记是三个不同的风险点。
- 保留 DF 自绘箭头。拒绝把原生 `UpgradeIcon` 当作独占资源，拒绝覆写第三方文字方法。先测 ESC，再单独验收显示与兼容性。
- 修正旧包的 BagIndex 和 BagSlotFlags。原 CSV 和轨迹重跑后字节一致，枚举错误不改变这些已测结论。具体数值和对照在[复跑说明](reproduce.md)。

## 2. 原生路径逐项核实

缩写 C、X 分别指 `Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua` 和同目录的 `ContainerFrame.xml`。P 指 `Blizzard_UIParentPanelManager/Shared/UIParentPanelManager.lua`，B 指 [DungeonsForeverGear/Core/BagArrow.lua](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua)。背包加载选择见 `Blizzard_UIPanels_Game.toc` 118–124 行及 `Camelot/ContainerFrame.lua` 1–10 行。原生侧行号均取自 71619。

| 待核验论断 | 裁决 | 行号或实验 | 对故障的意义 |
|---|---|---|---|
| 关闭箭头和金币就不执行原生枚举 | 不成立 | B 329–355、627–645、700–729、741–789、1225–1244 | 模块加载后的重新验证、登录刷新都可进入局部 IsBagOpen 和 NativeOpen。关闭标记仍有 12/12 组拒绝。 |
| 插件先枚举会写入两个原生缓存 | 成立，前提是缓存未建 | C 2332–2381 | 初始化建立 containerFrames、bagFrames 并填入引用。两个枚举器共用初始化逻辑。正常单包查询读取前者。 |
| 每次登录必定由 DF 首先写入 | 不成立 | C 2444–2449、2474–2500，主矩阵 warm 与 rewarm | 触发顺序影响结果。原生先初始化的分离包对照 0/15，切换后 DF 先重建的分离包 15/15。 |
| 背包关闭和原生关窗各有独立安全边界 | 不成立 | Bindings_Camelot.xml 1169–1170，Blizzard_GameMenuEsc.lua 99–113，P 1175–1190 | ToggleGameMenu 按优先级分发，在同一个 CloseAllWindows 处理器内先后直接执行两者。 |
| 背包全隐藏就不调用 CloseAllBags | 不成立 | C 2282–2306 | ESC 没传 frame。主包先处理，每次先计算 CloseBag(i)，最后按条件处理钥匙链。 |
| 隐藏主包总会调用 Hide | 不成立 | C 325–347、2308–2314 | 分离模式 GetBackpackFrame 返回 nil。合并模式仍调用 Hide，已隐藏时没有新的可见到隐藏转换。 |
| 隐藏单包也可能读缓存 | 成立 | C 349–366、2416–2422 | GetShownFrameForID 先枚举，再判断 IsShown。全部隐藏时短路跳过 MatchesBagID、UpdateNewItemList 和该单包的 Hide。 |
| 合并模式无条件避开查询 | 不成立 | C 1–20、83–86、2460–2468 | 键盘模式常规合并范围为 0–4，材料包 5 和可选钥匙链 −1 仍可走单包。无额外包的模拟对照不能代表附件中的七框环境。 |
| 可见单包可以触发额外处理 | 成立 | C 349–354、393–397、785–811、2739–2742、2875–2887，X 271–276、352–357 | 关闭前可能移除新物品标识，实际 OnHide 还会触发 CloseBag 事件、再次更新新物品和布局。第三方有机会参与，全隐藏复现不依赖这段。 |
| 未关掉背包仍会触发 CloseAllBags 事件 | 成立 | C 2303，Blizzard_Tutorials/BagTutorialUtil.lua 68–73 | 正常 ESC 路径执行事件。原生教程有订阅，不能由此认定 DF 订阅。 |
| 只要存在事件监听器，原生路径就会污染 | 不成立 | Blizzard_SharedXMLBase/GlobalCallbackRegistry.lua 1–12，CallbackRegistry.lua 184–223，[6 组对照](extra_mechanism.csv) | 对已建立的事件键，安全分发普通回调没有改变结果。回调若持久修改共享状态须另查。 |
| 战斗中不安全执行会提前退出关窗 | 成立 | P 854–861、905–922 | 对有效目标，InCombatLockdown 与非安全执行同时满足时触发提示并返回。 |
| 已经失败的关窗仍可消耗 ESC | 成立 | P 1118–1147、1168–1182 | found 在关窗前计算。后面的特殊窗口处理没有检查此前目标是否成功隐藏。返回真就不走菜单回退。 |
| 无任何窗口时也一定打不开菜单 | 不成立 | Blizzard_Game/Shared/Game.lua 1–12，Blizzard_Game/Mainline/Game.lua 28–30，Blizzard_GameMenu/Shared/GameMenuFrame.lua 38–41 | 施法、菜单和目标可能消耗按键。无目标无面板对照首按 60/60 能打开，有目标组第二按 60/60 能打开。 |
| 2.3.1 旧钩子是必需条件 | 不成立，限离线 | [三版本独立回放](extra_panels.csv) | 仅加载各版本 BagArrow 和模拟依赖，均能重现。此项没有渲染完整插件。 |

地图注册见 `Blizzard_WorldMap/Blizzard_WorldMap.lua` 135 行，角色、好友和社区面板见 `Blizzard_UIParentPanelManager/Mainline/UIPanelWindows.lua` 9、29、34 行。全屏测试通过原生面板管理器操作模拟地图对象，未覆盖完整地图插件脚本。

## 3. 最关键的传播假设

[公开安全模型](https://warcraft.wiki.gg/wiki/Secure_Execution_and_Tainting)支持引用和值分别携带来源。它属于社区技术资料。暴雪的[秘密值设计说明](https://worldofwarcraft.blizzard.com/en-us/news/24246290/combat-philosophy-and-addon-disarmament-in-midnight)解释了可见性和计算限制，不能证明真实引擎的具体字节码行为。[Elune 4.0](https://github.com/Meorawr/elune/tree/v4.0) 的实现见 [lvm.c 510–538 行](https://github.com/Meorawr/elune/blob/v4.0/liblua/lvm.c#L510-L538) 和 [lmanip.h 93–137 行](https://github.com/Meorawr/elune/blob/v4.0/liblua/lmanip.h#L93-L137)。

1. **改写 upvalue 引用。** 插件执行来源下给 upvalue 赋空表，或重新赋入一个已有的干净表。随后独立安全调用只读取引用或判断 `if not tab` 就改变执行来源，尚未取首项。
2. **只改首项。** 保持引用干净，仅给 `tab[1]` 赋值或向空表插入元素。读引用、条件判断、构造 ipairs、读未写的第二项仍然安全，读首项或推进迭代器才改变来源。不能据此推断被引用的每个框体字段都受污染。
3. **代回原生枚举器。** 原逻辑的三个观测点为安全、污染、污染。只在模拟器里去除引用来源并保留元素时为安全、安全、污染。按名称读取的对照三处均安全。仅看 cache_tag 为 clean 可能漏判。
4. **延迟设置。** C 368–375、2219–2238、2470–2500 中，设置变化先经 IsAnyBagOpen 查询，再写入 isUsingCombinedBags。这可以把来源留在设置字段。模拟中只清空枚举缓存仍有失败。纯合并且无额外包时，单独恢复设置字段即恢复关窗。存在额外单包时两处都要控制。详见[状态干预矩阵](extra_mechanism.csv)。

这些干预只用于离线证伪。生产代码和实机验收均不得重写原生设置、用调试接口清污或主动预热缓存。真实 71619 没有公开完整引擎实现，无法据此确认引擎与 Elune 等价，也没有证据表明秘密值机制已替代原有污点机制。

## 4. DF 全仓和剩余风险

- 全仓检索 ContainerFrame、ContainerFrameUtil、EventRegistry、hooksecurefunc、HookScript 和 ESC 处理。所查版本中，直接背包枚举入口在 B 329–345。未发现 DF 注册两个关包事件、给原生背包挂 OnShow/OnHide、重绑 ESC 或替换原生关窗函数。
- B 648–668 在 UpdateItems 后直接绘制，按编号找钩子遇空即停。另有法术书事件注册（NativeSpellBook.lua 1728–1730）、专业事件触发（ProfFollow.lua 838–839）、地图显示后置钩子（MapUI.lua 6233–6239）。目前没有证据把这些列为最小复现的必要条件。字符串动态访问和外部插件另有边界。
- B 593–625 的 EnumerateValidItems 不用上述全局容器缓存，但 C 535–545、567–578 会在 size 为空时写回。正常生成先设置容量再生成按钮（C 1295–1314）。强制提前扫描暴露的是条件风险，尚未证明第二个 ESC 根因。
- P0 发现的是原生随身容器候选集合（X 227–229、298–304、313–315）。合并包单列，材料包模板在第 6 框。编号与 bagID 不能互换。角色银行和战团银行采用独立按钮实现，见 Camelot/BankFrame.lua 253–255、Mainline/BankFrameTemplates.lua 541–545。
- B 381–415、627–645、886–915 还需处理资源复用、任务失效和失败补刷。B 1023–1129 会改第三方锚点、数据和方法，B 1162–1185、1202–1205 缺少晚加载注册。详见[整改分期](repair-notes.md)。
- 主窗键盘传播的恢复回调与进战可能竞争（[MainFrame.lua 34–75 行](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForever/Core/MainFrame.lua#L34-L75)）。[10 组按键回放](keyboard.csv)只观察 Lua 状态，未模拟真实硬件键盘路由。主窗始终隐藏也能复现的持续拒绝需要另作解释。

**审稿边界**　尚缺 71619 玩家现场日志、引擎级污点传播确认、完整客户端背包视觉及第三方共存测试。实机对照、验收和推翻条件见[修订方案](repair-notes.md)。
