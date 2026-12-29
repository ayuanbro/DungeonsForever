# 战斗中 ESC 无法关闭原生面板的修复建议

[返回资料目录](README.md) · [诊断报告](ESC-report.md) · [模拟调用栈](trace.txt)

以下建议基于 2.3.3 的离线回放。优先验证背包缓存的改动，主窗口按键恢复可以单独处理，便于判断每项改动的效果。

## 1. 优先处理背包枚举对原生缓存的影响

**位置**　[BagArrow.lua 中的 NativeFrames](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L329-L355) 同时服务于背包开关检查和 [NativeScan](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L627-L634)。

**建议改法**

1. 在这个函数内移除对 `ContainerFrameUtil_EnumerateContainerFrames()` 的调用。使用函数中已有的按名称读取方式，先取 `ContainerFrameCombinedBags`，再按 `1..NUM_CONTAINER_FRAMES` 逐个读取 `ContainerFrameN`。遇到缺失项继续往后检查。数量常量缺失时沿用当前的 7 个编号兜底。
2. 保留调用方已有的可见性判断和绘制流程。避免在插件登录、延迟刷新或背包设置切换时调用该枚举器进行预热。仅在战斗中跳过刷新仍可能读取登录时已被污染的缓存，`pcall` 也无法隔离这种写入。
3. 保持暴雪的 ESC 绑定、`CloseAllBags`、`CloseWindows`、`HideUIPanel` 与手册皮肤不变。先单独验证这一处，再决定是否需要扩大排查范围。

**验证依据**　[面板回放](matrix.csv) 中按 `build, skin, scenario, bags, panel` 匹配 `original` 与 `named`，以 `denials > 0` 统计发生拒绝的场景。258 对中有 204 对从拒绝变为正常，其余 54 对均未触发拒绝。模拟只验证了关闭路径，背包绘制仍需实机验收。

## 2. 单独复核进战瞬间的按键传递

**位置**　[MainFrame.lua 的 OnKeyDown 和恢复回调](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForever/Core/MainFrame.lua#L34-L75)。

脱战时按 ESC 关闭手册设置后，主窗仍可见。若在下一帧的恢复回调之前进战，回调会跳过恢复。建议仅在有恢复请求时记录待处理状态，脱战后通过 `PLAYER_REGEN_ENABLED` 补做一次，并在成功后清除状态和临时事件。保留打开窗口时的恢复逻辑，避免在战斗中直接设置按键传递。

[10 组按键时序回放](keyboard.csv) 只观测了 Lua 状态。主窗始终隐藏时也能复现的持续关窗失败，不能用这个时序解释。

## 3. 实机验收清单

- [ ] 在同一角色、同一背包配置和插件组合下，对原版本与测试版本分别重载。保持手册和背包关闭，无施法、菜单或待选目标时，进战后分别用 ESC 关闭普通地图、全屏地图、角色面板。关闭后重新打开再测，脱战后复核。
- [ ] 覆盖首次登录、重载、切换合并或分离背包、存在钥匙链时、战斗中拾取物品或换装刷新后。确认地图和角色面板仍可关闭。
- [ ] 对照背包装备箭头、金币标记与卷轴标记的显示、更新、隐藏。两种皮肤均测试，确认原有背包交互不受影响。
- [ ] 单独测试手册设置窗口关闭后立即进入战斗的场景。确认脱战后按键正常传递，不会一次关闭多层窗口。
- [ ] 若问题仍在，记录出现时间与版本，核对同次会话首次写入背包缓存的调用栈。暂停施法、取消选取目标或关闭菜单可能正常消耗一次 ESC，需与连续拒绝区分。

临时对照可在手册的「设置 → 功能 → 模块加载」同时关闭「装备库」和「BIS 配装」，脱战后重载，复测后恢复原值并再次重载。两项共用[同一个装备模块](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForever/Core/Core.lua#L319-L324)。只关箭头或保留其中一个入口均可能继续触发。
