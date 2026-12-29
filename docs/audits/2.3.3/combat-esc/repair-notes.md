# 修订方案 · 先独立验证 ESC，再整改背包标记

[资料目录](README.md) · [第三轮审稿](review-round3.md) · [模拟结果与复跑](reproduce.md)

本页为评审建议。当前诊断分支未修改或部署插件。以下 B 指 [2.3.3 的 BagArrow.lua](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua)，C 指原生 71619 的 `Blizzard_UIPanels_Game/Mainline/ContainerFrame.lua`。

## P0 · 只切断 DF 直接建立原生缓存的入口

**只替换 [NativeFrames 第 329–345 行](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L329-L345)。** 保留现有调用者 NativeOpen 和 NativeScan 的显示判断。遇到编号空缺继续向后查找。不要打开背包或主动预热缓存。

```lua
local function NativeFrames()
    local out = {}
    local combined = _G.ContainerFrameCombinedBags
    if type(combined) == "table" then
        out[#out + 1] = combined
    end
    local count = tonumber(_G.NUM_CONTAINER_FRAMES) or 7
    for i = 1, count do
        local f = _G["ContainerFrame" .. i]
        if type(f) == "table" then
            out[#out + 1] = f
        end
    end
    return out
end
```

这段候选函数只出现在文档和离线测试变体中。动态上限覆盖当前配置中的主包、普通包、材料包和钥匙链候选框体，合并包单列。隐藏框体不画，实际 bagID 取自已绑定的按钮。不要扩展到银行或未知第三方虚拟容器。

- 不修改原生 ESC、CloseAllBags、HideUIPanel、键盘传播、原有两套皮肤、评分规则、显示素材或 YUI。保留 2.3.2/2.3.3 已有钩子清理。
- 不改用另一个共享初始化的枚举器，不尝试清除缓存或原生字段。单加战斗判断、延时或 pcall 无法隔离登录期写入。更新后须在干净重载或新登录中验证。
- 先以仅 DF 的场景做同版本对照。成功后再测第三方。P0 只去掉 DF 的直接入口，无法替任意外部 API 保证安全。
- 如果按名称读取缺格、合并与分离切换回归或仅 DF 的故障仍复现，暂停扩大修改范围，保留失败日志和原包，按单个变更回退。

## P1 · 原生背包的自有视觉层

### 资源归属与显示决策

**三种标记都挂在 DF 自己创建的普通非交互子 Frame 上。** 仅脱战创建、设置父级、锚点、尺寸、层级和绘制资源。不要向物品按钮写入字段，不改变原生纹理或布局，不接管鼠标和键盘。保留子层随物品按钮移动、缩放、裁剪和隐藏的行为。逐类按钮验证保护关系和遮挡。

