# 无限副本手册 · 双皮肤试用分支

本分支基于 [DungeonsForever 2.2.87](https://github.com/ayuanbro/DungeonsForever/commit/b4d64008c55567f2903c4109f881c2c406f39364)，汇总六轮界面调整，供原作者审阅与无限服试用。版本号沿用 2.2.87，尚未合入后续版本的修复。请使用单独的测试环境，避免覆盖新版手册。

## 切换外观

1. 在无限服客户端输入 `/dfset`，进入 **常规 → 外观 → 主题 → 界面皮肤**，也可搜索“魔兽世界无限”。
2. 选择 **魔兽世界：无限**，再用 `/df` 查看主窗。界面参考 Polestar Guides 同名游戏皮肤的黑金配色、页签和选中高亮，使用客户端已有资源，无需安装 Polestar Guides。
3. 选择 **手册默认风格** 即可恢复原配色。首次加载沿用默认风格。在战斗中重载时，已选的无限皮肤会在脱战后恢复。

两套外观共用手册数据，皮肤选择保存在 `DungeonsForeverDB.libHUI.windowSkin`。主题色和独立地图皮肤保留原设置。

## 审阅重点

- 主入口位于 [ForeverSkin.lua](DungeonsForever/Core/ForeverSkin.lua)，在无限服启用。结合 [Hui.lua](DungeonsForever/Core/Hui.lua) 和 [SettingsUI.lua](DungeonsForever/Core/SettingsUI.lua) 处理控件样式、按需创建和切换还原。
- 主窗与设置页可反复换肤。重点检查页签高亮、长文字、搜索结果列宽、下拉菜单、滚动位置和关闭弹窗后的点击响应。
- 副本与团本、专业、探索、藏品、声望、BIS、职业指南、PvP、装备库和搜索详情可逐页复核。尤其留意先滚动、再换页或换肤时的离屏卡片，以及快速切换任务和 NPC 时的模型显示。

## 离线验证

完整克隆本分支并保留 2.2.87 的基线提交。安装 Python 3.10 或更新版本以及包含 `lupa.lua51` 的 `lupa`，在仓库根目录使用 PowerShell 运行以下命令。

```powershell
python -B tools/verify.py
if ($LASTEXITCODE -ne 0) { throw 'verify.py' }
foreach ($test in Get-ChildItem tools/tests -Filter '*smoke.py') {
    python -B $test.FullName
    if ($LASTEXITCODE -ne 0) { throw $test.Name }
}
```

如有无限服 71619 的界面源码包，可将本地 `source.tar.gz` 路径传给 `tools/tests/atlas_smoke.py`，补充检查原生布局。可选的 `tools/verify.py --client "<AddOns 目录>"` 只读比对九个手册模块中仓库跟踪的文件，忽略文本换行差异和额外文件。发行包可能另有资源取舍。

离线回放使用模拟控件。不同字号与缩放下的实际排版、战斗中重载和鼠标交互仍需在游戏内验收。
