local ns = _G.DF_NS or {}
_G.DF_NS = ns

local T = ns.TopSearch
if not T or type(T.RegisterProvider) ~= "function" then return end

local L = ns.L or function(s) return s end
local floor = math.floor
local tostr = tostring
local strlower = string.lower
local strfind = string.find

local function openSettings(key)
    local SW = ns.SettingsWindow
    if not SW then return end
    if type(SW.Open) == "function" then pcall(SW.Open) end
    if key and type(SW.Select) == "function" then pcall(SW.Select, key) end
end

local function openTierLook()
    if type(ns.EnsureModuleLoaded) == "function" then pcall(ns.EnsureModuleLoaded, "Tier") end
    local function apply()
        if type(ns.ClassDB) ~= "function" then return end
        local ok, db = pcall(ns.ClassDB)
        if not ok or type(db) ~= "table" then return end
        local t = db.tier
        if type(t) ~= "table" then t = {}; db.tier = t end
        t.nav = "look"
    end
    local tries = 0
    local function tick()
        tries = tries + 1
        apply()
        if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Tier") end
        local TT = ns.TierModule
        if TT and TT.built then
            apply()
            if type(TT.RequestRender) == "function" then pcall(TT.RequestRender) end
            if C_Timer and C_Timer.After then
                C_Timer.After(0.3, function()
                    apply()
                    local T2 = ns.TierModule
                    if T2 and T2.built and type(T2.RequestRender) == "function" then pcall(T2.RequestRender) end
                end)
            end
            return
        end
        if tries < 60 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local function openProfession()
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
end

local function openEnchant(name)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local PD = ns.ProfModule
        if PD and type(PD.SearchRecipe) == "function" then
            pcall(PD.SearchRecipe, "enchanting", name)
            return
        end
        if tries < 80 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local function openCollections(sub)
    local U = ns.ProfHost and ns.ProfHost.U
    if U and type(U.SwitchSub) == "function" then pcall(U.SwitchSub, U, "Collections") end
    if not sub then return end
    local tries = 0
    local function tick()
        tries = tries + 1
        local CG = ns.CollectionModule
        if CG and CG.built then
            if type(CG.ShowSub) == "function" then pcall(CG.ShowSub, sub) end
            return
        end
        if tries < 40 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local function openExplore(sub)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Explore") end
    if not sub then return end
    local tries = 0
    local function tick()
        tries = tries + 1
        local EG = ns.ExploreModule
        if EG and EG.built then
            if type(EG.ShowSub) == "function" then pcall(EG.ShowSub, sub) end
            return
        end
        if tries < 40 and C_Timer and C_Timer.After then
            C_Timer.After(0.25, tick)
        end
    end
    tick()
end