- **提升箭头** 使用 DF 的 ArrowUp，默认右上角。保留 B 278–304、824–862 的最低提升比例、当前天赋、手选专精、任一专精与低等级排除规则。仅对 DF 贴图染色，颜色作为独立显示配置。B 422–440 证明现有素材路径，未证明已有完整的可配置染色实现。
- **卖店金币** 继续使用 VendorRec 和价格失效通知。保留 B 958–978 对卷轴集合的排除，即使标签关闭也不能悄悄改变卖店建议。左上角有任务、垃圾或其他图标时使用预先核准的备用位置，无法避让时隐藏自己的金币。
- **卷轴标签** 使用自有文字和预建描边字串，保留自定义条目、移除、重置、字数规则和描边色。优先上方居中，避开堆叠数、锁定、任务和原生提示。
- **不复用 UpgradeIcon**。原生 ContainerFrame.xml 104–108 行定义默认隐藏的左上角图标。[Pawn 2.14.12](https://github.com/VgerMods/Pawn/blob/4aaaaf6650223c52728589f5d77590d5aa76011f/PawnBags.lua#L42-L143) 已安装的刷新逻辑可以继续写显隐。无法仅凭最后状态判断谁拥有该图标。DF 不隐藏、不恢复、不换图、不移动共享控件。
- **不采用 UIParent 坐标跟随作为默认实现**。拖动、滚动裁剪、池化、缩放和遮挡都要重新同步。SimpleScriptRegionAPIDocumentation.lua 178–181 行还允许锚定相关坐标受秘密值限制。

### 战斗和秘密值

战斗中禁止新建资源、重挂父级、SetPoint、ClearAllPoints、改层级、改尺寸和写保护属性。自有承载 Frame 脱战完成初始化，此后保持自身显示，由父级控制整体可见性。战斗中默认不对它做 Show、Hide 或 SetShown。只对已经在该客户端和模板验证安全的自有视觉区域更新。若尚未证明可安全清除旧标记，该类模板先停用战斗绘制，不能承诺进战事件到达后仍能做受限写入。出现失败时只登记补刷，不反复重试。

| 检查项 | 71619 的依据 | 实施要求 |
|---|---|---|
| 可读取值和表 | FrameScriptDocumentation.lua 48–80、287–302 | 核对 issecretvalue、canaccessvalue、canaccesstable 的构建能力。先确认可访问性，再比较、分支、索引、拼接或缓存。缺少能力时停用未验证路径。 |
| 对象安全和可见性 | SimpleFrameScriptObjectAPIDocumentation.lua 242–253，SimpleScriptRegionAPIDocumentation.lua 10–21、540–552，SimpleFrameAPIDocumentation.lua 495–505、969–978 | IsForbidden、IsProtected、CanChangeProtectedState、GetID、IsVisible 的结果也可能受限。不可直接把未知返回值放进条件。 |
| 框体显隐 | SimpleFrameAPIDocumentation.lua 687–690、1484–1489、1539–1542 | Frame 方法有保护标记。父级或锚点目标可能受牵连，不能据此反推每个普通子帧都一定受保护或一定安全。 |
| 物品链接与信息 | ContainerDocumentation.lua 192–223 | 区分参数限制与返回值。按次验证结果，无法确认时不解析、不记日志、不缓存为负结果。 |
| 后置钩子 | [hooksecurefunc 约定](https://warcraft.wiki.gg/wiki/API%3Ahooksecurefunc) | 回调同步接收原参数，返回值被忽略。只做轻量失效或排队。不能回滚共享写入、清除进入钩子前的污染或取得战斗操作资格。 |

### 模块与生命周期

| 层次 | 持有的状态 | 失效与刷新 |
|---|---|---|
| BagArrow 兼容入口 | 现有外部 API、设置和旧数据 | 旧配置继续可读，不向 SavedVariables 写入客户端对象 |
| 生命周期及适配器 | 适配器是否启用、每个实例每个方法的注册结果 | PLAYER_LOGIN 和对应 ADDON_LOADED 幂等注册。战斗中延迟安装。失败按单项重试，已成功的钩子不重复挂。 |
| 物品快照 | 合法的 bag、slot、完整 link、按钮绑定代次 | UpdateItemSlots 之后立即失效旧关联。UpdateItems 之后合并排队。只扫可见且已填充的按钮。 |
| 提升判断 | 完整链接、专精、装备、权重、等级、范围和阈值的版本 | 换装、升级、天赋、规则变化只使相关结果过期。相同输入共享一次评分。 |
| 金币和标签 | 物品 ID、卖店配置与价格版本、标签版本 | 价格变化只刷新金币。卷轴集合变化同时失效相关物品的卖店排除结果。 |
| 调度和绘制 | DF 自有资源、待处理任务、脏框体、待补刷标志 | BAG_UPDATE_DELAYED 合并变化，重算结束只通知仍使用链接的按钮。关闭后取消无消费者任务，脱战重读快照。 |

B 357–404 的弱键表值中存在反向 button 引用。改为弱键映射并移除多余强引用，不能仅凭弱表保证 Frame 回收。按钮池复用时清空任务和标记，每个实际按钮最多一套资源。完整链接评分缓存设置上限，不持有第三方临时 data。沿用 B 886–915 的每批最多 20 项作为起点，取消队列结束后的全量重扫，不新增常驻 OnUpdate 或强制 GC。

读取按钮时检查 C 535–578、1046–1078、1162–1178、1295–1314、1824–1864、2016–2030。只读已经存在的 size 和 Items。未就绪时等待原生更新，禁止强制 GetBagSize 或主动重建按钮。跳过 isExtended、空格、不可访问值和越界槽位，钥匙链使用对应实际容量。禁止把框体编号当成物品身份。

下面是异步结果提交的 Lua 5.1 伪代码。代次和任务身份必须同时匹配。外部调用前后再次校验，避免旧任务清除新任务。snapshot 只返回普通值，失败统一失效。defer 和 invalidate 只作用于仍匹配的任务。paintOwned 只提交已核准的自有视觉更新，返回普通成功标志。

```lua
local overlays = setmetatable({}, { __mode = "k" })
local pending = setmetatable({}, { __mode = "k" })
local epoch = 0

local function current(button, job)
    return job.epoch == epoch and pending[button] == job
end

local function commit(button, job)
    if not current(button, job) then return end
    local ok, bag, slot, link = pcall(snapshot, button)
    if not current(button, job) then return end
    if not ok or not link or bag ~= job.bag or slot ~= job.slot or link ~= job.link then
        return invalidate(button, job)
    end
    local own = overlays[button]
    if not own then
        if InCombatLockdown() then return defer(button, job) end
        own = createOwned(button)
        if not own then return defer(button, job) end
        overlays[button] = own
    end
    if not current(button, job) then return end
    local painted, success = pcall(paintOwned, own, job.result)
    if not current(button, job) then return end
    if not painted or not success then return defer(button, job) end
    pending[button] = nil
end
```

单项关闭使对应任务过期并清理自有区域。全部关闭时增加 epoch，清空队列和延迟任务，停用业务事件，保留必要的清理及脱战补刷。已装的安全钩子只做启用检查。PLAYER_REGEN_ENABLED 重新检查适配器与实际格子，处理延迟创建、失败清理和可见按钮补刷。旧的 YUI 包装在切换版本后通过干净重载清除，禁止在他人二次包装后盲目回写旧方法。

## P2 · 第三方适配

| 宿主 | 决策和验收要求 |
|---|---|
| 原生背包 | 自有标记层，三项功能独立开关。只处理随身包。 |
| Pawn | 启用背包建议或状态不明时 DF 箭头默认让位，金币和卷轴仍独立运行。确认对方禁用时恢复 DF 箭头。用户明确允许双显时只用独立空位。 |
| Baganator | 继续用 RegisterCornerWidget，保留 dfbis、dfcoin。补齐晚加载和重复事件测试。只在扩展契约允许时增加标签。审计 GetAllFrames 与 RequestItemButtonsRefresh 的内部调用。 |
| BagSmith | 单独适配角标、列表行与刷新参数。Polestar 0.5.1 的 Core/BagSlots.lua 164–209 行提供调用线索，须按目标版本核对。 |
| EllesmereUIBags | 采用 [RegisterItemOverlayIcon](https://github.com/EllesmereGaming/EllesmereUI/blob/v10.2.6/EllesmereUIBags/EUI_Bags_Slots.lua#L843-L869) 等公开入口。过滤 slot 0、占位和银行复用。其自建按钮与原生按钮同名字段不证明纹理对象相同。 |
| YUI | 从 B 1023–1129 移除 ItemBadgeText 覆写、badge 锚点移动及 data 写入。未确认 v383 公开接口前暂停专属标记，保留配置并告知用户该兼容性变化。普通后置钩子不能替换返回值。 |
| 未核实宿主 | 不默认接管。不得通过轮询坐标、扫描全局对象或重写私有方法实现兜底。 |

B 1202–1205 的 ADDON_LOADED 未调用 A.Register。模拟中早加载注册两个角标，晚加载注册零个。现有 YUI 开关全部关闭仍可替换方法。第三方调用必须单独证明无间接枚举；[模拟接口结果](extra_compat.csv)只能验证 DF 的调用行为。没有在目标客户端实测 Baganator、BagSmith、YUI v383。ForeverLevelingBiS 仅核对到 1.23.0，不作为 1.22.1 的版本证明。

## P3 · 防回归

| 静态检查 | 变异或回放对照 |
|---|---|
| 背包适配层禁用 ContainerFrameUtil_EnumerateContainerFrames、ContainerFrameUtil_EnumerateBagFrames、InitializeEnumerateContainerFrames | 分别放入直接调用、局部别名、pcall、字符串索引，静态检查或离线调用计数必须捕获 |
| 检查 ContainerFrameUtil_GetShownFrameForID、ContainerFrameUtil_GetItemButtonAndContainer、全局 IsBagOpen、IsAnyBagOpen | 通过包装函数或第三方 GetAllFrames 间接调用。区分 DF 自有局部同名函数。 |
| 禁止改写外部字段、ItemBadgeText、UpgradeIcon、第三方 badge、data.levelText 和 data.showUpgrade | 通过中间引用及 rawset 写入，检查宿主方法身份、纹理和锚点前后保持一致 |
| 战斗期间禁止新增 Frame、Texture、FontString、修改父级、属性、锚点或层级 | 战斗首次遇到新按钮，断言零次结构操作，脱战只补建一次。注入失败必须进入补刷队列。 |
| 任务提交必须检查代次、按钮与链接 | 等待评分时整理背包、换专精、换装备、关闭标记，旧结果不得画到新物品 |
| 不直接判断未知秘密值或记录原始受限值 | 注入不可访问值、不可读表、空链接及晚到数据，验证跳过和恢复 |
| 检查 Lua 5.1 兼容性和重复注册 | 拒绝 table.unpack，重放登录和晚加载事件，检查每个宿主每项注册成功一次 |

以上是后续实现门禁。已执行的离线覆盖范围以[复跑记录](reproduce.md)为准。

## 71619 实机 A/B 与证伪条件

1. 记录原 taintLog 等级，脱战执行 `/console taintLog 2`，再 `/reload`。同角色、同构建、同键盘绑定和背包模式，保留每组的独立登录周期。测试期间不手工运行枚举器、受保护关窗函数或修改原生缓存。
2. A 只开原生，B 只开 DF 2.3.3 必要组件，C 只替换 B 的 NativeFrames，D 在 B 中同时关闭装备库与 BIS 后重载。确认 Gear 实际加载状态。仅关闭箭头或金币不等同于 D。
3. 手册和背包从登录起保持关闭。不施法、不选取法术目标、无更高优先级菜单。在可控战斗下分别测试普通地图、全屏地图、角色、社区和好友。首按成功则重开再按，失败则保留原窗再按，脱战重试。另测无面板无目标和有目标两组，记录菜单及目标变化。
4. 针对阳性配置重复 B→C→B。分别测分离、合并、材料包、钥匙链、切换模式、首次开包、扩展锁定格、整理换位、战斗拾取、换装、脱战、两种皮肤、三类标记开关、Pawn 和第三方先后加载。逐项记录时间、版本、开关、现象。
5. 退出前恢复原等级，正常退出使日志落盘。检查 `_forever_/Logs/taint.log` 的登录至失败时段，追溯首次相关 BagArrow、containerFrames、bagFrames、isUsingCombinedBags、CloseAllBags 和 HideUIPanel。只分享脱敏片段。

**日志限制。** [taintLog 说明](https://warcraft.wiki.gg/wiki/CVar_taintLog)将全局、upvalue 和表字段读写分别列在 2、3、4 级。先用 2 级做基础对照，只有确认 Forever 支持时再分开短测 3、4 级。未记录到 upvalue 不能证明未污染。实机没有诊断使用的 debug 扩展，[issecurevariable](https://warcraft.wiki.gg/wiki/API%3Aissecurevariable)不能直接读取局部 upvalue。原生保护检查可提前返回，ChatFrameUtil.lua 317–320 行还会抑制重复提示。不要求每次都有 ADDON_ACTION_BLOCKED 或 ADDON_ACTION_FORBIDDEN。

| 观察 | 判断 |
|---|---|
| B 稳定失败，C 恢复，回到 B 再失败 | 支持该现场的 P0 实际效果，仍不能证明唯一写入者 |
| B、C 均正常 | 缺少阳性对照，不能宣布修复 |
| 仅 DF 的 C 仍失败 | P0 对这个现场不充分，保留日志继续定位 |
| D 仍失败或 A 也失败 | 检查 Gear 之外的路径或原生环境 |
| 无目标、无窗口、无施法仍无法打开菜单 | 当前关窗机制解释不足，另查键盘传递及其他优先级处理器 |
| 修复后缺格、残影、标记串位或旧任务回写 | 功能验收失败，独立回退该变更 |

**主窗输入另案。** [MainFrame.lua 34–75 行](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForever/Core/MainFrame.lua#L34-L75) 脱战按 ESC 后下一帧恢复按键传播，若进战抢先则恢复可能被跳过。建议仅当存在恢复请求时登记，在脱战后复查并补做一次，成功后取消临时事件。单独测试一次按键是否跨层关闭，不与 P0 同批实施。
