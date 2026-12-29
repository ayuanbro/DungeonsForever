# 战斗中 ESC 无法关闭地图和角色面板

**第三轮审稿建议先单独验证 P0。** 只在 [BagArrow.lua 的 NativeFrames](https://github.com/ayuanbro/DungeonsForever/blob/89b8f6165c513973525797190e3da387c46f47cf/DungeonsForeverGear/Core/BagArrow.lua#L329-L345) 按名称查找已有框体，避免 DF 首次建立暴雪背包枚举缓存。测试基线为无限服 1.60.1.71619 和手册 2.3.3。此处只提供诊断资料，插件代码未调整。

**证据边界**　在 Elune 4.0 中，背包和手册都隐藏时，原生面板仍可连续拒绝两次战斗关窗，脱战恢复。无面板时不能用同一机制解释所有 ESC 故障。真实客户端首个污染来源及 P0 效果仍需同条件复核。

| 配对回放 | 原逻辑有拒绝 | 仅按名称读取有拒绝 |
|---|---:|---:|
| 基础矩阵内的 258 对 | 204/258 | 0/258 |
| 2.3.1、2.3.2、2.3.3 各 50 对 | 120/150 | 0/150 |
| 材料包与钥匙链同时启用 | 48/84 | 0/84 |

场景有交集，不能累加或折算为玩家故障率。另有 120 组无面板测试，无目标时首按打开菜单，有目标时先清除目标、再按打开菜单。

## 建议阅读顺序

1. [第三轮审稿结论](review-round3.md) 核对原生关窗链，区分 upvalue、表元素和合并设置字段的传播时机。
2. [补充模拟、枚举勘误和复跑命令](reproduce.md) 说明每组对照、测试桩和证据边界。
3. [修订后的整改方案与实机验收](repair-notes.md) 划分 P0、原生标记与第三方适配，列出回退和证伪条件。
4. [原诊断与代码定位](ESC-report.md) 保留最初的问题、对照和按键传播时序。

## 复现包与原始数据

[下载修订复现包](ESC-evidence.zip) · [核对 SHA-256](ESC-evidence.zip.sha256) · [旧包归档](https://github.com/ayuanbro/DungeonsForever/blob/764a3319222a3189d41b1ef46c00fe227a54977e/docs/audits/2.3.3/combat-esc/ESC-evidence.zip)

新包修正 71619 的钥匙链、银行和背包分类位，增加逐项校验及一键复跑脚本。旧版基础数据和轨迹在修正后逐字节一致。仅供离线运行，请勿安装到客户端。

| 数据 | 记录数 |
|---|---:|
| [基础面板](matrix.csv) · [按键时序](keyboard.csv) · [调用轨迹](trace.txt) | 810、10、12 |
| [三版本与菜单回退](extra_panels.csv) | 420 |
| [材料包及钥匙链](extra_bags.csv) · [扩展格与按钮复用](extra_slots.csv) | 168、11 |
| [引用与元素](extra_reads.csv) · [事件、状态干预和读点](extra_mechanism.csv) | 6、39 |
| [第三方接口模拟](extra_compat.csv) | 8 |