local ANSWERS = {
    { q = "小圆点没了 / 看不到小圆点", keys = { "小圆点" }, act = function() openSettings("reminders") end, target = L["设置·地图待办"] },
    { q = "地图待办没了 / 待办窗口不见了", keys = { "地图待办", "待办" }, act = function() openSettings("reminders") end, target = L["设置·地图待办"] },
    { q = "快捷图标没了", keys = { "快捷图标", "快捷按钮" }, act = function() openSettings("reminders") end, target = L["设置·地图待办"] },
    { q = "悬浮窗 / 待办圆球怎么打开", keys = { "悬浮窗", "圆球" }, act = function() openSettings("reminders") end, target = L["设置·地图待办"] },
    { q = "搜索框没了 / 全局搜索怎么开", keys = { "搜索框", "全局搜索" }, act = function() openSettings("globalsearch") end, target = L["设置·全局搜索"] },
    { q = "打开全局搜索 / 显示搜索条", keys = { "打开搜索", "开启搜索", "显示搜索", "搜索条怎么打开" }, act = function() openSettings("globalsearch") end, target = L["设置·全局搜索"] },
    { q = "关闭全局搜索 / 隐藏搜索条", keys = { "关闭搜索", "关掉搜索", "隐藏搜索", "不想显示搜索" }, act = function() openSettings("globalsearch") end, target = L["设置·全局搜索"] },
    { q = "设置在哪里打开", keys = { "设置", "选项" }, act = function() openSettings() end, target = L["设置"] },
    { q = "模块怎么关闭 / 打开", keys = { "模块加载", "关闭模块", "打开模块" }, act = function() openSettings("modules") end, target = L["设置·模块加载"] },
    { q = "主题色 / 外观怎么改", keys = { "主题色", "外观", "配色" }, act = function() openSettings("appearance") end, target = L["设置·外观"] },
    { q = "T1 套装在哪里看", keys = { "套装" }, act = function() openTierLook() end, target = L["指南·T1 套装"] },
    { q = "附魔配方在哪里看", keys = { "附魔配方", "附魔" }, act = function() openProfession() end, target = L["专业·附魔"] },
    { q = "装备库在哪里", keys = { "装备库" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Gear") end end, target = L["装备库"] },
    { q = "BIS 配装在哪里", keys = { "bis", "配装" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Bis") end end, target = L["BIS 配装"] },
    { q = "声望奖励在哪里", keys = { "声望" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Factions") end end, target = L["声望"] },
    { q = "坐骑在哪看", keys = { "坐骑" }, act = function() openCollections("mount") end, target = L["藏品·坐骑"] },
    { q = "宠物在哪看", keys = { "小宠物", "宠物" }, act = function() openCollections("pet") end, target = L["藏品·宠物"] },
    { q = "睡袋探索在哪", keys = { "睡袋" }, act = function() openExplore("bag") end, target = L["探索·睡袋"] },
    { q = "探索书籍 / 四十本书在哪", keys = { "书籍", "四十本书", "40本书" }, act = function() openExplore("books") end, target = L["探索·书籍"] },
    { q = "团本在哪里看", keys = { "团本" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Raids") end end, target = L["团本"] },
    { q = "副本掉落怎么查", keys = { "掉落" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Dungeons") end end, target = L["副本详情"] },
    { q = "任务前置 / 后续怎么查", keys = { "任务前置", "任务后续", "前置任务" }, act = function() if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "QuestSearch") end end, target = L["搜索页"] },
    { q = "主界面怎么打开 / 快捷键", keys = { "主界面", "快捷键", "/df" }, act = function() if ns.MainFrame then ns.MainFrame:Show() end end, target = L["主界面"] },
    { q = "副本地图怎么打开", keys = { "副本地图" }, act = function() openSettings("maps") end, target = L["设置·地图与标记"] },
}

local ANSWER_IDX = nil
local function answerIndex()
    if ANSWER_IDX then return ANSWER_IDX end
    local idx = {}
    for i = 1, #ANSWERS do
        local a = ANSWERS[i]
        -- 英文端：问题走 L[]，并追加英文关键词（ns.IntentKeysEN，仅 enUS 加载）
        -- English client: question text goes through L[], plus extra English keywords (ns.IntentKeysEN, enUS only)
        local keys = a.keys
        local extra = type(ns.IntentKeysEN) == "table" and ns.IntentKeysEN[a.q]
        if type(extra) == "table" then
            keys = {}
            for k = 1, #a.keys do keys[#keys + 1] = a.keys[k] end
            for k = 1, #extra do keys[#keys + 1] = extra[k] end
        end
        idx[#idx + 1] = { name = L[a.q], keys = keys, act = a.act, target = a.target }
    end
    ANSWER_IDX = idx
    return idx
end

T.RegisterProvider({
    key = "answer",
    label = L["解答"],
    cap = 6,
    prio = 1,
    target = L["解答"],
    search = function(q, cap)
        local ql = strlower(tostr(q or ""))
        if ql == "" then return {} end
        local idx = answerIndex()
        local out = {}
        for i = 1, #idx do
            local e = idx[i]
            local hit = false
            for k = 1, #e.keys do
                if strfind(ql, strlower(e.keys[k]), 1, true) then hit = true break end
            end
            if hit then
                out[#out + 1] = {
                    id = "ans:" .. i, name = e.name, score = 100,
                    target = e.target, open = function() pcall(e.act) end,
                }
                if #out >= (cap or 6) then break end
            end
        end
        return out
    end,
    open = function() end,
})

local BOSS_ZH = nil
local function bossZhMap()
    if BOSS_ZH then return BOSS_ZH end
    local m = {}
    local loot = ns.DungeonLoot
    if type(loot) == "table" then
        for slug, list in pairs(loot) do
            if type(list) == "table" then
                local t = {}
                for i = 1, #list do
                    local row = list[i]
                    if type(row) == "table" and type(row[1]) == "string" and type(row[2]) == "string" and row[2] ~= "" then
                        t[row[1]] = row[2]
                    end
                end
                m[slug] = t
            end
        end
    end
    BOSS_ZH = m
    return m
end

-- 英文端：首领/技能显示英文名（技能英文名缺失时取客户端法术名）
-- English client: show English boss/skill names (fall back to the client's spell name)
local EN_SPELL = {}
local function enSpellName(sp)
    if not sp then return "" end
    local c = EN_SPELL[sp]
    if c ~= nil then return c end
    local nm
    if C_Spell and type(C_Spell.GetSpellName) == "function" then
        local ok, v = pcall(C_Spell.GetSpellName, sp)
        if ok and type(v) == "string" then nm = v end
    end
    if (not nm or nm == "") and type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, sp)
        if ok and type(v) == "string" then nm = v end
    end
    if nm and nm ~= "" then EN_SPELL[sp] = nm end
    return nm or ""
end

local RAID_NAME = nil
local function raidNameOf(slug)
    if RAID_NAME == nil then
        RAID_NAME = {}
        local RU = ns.RaidModule
        if RU and type(RU.DETAILS) == "table" then
            for name, d in pairs(RU.DETAILS) do
                if type(d) == "table" and type(d.id) == "string" then RAID_NAME[d.id] = name end
            end
        end
    end
    return RAID_NAME[slug]
end

local DUNGEON_NAME = nil
local function dungeonNameOf(slug)
    if DUNGEON_NAME == nil then
        DUNGEON_NAME = {}
        local list = ns.DungeonData and ns.DungeonData.dungeons
        if type(list) == "table" then
            for i = 1, #list do
                local d = list[i]
                if type(d) == "table" and type(d.id) == "string" then DUNGEON_NAME[d.id] = d.name end
            end
        end
    end
    return DUNGEON_NAME[slug]
end

local function openBossSkill(slug, enBoss, zhBoss)
    local raidName = raidNameOf(slug)
    if raidName then
        local U = ns.ProfHost and ns.ProfHost.U
        if U and type(U.SwitchSub) == "function" then pcall(U.SwitchSub, U, "Raids") end
        local RU = ns.RaidModule
        if RU and type(RU.OpenDetail) == "function" then pcall(RU.OpenDetail, raidName) end
    elseif type(ns.ShowDungeonDetail) == "function" then
        pcall(ns.ShowDungeonDetail, slug)
    end
    local tries = 0
    local function tick()
        tries = tries + 1
        local U = ns.ProfHost and ns.ProfHost.U
        local d = U and U.dungeonDetailCur
        if not (d and d.id == slug and type(U.SetDungeonTab) == "function") then
            if tries < 60 and C_Timer and C_Timer.After then C_Timer.After(0.25, tick) end
            return
        end
        pcall(U.SetDungeonTab, U, "guide")
        local idx
        local g = ns.DungeonGuide and ns.DungeonGuide[slug]
        if g and type(g.bosses) == "table" then
            for i = 1, #g.bosses do
                local b = g.bosses[i]
                if type(b) == "table" then
                    if (enBoss and b.en == enBoss) or (zhBoss and b.name == zhBoss) then idx = i break end
                end
            end
        end
        local DG = ns.ProfHost and ns.ProfHost.DG
        if DG then
            DG.__navKey = "skills"
            if idx then
                if type(DG.__bossPick) ~= "table" then DG.__bossPick = {} end
                DG.__bossPick[slug] = idx
            end
        end
        if type(U.RenderDungeonGuide) == "function" then pcall(U.RenderDungeonGuide, U) end
    end
    tick()
end

T.RegisterProvider({
    key = "bossskill",
    label = L["首领技能"],
    cap = 8,
    prio = 3,
    target = L["副本详情"],
    search = function(q, cap)
        local ql = strlower(tostr(q or ""))
        if ql == "" then return {} end
        local skills = ns.BossSkills
        if type(skills) ~= "table" then return {} end
        local zhMap = bossZhMap()
        local out = {}
        for slug, bosses in pairs(skills) do
            local slugL = slug
            if type(bosses) == "table" then
                local dn = dungeonNameOf(slug) or raidNameOf(slug) or slug
                for enBoss, list in pairs(bosses) do
                    local enB = enBoss
                    if type(list) == "table" then
                        local zhB = (zhMap[slugL] and zhMap[slugL][enB]) or enBoss
                        if ns.WIDE_UI then zhB = tostr(enBoss) end
                        local bossHit = strfind(strlower(zhB), ql, 1, true) or strfind(strlower(tostr(enBoss)), ql, 1, true)
                        for i = 1, #list do
                            local sk = list[i]
                            if type(sk) == "table" then
                                local zhSkill = tostr(sk[2] or "")
                                local enSkill = tostr(sk[1] or "")
                                local sp = tonumber(sk[3])
                                if ns.WIDE_UI then
                                    zhSkill = (enSkill ~= "" and enSkill) or enSpellName(sp)
                                end
                                local hit = bossHit or strfind(strlower(zhSkill), ql, 1, true) or strfind(strlower(enSkill), ql, 1, true)
                                if hit and zhSkill ~= "" then
                                    local nm = zhB .. " · " .. zhSkill
                                    local sc = 80
                                    if strlower(zhSkill) == ql or strlower(zhB) == ql then sc = 100
                                    elseif strfind(strlower(zhSkill), ql, 1, true) == 1 then sc = 95 end
                                    out[#out + 1] = {
                                        id = "bs:" .. tostr(slug) .. ":" .. tostr(sp or i),
                                        name = nm, score = sc,
                                        target = tostr(dn),
                                        open = function() openBossSkill(slugL, enB, zhB) end,
                                    }
                                    if #out >= (cap or 8) * 4 then break end
                                end
                            end
                        end
                    end
                end
            end
        end
        table.sort(out, function(a, b) return a.score > b.score end)
        local trimmed = {}
        for i = 1, math.min(#out, cap or 8) do trimmed[i] = out[i] end
        return trimmed
    end,
    open = function() end,
})

local ENCH = nil
local function enchantIndex()
    if ENCH then return ENCH end
    local A = ns.ProfAPI
    if not (A and type(A.EnchantEntries) == "function") then return nil end
    local ok, list = pcall(A.EnchantEntries)
    if not ok or type(list) ~= "table" then return nil end
    local out = {}
    for i = 1, #list do
        local e = list[i]
        if type(e) == "table" and type(e.name) == "string" and e.name ~= "" then
            out[#out + 1] = e
        end
    end
    ENCH = out
    return out
end

T.RegisterProvider({
    key = "enchant",
    label = L["附魔"],
    cap = 8,
    prio = 3,
    target = L["专业·附魔"],
    search = function(q, cap)
        local ql = strlower(tostr(q or ""))
        if ql == "" then return {} end
        local list = enchantIndex()
        if not list then
            if strfind(ql, strlower(L["附魔"]), 1, true) and type(ns.EnsureModuleLoaded) == "function" then
                pcall(ns.EnsureModuleLoaded, "Professions")
                list = enchantIndex()
            end
        end
        if not list then return {} end
        local out = {}
        for i = 1, #list do
            local e = list[i]
            local nm = tostr(e.name)
            local short = tostr(e.shortName or "")
            local hit = strfind(strlower(nm), ql, 1, true) or (short ~= "" and strfind(strlower(short), ql, 1, true))
            if hit then
                local sc = 85
                if strlower(nm) == ql or (short ~= "" and strlower(short) == ql) then sc = 100
                elseif strfind(strlower(nm), ql, 1, true) == 1 then sc = 95 end
                out[#out + 1] = {
                    id = "ench:" .. tostr(e.spellID), name = L["附魔"] .. " · " .. nm, score = sc,
                    target = L["专业·附魔"],
                    open = function() openEnchant(e.name) end,
                }
                if #out >= (cap or 8) then break end
            end
        end
        return out
    end,
    open = function() end,
})

local MATNAMES = {}
local function matNameOf(iid)
    local hit = MATNAMES[iid]
    if hit ~= nil then return hit or nil end
    local DB = ns.LocalQuestDB
    if DB and type(DB.QueryItemSingle) == "function" then
        local ok, v = pcall(DB.QueryItemSingle, iid, "name")
        if ok and type(v) == "string" and v ~= "" then MATNAMES[iid] = v; return v end
    end
    if C_Item and type(C_Item.GetItemNameByID) == "function" then
        local ok, v = pcall(C_Item.GetItemNameByID, iid)
        if ok and type(v) == "string" and v ~= "" then MATNAMES[iid] = v; return v end
    end
    return nil
end

local MAT = nil
local function matIndex()
    if MAT then return MAT end
    local raw = ns.QSMatRecipes
    if type(raw) ~= "table" then return nil end
    local ids = {}
    for w in string.gmatch(raw.ids or "", "%S+") do ids[#ids + 1] = tonumber(w) end
    local lines = {}
    local blob = (raw.blob or "") .. "\n"
    for line in string.gmatch(blob, "(.-)\n") do lines[#lines + 1] = line end
    MAT = { ids = ids, lines = lines, names = {} }
    return MAT
end

local SPELL_NAME = {}
local function spellNameOf(id)
    id = tonumber(id)
    if not id then return nil end
    local hit = SPELL_NAME[id]
    if hit ~= nil then return hit or nil end
    local n
    if C_Spell and type(C_Spell.GetSpellName) == "function" then
        local ok, v = pcall(C_Spell.GetSpellName, id)
        if ok and type(v) == "string" and v ~= "" then n = v end
    end
    if not n and C_Spell and type(C_Spell.GetSpellInfo) == "function" then
        local ok, v = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(v) == "table" and type(v.name) == "string" and v.name ~= "" then n = v.name end
    end
    if not n and type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, id)
        if ok and type(v) == "string" and v ~= "" then n = v end
    end
    SPELL_NAME[id] = n or false
    return n
end

local PROF_NAME = {
    alchemy = L["炼金术"], blacksmithing = L["锻造"], enchanting = L["附魔"],
    engineering = L["工程学"], leatherworking = L["制皮"], tailoring = L["裁缝"],
    cooking = L["烹饪"], ["first-aid"] = L["急救"], fishing = L["钓鱼"],
    mining = L["采矿"], poisons = L["药膏"], comprehension = L["理解"], herbalism = L["草药学"],
}

local function profNameOf(slug)
    return PROF_NAME[slug] or tostr(slug)
end

local function openMatRecipe(slug, matName)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local PD = ns.ProfModule
        if PD and type(PD.SearchRecipe) == "function" then
            pcall(PD.SearchRecipe, slug, matName)
            return
        end
        if tries < 80 and C_Timer and C_Timer.After then C_Timer.After(0.25, tick) end
    end
    tick()
end

T.RegisterProvider({
    key = "matrecipe",
    label = L["材料用途"],
    cap = 8,
    prio = 3,
    target = L["材料用途"],
    search = function(q, cap)
        local ql = strlower(tostr(q or ""))
        if ql == "" then return {} end
        local idx = matIndex()
        if not idx then return {} end
        local out = {}
        for i = 1, #idx.ids do
            local iid = idx.ids[i]
            local nm = matNameOf(iid)
            if nm and strfind(strlower(nm), ql, 1, true) then
                local line = idx.lines[i] or ""
                for tok in string.gmatch(line, "([^,]+)") do
                    local slug, spell = tok:match("^(.-):(%d+)$")
                    if slug and spell then
                        local sn = spellNameOf(tonumber(spell)) or (L["配方 #"] .. tostr(spell))
                        local pn = profNameOf(slug)
                        local matNm = nm
                        out[#out + 1] = {
                            id = "mat:" .. slug .. ":" .. tostr(spell),
                            name = "[" .. matNm .. "]" .. sn,
                            score = 110,
                            target = pn .. "·" .. L["配方"],
                            open = function() openMatRecipe(slug, matNm) end,
                        }
                        if #out >= (cap or 8) then return out end
                    end
                end
            end
        end
        return out
    end,
    open = function() end,
})


local MAT_PRIMED = false
local function primeMatNames()
    if MAT_PRIMED then return end
    MAT_PRIMED = true
    if not (Item and type(Item.CreateFromItemID) == "function") then return end
    local idx = matIndex()
    if not idx then return end
    for i = 1, #idx.ids do
        local iid = idx.ids[i]
        if MATNAMES[iid] == nil then
            local ok, it = pcall(Item.CreateFromItemID, iid)
            if ok and it then
                pcall(it.ContinueOnItemLoad, it, function()
                    local nm = it:GetItemName()
                    if type(nm) == "string" and nm ~= "" then MATNAMES[iid] = nm end
                end)
            end
        end
    end
end

if C_Timer and type(C_Timer.After) == "function" then
    C_Timer.After(2, function() pcall(primeMatNames) end)
end
