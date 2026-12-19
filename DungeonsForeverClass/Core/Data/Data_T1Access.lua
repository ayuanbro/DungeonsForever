local ns = _G.DF_NS or {}

ns.T1Access = {
    updated = "2026-12-17",
    npc = { id = 268044, name = "洛伦·拉文洛克", zone = 616, uiMapId = 2482, zoneName = "海加尔山", level = 60, coords = { { 68.4, 47.8 }, { 68.6, 47.4 }, { 68.6, 47.6 } }, anchor = { 68.6, 47.6 } },
    tokens = {
        [279031] = { slot = "head", group = "HMP", drop = "奥妮克希亚", dropZone = "onyxias_lair" },
        [279028] = { slot = "shoulder", group = "HMP", drop = "鬼影缠身的卡斯里斯", dropZone = "hyjal_summit" },
        [279024] = { slot = "chest", group = "HMP", drop = "荒野之王", dropZone = "hyjal_summit" },
        [279034] = { slot = "hand", group = "HMP", drop = "拉弗斯与达莉莎", dropZone = "barrow_deeps" },
        [279037] = { slot = "legs", group = "HMP", drop = "索尼娅·暗影之谷", dropZone = "barrow_deeps" },
        [279040] = { slot = "feet", group = "HMP", drop = "追踪者静风", dropZone = "hyjal_summit" },
        [279032] = { slot = "head", group = "PRD", drop = "奥妮克希亚", dropZone = "onyxias_lair" },
        [279029] = { slot = "shoulder", group = "PRD", drop = "鬼影缠身的卡斯里斯", dropZone = "hyjal_summit" },
        [279025] = { slot = "chest", group = "PRD", drop = "荒野之王", dropZone = "hyjal_summit" },
        [279035] = { slot = "hand", group = "PRD", drop = "拉弗斯与达莉莎", dropZone = "barrow_deeps" },
        [279038] = { slot = "legs", group = "PRD", drop = "索尼娅·暗影之谷", dropZone = "barrow_deeps" },
        [279041] = { slot = "feet", group = "PRD", drop = "追踪者静风", dropZone = "hyjal_summit" },
        [279033] = { slot = "head", group = "WSW", drop = "奥妮克希亚", dropZone = "onyxias_lair" },
        [279030] = { slot = "shoulder", group = "WSW", drop = "鬼影缠身的卡斯里斯", dropZone = "hyjal_summit" },
        [279026] = { slot = "chest", group = "WSW", drop = "荒野之王", dropZone = "hyjal_summit" },
        [279036] = { slot = "hand", group = "WSW", drop = "拉弗斯与达莉莎", dropZone = "barrow_deeps" },
        [279039] = { slot = "legs", group = "WSW", drop = "索尼娅·暗影之谷", dropZone = "barrow_deeps" },
        [279042] = { slot = "feet", group = "WSW", drop = "追踪者静风", dropZone = "hyjal_summit" },
    },
    quests = {
        [98969] = { goalList = { { iid = 285808, sub = "雷德·黑手" }, { iid = 285868, sub = "达基萨斯将军" } }, name = "尖塔之眼", zone = 616, dungeon = "黑石塔上层", goal = "达基萨斯之眼（达基萨斯将军）; 黑手之眼（雷德·黑手）" },
        [98970] = { goalList = { { iid = 285808, sub = "雷德·黑手" }, { iid = 285868, sub = "达基萨斯将军" } }, name = "尖塔之眼", zone = 616, dungeon = "黑石塔上层", goal = "达基萨斯之眼（达基萨斯将军）; 黑手之眼（雷德·黑手）" },
        [98974] = { goalList = { { iid = 285808, sub = "雷德·黑手" }, { iid = 285868, sub = "达基萨斯将军" } }, name = "尖塔之眼", zone = 616, dungeon = "黑石塔上层", goal = "达基萨斯之眼（达基萨斯将军）; 黑手之眼（雷德·黑手）" },
        [98979] = { goalList = { { iid = 285872, sub = "大十字军斗篷" }, { iid = 285873, sub = "瑞文戴尔" } }, name = "世界的重量", zone = 616, dungeon = "斯坦索姆", goal = "瑞文戴尔破碎肩甲; 大十字军斗篷" },
        [98981] = { goalList = { { iid = 285872, sub = "大十字军斗篷" }, { iid = 285873, sub = "瑞文戴尔" } }, name = "世界的重量", zone = 616, dungeon = "斯坦索姆", goal = "瑞文戴尔破碎肩甲; 大十字军斗篷" },
        [99004] = { goalList = { { iid = 285872, sub = "大十字军斗篷" }, { iid = 285873, sub = "瑞文戴尔" } }, name = "世界的重量", zone = 616, dungeon = "斯坦索姆", goal = "瑞文戴尔破碎肩甲; 大十字军斗篷" },
    },
    slotQuest = {
        head = { HMP = 98970, PRD = 98974, WSW = 98969 },
        shoulder = { HMP = 99004, PRD = 98981, WSW = 98979 },
        chest = nil,
        hand = nil,
        legs = nil,
        feet = nil,
    },
}


ns.T1Access.SLOTS = { "head", "shoulder", "chest", "hand", "legs", "feet" }

ns.T1Access.questOfSlot = function(slot, group)
    local d = ns.T1Access
    local m = d.slotQuest and d.slotQuest[slot]
    if not m then return nil end
    local qid = m[group]
    if not qid then return nil end
    return d.quests[qid], qid
end

ns.T1Access.tokenOfSlot = function(slot, group)
    local d = ns.T1Access
    for tid, rec in pairs(d.tokens) do
        if rec.slot == slot and rec.group == group then return tid, rec end
    end
    return nil
end

ns.T1Access.groupOfClass = function(cls)
    if cls == "WARRIOR" or cls == "SHAMAN" or cls == "WARLOCK" then return "WSW" end
    if cls == "PALADIN" or cls == "ROGUE" or cls == "PRIEST" then return "PRD" end
    return "HMP"
end

ns.T1Access.dropOf = function(itemID)
    local d = ns.T1Access
    for tid, rec in pairs(d.tokens) do
        if tid == itemID and rec.drop ~= "" then return rec end
    end
    return nil
end
