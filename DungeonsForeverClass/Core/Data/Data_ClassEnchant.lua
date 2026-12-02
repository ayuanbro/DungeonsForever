local ns = _G.DF_NS or {}

ns.ClassEnchantGuide = {
    meta = { updated = "2026/12/02" },
    npcs = {
        lydros = { id = 14368, name = "莱德罗斯", loc = "厄运之槌" },
        mathredis = { id = 9836, name = "玛瑟迪斯·火芒", loc = "燃烧平原" },
    },
    groups = {
        {
            npc = "lydros",
            lvl = 54,
            note = "联盟 / 部落均可 · 每次交任务 1,650 经验 · +200 辛德拉声望",
            items = {
                { mids = { 18329 }, effect = "+1% 急速", sid = 18332, quest = 7483, qlvl = 60, mats = { { 18335, 1 }, { 14344, 2 }, { 12938, 2 } } },
                { mids = { 18330 }, effect = "+8 治疗和法术伤害", sid = 18333, quest = 7484, qlvl = 60, mats = { { 18335, 1 }, { 14344, 4 }, { 12753, 2 } } },
                { mids = { 18331 }, effect = "+1% 躲闪", sid = 18334, quest = 7485, qlvl = 60, mats = { { 18335, 1 }, { 14344, 2 }, { 12735, 1 } } },
            },
        },
        {
            npc = "mathredis",
            lvl = 50,
            note = "除材料外，每份秘药另收 30 金币",
            items = {
                { mids = { 11622 }, effect = "+150 点法力值", sid = 11732, quest = 4463, qlvl = 55, fee = 300000, mats = { { 11754, 1 }, { 11752, 1 }, { 8424, 1 } } },
                { mids = { 11642 }, effect = "+100 点生命值", sid = 11733, quest = 4481, qlvl = 55, fee = 300000, mats = { { 11754, 1 }, { 8411, 1 }, { 11952, 4 } } },
                { mids = { 11643 }, effect = "+125 护甲", sid = 11734, quest = 4482, qlvl = 55, fee = 300000, mats = { { 11754, 1 }, { 11564, 4 }, { 11753, 1 } } },
                { mids = { 11644 }, effect = "+20 火焰抗性", sid = 11736, quest = 4483, qlvl = 55, fee = 300000, mats = { { 11754, 1 }, { 11567, 4 }, { 11751, 1 } } },
                { mids = { 11645, 11646, 11647, 11648, 11649 }, effect = "+8 敏捷 / 智力 / 精神 / 力量 / 耐力（五选一）", sid = 11737, quest = 4484, qlvl = 55, fee = 300000, mats = { { 11754, 1 }, { 11951, 4 }, { 11563, 4 } } },
            },
        },
    },
    questInfo = {
        [2603] = {
            name = "秃鹫的活力", level = 50, reqLevel = 45, faction = "双方阵营", shareable = true,
            start = { npc = "血法师莱诺雷", zone = "诅咒之地", map = 1419, x = 50.6, y = 14.3 },
            ["end"] = { npc = "血法师莱诺雷", zone = "诅咒之地", map = 1419, x = 50.6, y = 14.3 },
            objectives = {
                { item = 8396, name = "秃鹫的砂囊", need = 10, mobs = "黑色屠戮者 / 拾骨者 / 斯比弗雷尔" },
                { item = 8391, name = "弯牙土狼的颚骨", need = 2, mobs = "饥饿的弯牙土狼 / 弯牙土狼 / 毁灭" },
            },
            rewards = { items = { { id = 8424, count = 1 } }, skill = "精神矍铄", exp = 4700 },
        },
        [2583] = {
            name = "野猪的活力", level = 50, reqLevel = 45, faction = "双方阵营", shareable = true,
            start = { npc = "血法师德拉吉亚", zone = "诅咒之地", map = 1419, x = 50.5, y = 14.2 },
            ["end"] = { npc = "血法师德拉吉亚", zone = "诅咒之地", map = 1419, x = 50.5, y = 14.2 },
            objectives = {
                { item = 8392, name = "诅咒之地的野猪肺", need = 3, mobs = "灰鬃野猪 / 地狱野猪 / 格朗特" },
                { item = 8393, name = "厚甲蝎螯", need = 2, mobs = "厚甲毒刺蝎 / 掠夺者科拉克" },
                { item = 8394, name = "石化蜥蜴的大脑", need = 1, mobs = "红石蜥蜴 / 红石晶鳞蜥蜴 / 死眼" },
            },
            rewards = { items = { { id = 8411, count = 1 } }, skill = "野猪之魂", exp = 4700 },
        },
        [4382] = {
            name = "精神水晶", level = 53, reqLevel = 47, faction = "双方阵营", shareable = true, repeatable = true,
            start = { npc = "东部水晶塔", zone = "安戈洛环形山", map = 1449, x = 77.2, y = 50 },
            ["end"] = { npc = "东部水晶塔", zone = "安戈洛环形山", map = 1449, x = 77.2, y = 50 },
            objectives = {
                { item = 11185, name = "绿色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
                { item = 11184, name = "蓝色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
            },
            rewards = { items = { { id = 11563, count = 6 } }, exp = 5250 },
        },
        [4383] = {
            name = "防御水晶", level = 53, reqLevel = 47, faction = "双方阵营", shareable = true, repeatable = true,
            start = { npc = "西部水晶塔", zone = "安戈洛环形山", map = 1449, x = 23.9, y = 59.2 },
            ["end"] = { npc = "西部水晶塔", zone = "安戈洛环形山", map = 1449, x = 23.9, y = 59.2 },
            objectives = {
                { item = 11186, name = "红色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
                { item = 11185, name = "绿色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
            },
            rewards = { items = { { id = 11564, count = 6 } }, exp = 5250 },
        },
        [4386] = {
            name = "尖刺水晶", level = 53, reqLevel = 47, faction = "双方阵营", shareable = true, repeatable = true,
            start = { npc = "东部水晶塔", zone = "安戈洛环形山", map = 1449, x = 77.2, y = 50 },
            ["end"] = { npc = "东部水晶塔", zone = "安戈洛环形山", map = 1449, x = 77.2, y = 50 },
            objectives = {
                { item = 11188, name = "黄色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
                { item = 11184, name = "蓝色能量水晶", need = 10, mobs = "魔暴龙 / 铁皮魔暴龙 / 霸王魔暴龙 / 剑龙 等" },
            },
            rewards = { items = { { id = 11567, count = 6 } }, exp = 5250 },
        },
    },
    mats = {
        [18335] = { src = "世界掉落" },
        [14344] = { src = "附魔分解（分解高级装备）" },
        [12938] = { src = "东/西瘟疫之地 地面物件「英雄之血」采集", objId = 176213 },
        [12753] = { src = "通灵学院 掉落", dungeon = "scholomance", dungeonBosses = {
            { npc = 10505, name = "讲师玛丽希亚" }, { npc = 10901, name = "博学者普克尔特" },
            { npc = 10507, name = "拉文尼亚" }, { npc = 10502, name = "伊露希亚·巴罗夫" },
        } },
        [12735] = { src = "斯坦索姆（吞咽者拉姆斯登）掉落", dungeon = "stratholme_service", dungeonBosses = {
            { npc = 10439, name = "吞咽者拉姆斯登" },
        } },
        [11754] = { src = "世界掉落" },
        [11752] = { src = "逆风小径「不安宁的阴影」掉落", npcId = 7370, spawnUiMap = 1430 },
        [8424] = { src = "诅咒之地 任务「秃鹫的活力」奖励", questId = 2603 },
        [8411] = { src = "诅咒之地 任务「野猪的活力」奖励", questId = 2583 },
        [11952] = { src = "费伍德森林「夜龙草」采集", objIds = { 173324, 173325, 174608, 174684, 174685, 174609, 164885 } },
        [11564] = { src = "安戈洛环形山 任务「防御水晶」奖励", questId = 4383 },
        [11753] = { src = "逆风小径「不安宁的阴影」掉落", npcId = 7370, spawnUiMap = 1430 },
        [11567] = { src = "安戈洛环形山 任务「尖刺水晶」奖励", questId = 4386 },
        [11751] = { src = "逆风小径「不安宁的阴影」掉落", npcId = 7370, spawnUiMap = 1430 },
        [11951] = {
            src = "费伍德森林「鞭根草」采集",
            spawnZone = 361,
            spawnPoints = {
                { 49.42, 12.17 }, { 40.72, 19.12 }, { 50.58, 18.26 },
                { 43.04, 46.96 }, { 34.06, 60.22 }, { 40.14, 85.21 },
            },
        },
        [11563] = { src = "安戈洛环形山 任务「精神水晶」奖励", questId = 4382 },
    },
}
